import 'dart:io';

Future<void> main(List<String> args) async {
  print('SonicCart Serverpod Migration Runner');
  print('=====================================');
  print('');

  // Read migration file
  final migrationFile = File('migrations/001_initial_schema.sql');
  if (!await migrationFile.exists()) {
    print('ERROR: Migration file not found at migrations/001_initial_schema.sql');
    exit(1);
  }

  final sql = await migrationFile.readAsString();
  print('Migration file loaded (${sql.length} bytes)');
  print('');
  print('To apply migrations, run this SQL against your PostgreSQL database:');
  print('');
  print(sql);
  print('');
  print('Or use:');
  print('  psql -h <host> -U <user> -d <database> -f migrations/001_initial_schema.sql');
}
