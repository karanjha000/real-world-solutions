import 'package:cropwise_server/src/generated/crop_endpoints.dart';
import 'package:cropwise_server/src/generated/community_endpoints.dart';
import 'package:test/test.dart';

void main() {
  group('CropEndpoints', () {
    late CropEndpoints endpoint;
    late Session session;

    setUp(() {
      endpoint = CropEndpoints();
      session = Session.internal(endpoint);
    });

    // ------------------------------------------------------------------ //
    //  listCrops                                                          //
    // ------------------------------------------------------------------ //

    test('listCrops returns all 10 crops when no filter', () async {
      final crops = await endpoint.listCrops(session);
      expect(crops, isNotEmpty);
      expect(crops.length, equals(10));
    });

    test('listCrops filters by season "Rabi"', () async {
      final rabi = await endpoint.listCrops(session, seasonFilter: 'Rabi');
      expect(rabi, isNotEmpty);
      expect(rabi.every((c) => c.season.toLowerCase() == 'rabi'), isTrue);
    });

    test('listCrops filters by season "Kharif"', () async {
      final kharif = await endpoint.listCrops(session, seasonFilter: 'Kharif');
      expect(kharif, isNotEmpty);
      expect(kharif.every((c) => c.season.toLowerCase() == 'kharif'), isTrue);
    });

    test('listCrops filters by season "Annual"', () async {
      final annual = await endpoint.listCrops(session, seasonFilter: 'Annual');
      expect(annual, isNotEmpty);
      expect(annual.every((c) => c.season.toLowerCase() == 'annual'), isTrue);
    });

    test('listCrops returns empty list for non-matching season', () async {
      final monsoon = await endpoint.listCrops(session, seasonFilter: 'Monsoon');
      expect(monsoon, isEmpty);
    });

    test('listCrops with empty string filter returns all crops', () async {
      final crops = await endpoint.listCrops(session, seasonFilter: '');
      expect(crops.length, equals(10));
    });

    test('listCrops season filter is case-insensitive', () async {
      final rabiUpper = await endpoint.listCrops(session, seasonFilter: 'RABI');
      expect(rabiUpper, isNotEmpty);
      expect(rabiUpper.every((c) => c.season.toLowerCase() == 'rabi'), isTrue);
    });

    // ------------------------------------------------------------------ //
    //  getCrop                                                            //
    // ------------------------------------------------------------------ //

    test('getCrop returns wheat by name', () async {
      final crop = await endpoint.getCrop(session, 'Wheat');
      expect(crop, isNotNull);
      expect(crop!.name, equals('Wheat'));
      expect(crop.category, equals('Cereal'));
    });

    test('getCrop is case-insensitive', () async {
      final crop = await endpoint.getCrop(session, 'wHeAt');
      expect(crop, isNotNull);
      expect(crop!.name, equals('Wheat'));
    });

    test('getCrop returns null for empty name', () async {
      final crop = await endpoint.getCrop(session, '');
      expect(crop, isNull);
    });

    test('getCrop returns null for non-existent crop', () async {
      final crop = await endpoint.getCrop(session, 'Quinoa');
      expect(crop, isNull);
    });

    // ------------------------------------------------------------------ //
    //  recommendCrops                                                     //
    // ------------------------------------------------------------------ //

    test('recommendCrops filters by season, water, and temperature', () async {
      final recs = await endpoint.recommendCrops(
        session,
        season: 'Rabi',
        availableWaterMm: 300,
        avgMinTempC: 10,
        avgMaxTempC: 25,
      );
      expect(recs, isNotNull);
      for (final c in recs) {
        expect(c.minWaterRequirementMm, lessThanOrEqualTo(300),
            reason: '${c.name} exceeds water budget');
        expect(c.minTemperatureC, lessThanOrEqualTo(10),
            reason: '${c.name} min temp too high');
        expect(c.maxTemperatureC, greaterThanOrEqualTo(25),
            reason: '${c.name} max temp too low');
      }
    });

    test('recommendCrops returns empty when no crops match constraints',
        () async {
      final recs = await endpoint.recommendCrops(
        session,
        season: 'Kharif',
        availableWaterMm: 50,
        avgMinTempC: 0,
        avgMaxTempC: 5,
      );
      expect(recs, isEmpty);
    });

    test('recommendCrops includes annual crops regardless of season param',
        () async {
      final recs = await endpoint.recommendCrops(
        session,
        season: 'Rabi',
        availableWaterMm: 2000,
        avgMinTempC: 20,
        avgMaxTempC: 35,
      );
      final annualNames = recs.map((c) => c.name).toList();
      expect(annualNames, contains('Sugarcane'),
          reason: 'Sugarcane (Annual) should match Rabi season');
    });

    test('recommendCrops filters by water availability', () async {
      // Low water: only Mustard (250mm) and Chickpea (300mm) should pass
      final recs = await endpoint.recommendCrops(
        session,
        season: 'Rabi',
        availableWaterMm: 300,
        avgMinTempC: 10,
        avgMaxTempC: 25,
      );
      expect(
          recs.every((c) => c.minWaterRequirementMm <= 300), isTrue,
          reason: 'All recommended crops must respect water budget');
    });

    // ------------------------------------------------------------------ //
    //  searchCrops                                                         //
    // ------------------------------------------------------------------ //

    test('searchCrops finds matches by name', () async {
      final results = await endpoint.searchCrops(session, 'wheat');
      expect(results, isNotEmpty);
      expect(results.any((c) => c.name.toLowerCase() == 'wheat'), isTrue);
    });

    test('searchCrops finds matches by category', () async {
      final results = await endpoint.searchCrops(session, 'cereal');
      expect(results, isNotEmpty);
      expect(results.every((c) => c.category.toLowerCase() == 'cereal'),
          isTrue);
    });

    test('searchCrops finds matches by description', () async {
      final results = await endpoint.searchCrops(session, 'protein');
      expect(results, isNotEmpty);
      expect(results.any((c) => c.name.toLowerCase() == 'soybean'), isTrue);
    });

    test('searchCrops returns empty for empty query', () async {
      final results = await endpoint.searchCrops(session, '');
      expect(results, isEmpty);
    });

    test('searchCrops returns empty for no matches', () async {
      final results = await endpoint.searchCrops(session, 'xyznonexistent');
      expect(results, isEmpty);
    });

    test('searchCrops is case-insensitive', () async {
      final upper = await endpoint.searchCrops(session, 'CEREAL');
      expect(upper, isNotEmpty);
      expect(upper.first.category.toLowerCase(), equals('cereal'));
    });

    // ------------------------------------------------------------------ //
    //  getMarketPrices                                                    //
    // ------------------------------------------------------------------ //

    test('getMarketPrices returns all 10 records', () async {
      final prices = await endpoint.getMarketPrices(session);
      expect(prices, isNotEmpty);
      expect(prices.length, equals(10));
    });

    test('getMarketPrices filters by cropName', () async {
      final prices = await endpoint.getMarketPrices(session, cropName: 'Wheat');
      expect(prices, isNotEmpty);
      expect(prices.every((p) => p.cropName.toLowerCase() == 'wheat'), isTrue);
    });

    test('getMarketPrices filters by state', () async {
      final prices =
          await endpoint.getMarketPrices(session, state: 'Madhya Pradesh');
      expect(prices, isNotEmpty);
      expect(
          prices.every((p) => p.state.toLowerCase() == 'madhya pradesh'),
          isTrue);
    });

    test('getMarketPrices filters by district', () async {
      final prices =
          await endpoint.getMarketPrices(session, district: 'Gwalior');
      expect(prices, isNotEmpty);
      expect(prices.every((p) => p.district.toLowerCase() == 'gwalior'), isTrue);
    });

    test('getMarketPrices filters by cropName and state combined',
        () async {
      final prices = await endpoint.getMarketPrices(session,
          cropName: 'Soybean', state: 'Madhya Pradesh');
      expect(prices, isNotEmpty);
      expect(prices.every((p) => p.cropName.toLowerCase() == 'soybean'), isTrue);
      expect(prices.every((p) => p.state.toLowerCase() == 'madhya pradesh'),
          isTrue);
    });

    test('getMarketPrices returns empty for unknown crop', () async {
      final prices =
          await endpoint.getMarketPrices(session, cropName: 'Quinoa');
      expect(prices, isEmpty);
    });

    // ------------------------------------------------------------------ //
    //  compareCropPrices                                                  //
    // ------------------------------------------------------------------ //

    test('compareCropPrices returns matching mandis', () async {
      final prices = await endpoint.compareCropPrices(session, 'Wheat');
      expect(prices, isNotEmpty);
      expect(prices.every((p) => p.cropName.toLowerCase() == 'wheat'), isTrue);
    });

    test('compareCropPrices returns empty for unknown crop', () async {
      final prices = await endpoint.compareCropPrices(session, 'Quinoa');
      expect(prices, isEmpty);
    });

    test('compareCropPrices is case-insensitive', () async {
      final prices = await endpoint.compareCropPrices(session, 'rice');
      expect(prices, isNotEmpty);
      expect(prices.every((p) => p.cropName.toLowerCase() == 'rice'), isTrue);
    });

    // ------------------------------------------------------------------ //
    //  getAvailableCrops                                                  //
    // ------------------------------------------------------------------ //

    test('getAvailableCrops returns sorted unique crop names', () async {
      final crops = await endpoint.getAvailableCrops(session);
      expect(crops, isNotEmpty);
      expect(crops, equals(crops.toSet().toList()..sort()));
    });

    test('getAvailableCrops contains expected crops', () async {
      final crops = await endpoint.getAvailableCrops(session);
      expect(crops, contains('Wheat'));
      expect(crops, contains('Rice'));
      expect(crops, contains('Sugarcane'));
    });

    test('getAvailableCrops does not contain duplicates', () async {
      final crops = await endpoint.getAvailableCrops(session);
      expect(crops.toSet().length, equals(crops.length),
          reason: 'No duplicate crop names expected');
    });
  });

  // ---------------------------------------------------------------------- //
  //  CommunityEndpoints tests                                              //
  // ---------------------------------------------------------------------- //
  group('CommunityEndpoints', () {
    late CommunityEndpoints endpoint;
    late Session session;

    setUp(() {
      endpoint = CommunityEndpoints();
      session = Session.internal(endpoint);
    });

    test('listPosts returns empty list when no posts exist', () async {
      final posts = await endpoint.listPosts(session);
      expect(posts, isEmpty);
    });

    test('createPost adds a post and returns it with id', () async {
      final post = await endpoint.createPost(
        session,
        authorName: 'Ravi Kumar',
        authorVillage: 'Test Village',
        title: 'Organic farming tips',
        content: 'Here are my tips for organic farming...',
        cropTag: 'organic',
      );
      expect(post.authorName, equals('Ravi Kumar'));
      expect(post.title, equals('Organic farming tips'));
      expect(post.likes, equals(0));
      expect(post.cropTag, equals('organic'));
    });

    test('listPosts returns posts newest first', () async {
      await endpoint.createPost(
        session,
        authorName: 'User1',
        authorVillage: 'Village1',
        title: 'First post',
        content: 'Body 1',
        cropTag: 'Wheat',
      );
      await Future.delayed(const Duration(milliseconds: 10));
      await endpoint.createPost(
        session,
        authorName: 'User2',
        authorVillage: 'Village2',
        title: 'Second post',
        content: 'Body 2',
        cropTag: 'Rice',
      );
      final posts = await endpoint.listPosts(session);
      expect(posts.length, greaterThanOrEquals(2));
      expect(posts.first.title, equals('Second post'));
    });

    test('likePost increments likes', () async {
      final posts = await endpoint.listPosts(session);
      final before = posts.first.likes;
      await endpoint.likePost(session, 0, 1);
      final after = await endpoint.listPosts(session);
      expect(after.first.likes, equals(before + 1));
    });

    test('likePost toggles like off on second call from same user', () async {
      await endpoint.likePost(session, 0, 1);
      final before = (await endpoint.listPosts(session)).first.likes;
      await endpoint.likePost(session, 0, 1);
      final after = (await endpoint.listPosts(session)).first.likes;
      expect(after, equals(before - 1));
    });

    test('likePost returns updated post for valid id', () async {
      final result = await endpoint.likePost(session, 0, 99);
      expect(result, isNotNull);
      expect(result!.id, equals(0));
    });

    test('multiple users can like the same post', () async {
      final posts = await endpoint.listPosts(session);
      final before = posts.first.likes;
      await endpoint.likePost(session, 0, 1);
      await endpoint.likePost(session, 0, 2);
      await endpoint.likePost(session, 0, 3);
      final after = (await endpoint.listPosts(session)).first.likes;
      expect(after, equals(before + 3));
    });

    test('createPost includes cropTag in post', () async {
      final post = await endpoint.createPost(
        session,
        authorName: 'Ravi',
        authorVillage: 'Test',
        title: 'Test',
        content: 'Content',
        cropTag: 'Wheat',
      );
      expect(post.cropTag, equals('Wheat'));
    });

    test('likePost returns post when invalid id throws', () async {
      expect(() => endpoint.likePost(session, -1, 1), throwsA(isA<Exception>()));
    });

    test('getAvailableCropTags returns sorted unique tags', () async {
      final tags = await endpoint.getAvailableCropTags(session);
      expect(tags, isNotEmpty);
      expect(tags, equals(tags.toSet().toList()..sort()));
    });

    test('getCommunityStats returns valid counts', () async {
      final stats = await endpoint.getCommunityStats(session);
      expect(stats['totalPosts'], greaterThan(0));
      expect(stats['totalLikes'], greaterThanOrEqualTo(0));
      expect(stats['pinnedPosts'], greaterThanOrEqualTo(0));
    });
  });

  // ---------------------------------------------------------------------- //
  //  Edge cases and integration                                             //
  // ---------------------------------------------------------------------- //
  group('Edge cases', () {
    late CropEndpoints cropEndpoint;
    late Session session;

    setUp(() {
      cropEndpoint = CropEndpoints();
      session = Session.internal(cropEndpoint);
    });

    test('recommendCrops with zero available water returns no crops',
        () async {
      final recs = await cropEndpoint.recommendCrops(
        session,
        season: 'Rabi',
        availableWaterMm: 0,
        avgMinTempC: 10,
        avgMaxTempC: 25,
      );
      // No crop in the reference dataset has 0mm water requirement
      expect(recs, isEmpty,
          reason: 'No crops should match with zero available water');
    });

    test('searchCrops with whitespace-only query returns empty list',
        () async {
      final results = await cropEndpoint.searchCrops(session, '   ');
      expect(results, isEmpty);
    });

    test('listCrops with trimmed seasonFilter matches correctly',
        () async {
      final result =
          await cropEndpoint.listCrops(session, seasonFilter: '  Rabi  ');
      expect(result, isNotEmpty);
      expect(result.every((c) => c.season.toLowerCase() == 'rabi'), isTrue);
    });

    test('getMarketPrices with whitespace filter returns empty list',
        () async {
      final prices = await cropEndpoint.getMarketPrices(session,
          cropName: '   ');
      expect(prices, isEmpty);
    });
  });
}
