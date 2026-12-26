import 'dart:io';
import 'dart:convert';
import 'package:serverpod/serverpod.dart';
import 'package:postgres/postgres.dart';
import 'package:dishdecide_server/src/database/database_connection.dart';
import 'package:dishdecide_server/src/endpoints/dishdecide_endpoints.dart';

Future<void> main() async {
  LoggingConfig.initialize(level: Level.ALL, output: const LogOutput.console());

  final server = Serverpod(port: 8080, config: ServerpodConfig(apiKey: 'api-key'));

  final endpoint = DishDecideEndpoint();
  endpoint.setServer(server);
  server.addEndpoint(endpoint);

  try {
    final db = await DatabaseConnection.getConnection();
    await _runMigrations(db);
    server.log(message: 'Database initialized', level: LogLevel.info);
  } catch (e) {
    server.log(message: 'Migration: $e', level: LogLevel.warning);
  }

  await server.start();
  server.log(message: 'DishDecide server running on port 8080', level: LogLevel.info);
}

Future<void> _runMigrations(PostgreSQLConnection db) async {
  // Table creation
  await db.execute('''
CREATE TABLE IF NOT EXISTS ingredients (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    category VARCHAR(50) NOT NULL,
    color_r_low INT DEFAULT 0, color_r_high INT DEFAULT 255,
    color_g_low INT DEFAULT 0, color_g_high INT DEFAULT 255,
    color_b_low INT DEFAULT 0, color_b_high INT DEFAULT 255,
    calories_per_100g NUMERIC(8,2) DEFAULT 0,
    protein_per_100g NUMERIC(8,2) DEFAULT 0,
    carbs_per_100g NUMERIC(8,2) DEFAULT 0,
    fat_per_100g NUMERIC(8,2) DEFAULT 0,
    unit VARCHAR(20) DEFAULT 'g',
    typical_amount_g NUMERIC(8,2) DEFAULT 100,
    image_url VARCHAR(500) DEFAULT '',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);''');

  await db.execute('''
CREATE TABLE IF NOT EXISTS recipes (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    instructions TEXT[] NOT NULL,
    ingredients JSONB NOT NULL,
    servings INT DEFAULT 2,
    prep_time_minutes INT NOT NULL,
    cook_time_minutes INT NOT NULL,
    difficulty VARCHAR(20) NOT NULL,
    cuisine VARCHAR(50) DEFAULT 'international',
    tags TEXT[] DEFAULT '{}',
    image_url VARCHAR(500) DEFAULT '',
    rating NUMERIC(3,2) DEFAULT 0.00,
    calories_per_serving INT DEFAULT 0,
    protein_per_serving NUMERIC(8,2) DEFAULT 0,
    carbs_per_serving NUMERIC(8,2) DEFAULT 0,
    fat_per_serving NUMERIC(8,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);''');

  await db.execute('''
CREATE TABLE IF NOT EXISTS user_ingredients (
    id SERIAL PRIMARY KEY,
    user_id VARCHAR(200) NOT NULL,
    ingredient_id INT REFERENCES ingredients(id) ON DELETE CASCADE,
    quantity NUMERIC(8,2) NOT NULL,
    unit VARCHAR(20) NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expiry_date DATE,
    UNIQUE(user_id, ingredient_id)
);''');

  await db.execute('''
CREATE TABLE IF NOT EXISTS user_recipes (
    id SERIAL PRIMARY KEY,
    user_id VARCHAR(200) NOT NULL,
    recipe_id INT REFERENCES recipes(id) ON DELETE CASCADE,
    favorited_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, recipe_id)
);''');

  await db.execute('''
CREATE TABLE IF NOT EXISTS meal_plans (
    id SERIAL PRIMARY KEY,
    user_id VARCHAR(200) NOT NULL,
    week_start_date DATE NOT NULL,
    day_of_week INT NOT NULL,
    meal_type VARCHAR(20) NOT NULL,
    recipe_id INT REFERENCES recipes(id) ON DELETE SET NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, week_start_date, day_of_week, meal_type)
);''');

  await db.execute('''
CREATE TABLE IF NOT EXISTS grocery_lists (
    id SERIAL PRIMARY KEY,
    user_id VARCHAR(200) NOT NULL,
    name VARCHAR(200) NOT NULL,
    items JSONB NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);''');

  await db.execute('CREATE INDEX IF NOT EXISTS idx_user_ing ON user_ingredients(user_id);');
  await db.execute('CREATE INDEX IF NOT EXISTS idx_user_rec ON user_recipes(user_id);');
  await db.execute('CREATE INDEX IF NOT EXISTS idx_meal ON meal_plans(user_id);');
  await db.execute('CREATE INDEX IF NOT EXISTS idx_grocery ON grocery_lists(user_id);');
  await db.execute('CREATE INDEX IF NOT EXISTS idx_recipes_rating ON recipes(rating DESC);');

  await _seedIngredients(db);
  await _seedRecipes(db);
}

