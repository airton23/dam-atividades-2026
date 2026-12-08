import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/database/app_database.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'client_local_datasource.dart';

class ClientSqliteLocalDatasource implements ClientLocalDatasource {
  final AppDatabase _appDatabase;

  ClientSqliteLocalDatasource(this._appDatabase);

  @override
  Future<List<ClientModel>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query('clients');
    return rows
        .map(
          (row) => ClientModel(
            id: row['id'] as String,
            name: row['name'] as String,
            email: row['email'] as String,
            phone: row['phone'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<void> add(ClientModel client) async {
    final db = await _appDatabase.database;
    await db.insert(
      'clients',
      {
        'id': client.id,
        'name': client.name,
        'email': client.email,
        'phone': client.phone,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> update(ClientModel client) async {
    final db = await _appDatabase.database;
    await db.update(
      'clients',
      {
        'name': client.name,
        'email': client.email,
        'phone': client.phone,
      },
      where: 'id = ?',
      whereArgs: [client.id],
    );
  }

  @override
  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