Future<void> _seedIngredients(PostgreSQLConnection db) async {
  final r = await db.query('SELECT COUNT(*) FROM ingredients');
  if ((r.first[0] as int) > 0) return;

  final data = [
    ['Tomato','vegetable',150,255,30,120,30,100,18,0.9,3.9,0.2,'g',200],
    ['Onion','vegetable',120,255,120,255,120,255,40,1.1,9.3,0.1,'g',150],
    ['Potato','vegetable',160,240,140,220,100,180,77,2.0,17.0,0.1,'g',300],
    ['Carrot','vegetable',200,255,100,180,30,100,41,0.9,10.0,0.2,'g',150],
    ['Bell Pepper','vegetable',150,255,100,200,30,100,31,1.0,6.0,0.3,'g',150],
    ['Spinach','vegetable',30,100,100,200,30,100,23,2.9,3.6,0.4,'g',100],
    ['Broccoli','vegetable',30,100,100,200,30,120,34,2.8,7.0,0.4,'g',150],
    ['Garlic','vegetable',140,240,140,240,140,240,149,6.4,33.1,0.5,'g',50],
    ['Cucumber','vegetable',100,180,150,230,100,180,16,0.7,3.6,0.1,'g',200],
    ['Capsicum','vegetable',200,255,50,150,0,80,26,0.9,5.0,0.2,'g',150],
    ['Cauliflower','vegetable',180,240,180,240,180,240,25,1.9,5.0,0.3,'g',200],
    ['Cabbage','vegetable',100,180,140,220,80,160,25,1.3,5.8,0.1,'g',200],
    ['Chicken Breast','protein',180,230,100,160,80,130,165,31.0,0.0,3.6,'g',200],
    ['Eggs','protein',200,255,170,220,100,160,155,13.0,1.1,11.0,'piece',60],
    ['Fish','protein',150,200,100,160,80,140,206,22.0,0.0,13.0,'g',150],
    ['Prawns','protein',150,220,100,170,80,150,99,24.0,0.2,0.3,'g',100],
    ['Paneer','protein',200,255,200,255,180,240,265,18.3,6.1,20.8,'g',100],
    ['Rice','grain',180,240,160,220,120,180,130,2.7,28.0,0.3,'g',150],
    ['Pasta','grain',180,240,160,220,120,180,158,5.8,31.0,0.9,'g',150],
    ['Bread','grain',160,220,140,200,100,160,265,9.0,49.0,3.2,'piece',40],
    ['Noodles','grain',190,240,170,230,130,190,138,4.5,25.0,2.0,'g',100],
    ['Milk','dairy',200,255,200,255,200,255,42,3.4,5.0,1.0,'ml',200],
    ['Butter','dairy',200,255,180,240,140,200,717,0.9,0.1,81.0,'g',30],
    ['Cheese','dairy',200,255,190,245,100,180,402,25.0,1.3,33.0,'g',50],
    ['Curd','dairy',200,255,190,240,160,210,60,3.5,3.5,3.5,'g',100],
    ['Salt','spice',200,255,200,255,200,255,0,0,0,0,'g',5],
    ['Black Pepper','spice',30,80,30,80,30,80,251,10.0,38.0,3.3,'g',5],
    ['Turmeric','spice',180,255,140,220,20,80,312,9.7,67.1,3.3,'g',5],
    ['Chili Powder','spice',150,230,20,80,0,60,282,12.0,49.0,14.0,'g',5],
    ['Garam Masala','spice',100,200,50,150,20,100,250,8.0,40.0,10.0,'g',5],
    ['Oil','spice',180,255,140,240,50,150,884,0.0,0.0,100.0,'ml',15],
    ['Sugar','spice',220,255,220,255,220,255,387,0.0,100.0,0.0,'g',50],
    ['Honey','spice',200,255,150,220,30,120,304,0.3,82.4,0.0,'g',30],
    ['Soy Sauce','spice',60,120,40,90,20,70,53,8.0,5.0,0.0,'ml',30],
    ['Lemon','fruit',200,255,230,255,100,180,29,1.1,9.3,0.3,'piece',30],
  ];

  for (final d in data) {
    try {
      await db.execute('''
        INSERT INTO ingredients (name,category,color_r_low,color_r_high,color_g_low,color_g_high,
            color_b_low,color_b_high,calories_per_100g,protein_per_100g,carbs_per_100g,
            fat_per_100g,unit,typical_amount_g)
        VALUES (@n,@c,@rl,@rh,@gl,@gh,@bl,@bh,@cal,@p,@cb,@f,@u,@a)
        ON CONFLICT (name) DO NOTHING
      ''', parameters: {
        'n': d[0],'c': d[1],
        'rl': d[2],'rh': d[3],'gl': d[4],'gh': d[5],'bl': d[6],'bh': d[7],
        'cal': d[8],'p': d[9],'cb': d[10],'f': d[11],'u': d[12],'a': d[13]
      });
    } catch (_) {}
  }
}

Future<void> _seedRecipes(PostgreSQLConnection db) async {
  final r = await db.query('SELECT COUNT(*) FROM recipes');
  if ((r.first[0] as int) > 0) return;

  final recipes = [
    {
      'name':'Chicken Curry','desc':'Classic Indian chicken curry with aromatic spices',
      'instr':['Heat oil','Add onions sauté','Ginger-garlic','Add chicken','Add spices','Tomatoes','Simmer 25 min','Garnish cilantro'],
      'ings':[{'ingredient_id':2,'amount':'2 medium','required':true},{'ingredient_id':8,'amount':'4 cloves','required':true},{'ingredient_id':31,'amount':'2 tbsp','required':true},{'ingredient_id':28,'amount':'1 tsp','required':true},{'ingredient_id':29,'amount':'1 tsp','required':true},{'ingredient_id':30,'amount':'1 tsp','required':true},{'ingredient_id':1,'amount':'3 medium','required':true},{'ingredient_id':13,'amount':'500g','required':true},{'ingredient_id':26,'amount':'to taste','required':false}],
      'serv':3,'prep':15,'cook':30,'diff':'medium','cuisine':'indian','tags':['spicy','dinner','main-course'],
      'cal':320,'prot':32,'carb':8,'fat':18,'rating':4.5},
    {
      'name':'Scrambled Eggs','desc':'Fluffy scrambled eggs with butter',
      'instr':['Whisk eggs','Melt butter','Pour eggs','Stir gently','Season','Serve on toast'],
      'ings':[{'ingredient_id':14,'amount':'3 large','required':true},{'ingredient_id':23,'amount':'1 tbsp','required':true},{'ingredient_id':26,'amount':'to taste','required':false},{'ingredient_id':27,'amount':'to taste','required':false}],
      'serv':1,'prep':5,'cook':8,'diff':'easy','cuisine':'international','tags':['breakfast','quick','high-protein'],
      'cal':280,'prot':18,'carb':2,'fat':22,'rating':4.2},
    {
      'name':'Vegetable Fried Rice','desc':'Fried rice with mixed vegetables',
      'instr':['Cool rice','Heat oil','Stir-fry vegetables','Add egg','Add rice and soy','Toss and serve'],
      'ings':[{'ingredient_id':18,'amount':'2 cups','required':true},{'ingredient_id':2,'amount':'1 medium','required':true},{'ingredient_id':4,'amount':'1 medium','required':true},{'ingredient_id':5,'amount':'1 medium','required':true},{'ingredient_id':14,'amount':'2 large','required':false},{'ingredient_id':34,'amount':'2 tbsp','required':true},{'ingredient_id':31,'amount':'2 tbsp','required':true}],
      'serv':2,'prep':10,'cook':15,'diff':'easy','cuisine':'chinese','tags':['rice','dinner','vegetarian'],
      'cal':350,'prot':12,'carb':55,'fat':10,'rating':4.0},
    {
      'name':'Grilled Fish','desc':'Simple grilled fish with lemon',
      'instr':['Pat dry fish','Season','Preheat grill','Grill 4-5 min','Squeeze lemon','Serve with veg'],
      'ings':[{'ingredient_id':15,'amount':'2 fillets','required':true},{'ingredient_id':31,'amount':'1 tbsp','required':false},{'ingredient_id':26,'amount':'to taste','required':false},{'ingredient_id':35,'amount':'1','required':true},{'ingredient_id':6,'amount':'100g','required':false}],
      'serv':2,'prep':5,'cook':12,'diff':'easy','cuisine':'mediterranean','tags':['healthy','dinner','high-protein','low-carb'],
      'cal':210,'prot':38,'carb':2,'fat':8,'rating':4.7},
    {
      'name':'Paneer Butter Masala','desc':'Creamy paneer in rich tomato gravy',
      'instr':['Soak paneer','Heat butter and oil','Sauté onions','Ginger-garlic','Tomatoes','Spices and cream','Paneer simmer','Garnish'],
      'ings':[{'ingredient_id':17,'amount':'250g','required':true},{'ingredient_id':23,'amount':'3 tbsp','required':true},{'ingredient_id':2,'amount':'2 medium','required':true},{'ingredient_id':1,'amount':'4 medium','required':true},{'ingredient_id':22,'amount':'100ml','required':false},{'ingredient_id':28,'amount':'1 tsp','required':true},{'ingredient_id':29,'amount':'1 tsp','required':true},{'ingredient_id':30,'amount':'1 tsp','required':true}],
      'serv':3,'prep':15,'cook':25,'diff':'medium','cuisine':'indian','tags':['vegetarian','dinner','creamy'],
      'cal':380,'prot':15,'carb':12,'fat':28,'rating':4.6},
    {
      'name':'Garlic Bread','desc':'Crusty bread with garlic butter',
      'instr':['Preheat oven 200C','Mix butter with garlic','Slice bread','Spread butter','Bake 10-12 min','Serve'],
      'ings':[{'ingredient_id':20,'amount':'1 loaf','required':true},{'ingredient_id':8,'amount':'4 cloves','required':true},{'ingredient_id':23,'amount':'4 tbsp','required':true},{'ingredient_id':26,'amount':'to taste','required':false}],
      'serv':4,'prep':10,'cook':12,'diff':'easy','cuisine':'italian','tags':['bread','appetizer','vegetarian'],
      'cal':280,'prot':7,'carb':32,'fat':14,'rating':4.1},
    {
      'name':'Broccoli Stir Fry','desc':'Quick healthy broccoli stir fry',
      'instr':['Cut broccoli','Heat oil','Add garlic','Add broccoli','Soy sauce','Steam','Serve over rice'],
      'ings':[{'ingredient_id':7,'amount':'300g','required':true},{'ingredient_id':8,'amount':'3 cloves','required':true},{'ingredient_id':34,'amount':'2 tbsp','required':true},{'ingredient_id':31,'amount':'1 tbsp','required':true}],
      'serv':2,'prep':5,'cook':10,'diff':'easy','cuisine':'chinese','tags':['healthy','vegetarian','quick','vegan'],
      'cal':150,'prot':8,'carb':12,'fat':7,'rating':4.3},
    {
      'name':'Masala Omelette','desc':'Spiced Indian-style egg omelette',
      'instr':['Eggs with chopped veggies','Add spices','Beat','Heat oil','Pour mixture','Cook 2-3 min','Flip','Serve'],
      'ings':[{'ingredient_id':14,'amount':'3 large','required':true},{'ingredient_id':2,'amount':'1 small','required':true},{'ingredient_id':1,'amount':'1 medium','required':true},{'ingredient_id':28,'amount':'1/2 tsp','required':true},{'ingredient_id':29,'amount':'1/2 tsp','required':false},{'ingredient_id':31,'amount':'1 tbsp','required':true}],
      'serv':1,'prep':5,'cook':5,'diff':'easy','cuisine':'indian','tags':['breakfast','quick','high-protein'],
      'cal':320,'prot':20,'carb':4,'fat':24,'rating':4.0},
    {
      'name':'Vegetable Soup','desc':'Hearty mixed vegetable soup',
      'instr':['Dice vegetables','Heat oil','Add onion','Carrots and potatoes','Cabbage and cauliflower','Add water','Simmer 15-20 min','Season'],
      'ings':[{'ingredient_id':4,'amount':'2 medium','required':true},{'ingredient_id':3,'amount':'2 medium','required':true},{'ingredient_id':12,'amount':'100g','required':true},{'ingredient_id':11,'amount':'100g','required':true},{'ingredient_id':2,'amount':'1 medium','required':true},{'ingredient_id':26,'amount':'to taste','required':false},{'ingredient_id':28,'amount':'1/2 tsp','required':false},{'ingredient_id':31,'amount':'1 tbsp','required':true}],
      'serv':4,'prep':10,'cook':20,'diff':'easy','cuisine':'international','tags':['healthy','vegetarian','soup','comfort'],
      'cal':120,'prot':4,'carb':18,'fat':4,'rating':4.4},
    {
      'name':'Pasta Alfredo','desc':'Creamy white sauce pasta with garlic',
      'instr':['Boil pasta','Melt butter','Add garlic','Cream and cheese','Season','Toss pasta','Serve'],
      'ings':[{'ingredient_id':19,'amount':'200g','required':true},{'ingredient_id':23,'amount':'3 tbsp','required':true},{'ingredient_id':24,'amount':'50g','required':true},{'ingredient_id':22,'amount':'100ml','required':false},{'ingredient_id':8,'amount':'3 cloves','required':true}],
      'serv':2,'prep':5,'cook':20,'diff':'medium','cuisine':'italian','tags':['pasta','dinner','vegetarian','creamy'],
      'cal':520,'prot':14,'carb':58,'fat':24,'rating':4.3},
    {
      'name':'Chicken Biryani','desc':'Fragrant layered rice with spiced chicken',
      'instr':['Marinate chicken','Soak rice','Fry onions','Layer chicken','Spread rice','Saffron and spices','Cook on low heat','Fluff and serve'],
      'ings':[{'ingredient_id':18,'amount':'2 cups','required':true},{'ingredient_id':13,'amount':'400g','required':true},{'ingredient_id':2,'amount':'2 large','required':true},{'ingredient_id':8,'amount':'5 cloves','required':true},{'ingredient_id':22,'amount':'200ml','required':false},{'ingredient_id':30,'amount':'2 tsp','required':true},{'ingredient_id':28,'amount':'1 tsp','required':true},{'ingredient_id':31,'amount':'3 tbsp','required':true}],
      'serv':4,'prep':30,'cook':45,'diff':'hard','cuisine':'indian','tags':['rice','dinner','special-occasion','spicy'],
      'cal':480,'prot':30,'carb':55,'fat':14,'rating':4.8},
    {
      'name':'Honey Garlic Prawns','desc':'Sweet and savory glazed prawns',
      'instr':['Dry prawns','Heat oil','Add garlic','Stir-fry prawns','Honey and soy','Toss until thick','Serve'],
      'ings':[{'ingredient_id':16,'amount':'300g','required':true},{'ingredient_id':8,'amount':'5 cloves','required':true},{'ingredient_id':33,'amount':'3 tbsp','required':true},{'ingredient_id':34,'amount':'2 tbsp','required':true},{'ingredient_id':31,'amount':'1 tbsp','required':true}],
      'serv':2,'prep':5,'cook':10,'diff':'medium','cuisine':'chinese','tags':['seafood','dinner','quick','sweet-savory'],
      'cal':280,'prot':28,'carb':18,'fat':10,'rating':4.5},
    {
      'name':'Aloo Gobi','desc':'Dry cauliflower and potato curry',
      'instr':['Cut cauliflower','Dice potatoes','Heat oil with cumin','Add onion','Ginger-garlic','Add spices','Cover cook 15-20 min','Garnish'],
      'ings':[{'ingredient_id':11,'amount':'300g','required':true},{'ingredient_id':3,'amount':'2 medium','required':true},{'ingredient_id':2,'amount':'1 medium','required':true},{'ingredient_id':28,'amount':'1 tsp','required':true},{'ingredient_id':29,'amount':'1 tsp','required':false},{'ingredient_id':30,'amount':'1 tsp','required':true},{'ingredient_id':31,'amount':'2 tbsp','required':true}],
      'serv':3,'prep':10,'cook':20,'diff':'medium','cuisine':'indian','tags':['vegetarian','dinner','dry-curry'],
      'cal':180,'prot':5,'carb':22,'fat':8,'rating':4.3},
    {
      'name':'Tomato Soup','desc':'Creamy comforting tomato soup',
      'instr':['Boil tomatoes','Peel and puree','Melt butter','Add onion and garlic','Tomato puree','Simmer 15 min','Blend smooth','Serve'],
      'ings':[{'ingredient_id':1,'amount':'6 medium','required':true},{'ingredient_id':23,'amount':'2 tbsp','required':true},{'ingredient_id':2,'amount':'1 medium','required':true},{'ingredient_id':8,'amount':'3 cloves','required':true},{'ingredient_id':26,'amount':'to taste','required':false}],
      'serv':3,'prep':5,'cook':20,'diff':'easy','cuisine':'international','tags':['soup','comfort','vegetarian','starter'],
      'cal':90,'prot':2,'carb':8,'fat':4,'rating':4.1},
    {
      'name':'Prawn Curry','desc':'Spicy coastal prawn curry',
      'instr':['Clean prawns','Heat oil','Mustard seeds','Add onion','Ginger-garlic','Tomatoes','Spices','Coconut milk','Prawns 8-10 min'],
      'ings':[{'ingredient_id':16,'amount':'400g','required':true},{'ingredient_id':2,'amount':'2 medium','required':true},{'ingredient_id':1,'amount':'3 medium','required':true},{'ingredient_id':28,'amount':'1 tsp','required':true},{'ingredient_id':29,'amount':'2 tsp','required':true},{'ingredient_id':31,'amount':'2 tbsp','required':true}],
      'serv':3,'prep':15,'cook':20,'diff':'medium','cuisine':'indian','tags':['seafood','spicy','dinner','main-course'],
      'cal':240,'prot':26,'carb':8,'fat':12,'rating':4.6},
    {
      'name':'Cucumber Salad','desc':'Fresh crisp cucumber salad',
      'instr':['Slice cucumbers','Chop onion','Whisk yogurt','Toss cucumbers','Add cilantro','Chill'],
      'ings':[{'ingredient_id':9,'amount':'2 large','required':true},{'ingredient_id':2,'amount':'1 small','required':true},{'ingredient_id':22,'amount':'200ml','required':true}],
      'serv':4,'prep':10,'cook':0,'diff':'easy','cuisine':'indian','tags':['salad','vegetarian','quick','healthy'],
      'cal':60,'prot':3,'carb':8,'fat':2,'rating':4.2},
    {
      'name':'Vegetable Noodles','desc':'Stir-fried noodles with vegetables',
      'instr':['Boil noodles','Heat oil','Stir-fry onion','Add vegetables','Noodles and soy','Toss'],
      'ings':[{'ingredient_id':21,'amount':'200g','required':true},{'ingredient_id':2,'amount':'1 medium','required':true},{'ingredient_id':4,'amount':'1 medium','required':true},{'ingredient_id':5,'amount':'1 medium','required':true},{'ingredient_id':12,'amount':'100g','required':true},{'ingredient_id':34,'amount':'3 tbsp','required':true},{'ingredient_id':31,'amount':'2 tbsp','required':true}],
      'serv':2,'prep':10,'cook':10,'diff':'easy','cuisine':'chinese','tags':['noodles','vegetarian','dinner','quick'],
      'cal':380,'prot':8,'carb':55,'fat':12,'rating':4.1},
    {
      'name':'Egg Curry','desc':'Hard-boiled eggs in spiced gravy',
      'instr':['Boil and peel eggs','Heat oil','Sauté onion','Ginger-garlic','Tomatoes','Spices','Simmer 5 min','Add eggs'],
      'ings':[{'ingredient_id':14,'amount':'6 large','required':true},{'ingredient_id':2,'amount':'2 medium','required':true},{'ingredient_id':1,'amount':'3 medium','required':true},{'ingredient_id':28,'amount':'1 tsp','required':true},{'ingredient_id':29,'amount':'1 tsp','required':true},{'ingredient_id':31,'amount':'2 tbsp','required':true}],
      'serv':2,'prep':10,'cook':15,'diff':'medium','cuisine':'indian','tags':['eggs','spicy','dinner','main-course'],
      'cal':300,'prot':18,'carb':10,'fat':20,'rating':4.3},
    {
      'name':'Cheese Sandwich','desc':'Simple grilled cheese sandwich',
      'instr':['Butter bread','Place cheese','Heat pan','Place sandwich','Cook 3-4 min','Flip','Serve'],
      'ings':[{'ingredient_id':20,'amount':'2 slices','required':true},{'ingredient_id':24,'amount':'2 slices','required':true},{'ingredient_id':23,'amount':'1 tbsp','required':true}],
      'serv':1,'prep':3,'cook':6,'diff':'easy','cuisine':'international','tags':['sandwich','breakfast','quick','vegetarian'],
      'cal':380,'prot':14,'carb':30,'fat':22,'rating':3.8},
    {
      'name':'Spinach Dal','desc':'Lentils cooked with spinach',
      'instr':['Chop spinach','Soak lentils','Pressure cook','Heat oil','Mustard seeds','Onion and garlic','Tomatoes','Lentils and spinach','Simmer'],
      'ings':[{'ingredient_id':6,'amount':'200g','required':true},{'ingredient_id':28,'amount':'1 tsp','required':true},{'ingredient_id':2,'amount':'1 medium','required':true},{'ingredient_id':8,'amount':'3 cloves','required':true},{'ingredient_id':1,'amount':'2 medium','required':true},{'ingredient_id':31,'amount':'1 tbsp','required':true}],
      'serv':3,'prep':10,'cook':20,'diff':'medium','cuisine':'indian','tags':['vegetarian','healthy','dinner','comfort'],
      'cal':220,'prot':12,'carb':25,'fat':8,'rating':4.4},
    {
      'name':'Pancakes','desc':'Fluffy breakfast pancakes',
      'instr':['Mix dry ingredients','Add milk and eggs','Whisk smooth','Heat griddle','Pour batter','Cook until bubbly','Flip','Serve with honey'],
      'ings':[{'ingredient_id':22,'amount':'300ml','required':true},{'ingredient_id':14,'amount':'2 large','required':true},{'ingredient_id':23,'amount':'2 tbsp','required':true},{'ingredient_id':33,'amount':'2 tbsp','required':false}],
      'serv':3,'prep':10,'cook':15,'diff':'easy','cuisine':'american','tags':['breakfast','sweet','vegetarian','quick'],
      'cal':350,'prot':10,'carb':45,'fat':12,'rating':4.2},
    {
      'name':'Vegetable Curry','desc':'Mixed vegetable curry with spices',
      'instr':['Dice vegetables','Heat oil','Sauté onion','Ginger-garlic','Tomatoes','Add spices','Harder veg first','Softer veg','Add water simmer','Garnish'],
      'ings':[{'ingredient_id':3,'amount':'2 medium','required':true},{'ingredient_id':4,'amount':'2 medium','required':true},{'ingredient_id':11,'amount':'200g','required':true},{'ingredient_id':5,'amount':'1 medium','required':true},{'ingredient_id':2,'amount':'2 medium','required':true},{'ingredient_id':1,'amount':'2 medium','required':true},{'ingredient_id':28,'amount':'1 tsp','required':true},{'ingredient_id':29,'amount':'1 tsp','required':true},{'ingredient_id':30,'amount':'1 tsp','required':true}],
      'serv':3,'prep':15,'cook':25,'diff':'medium','cuisine':'indian','tags':['vegetarian','dinner','healthy'],
      'cal':210,'prot':6,'carb':28,'fat':9,'rating':4.5},
  ];

  for (final r in recipes) {
    try {
      await db.execute('''
        INSERT INTO recipes (name,description,instructions,ingredients,servings,
            prep_time_minutes,cook_time_minutes,difficulty,cuisine,tags,
            calories_per_serving,protein_per_serving,carbs_per_serving,fat_per_serving,rating)
        VALUES (@n,@d,@i,@ings::jsonb,@s,@p,@c,@df,@cu,@tg,@cal,@pr,@cb,@f,@r)
      ''', parameters: {
        'n': r['name'], 'd': r['desc'],
        'i': r['instr'], 'ings': jsonEncode(r['ings']),
        's': r['serv'], 'p': r['prep'], 'c': r['cook'],
        'df': r['diff'], 'cu': r['cuisine'], 'tg': r['tags'],
        'cal': r['cal'], 'pr': r['prot'], 'cb': r['carb'], 'f': r['fat'], 'r': r['rating'],
      });
    } catch (_) {}
  }
}
