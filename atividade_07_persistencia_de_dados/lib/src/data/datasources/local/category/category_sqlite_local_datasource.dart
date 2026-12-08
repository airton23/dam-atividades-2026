import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/database/app_database.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'category_local_datasource.dart';

class CategorySqliteLocalDatasource implements CategoryLocalDatasource {
  final AppDatabase _appDatabase;

  CategorySqliteLocalDatasource(this._appDatabase);

  @override
  Future<List<CategoryModel>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query('categories');
    return rows
        .map(
          (row) => CategoryModel(
            id: row['id'] as String,
            name: row['name'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<void> add(CategoryModel category) async {
    final db = await _appDatabase.database;
    await db.insert(
      'categories',
      {
        'id': category.id,
        'name': category.name,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> update(CategoryModel category) async {
    final db = await _appDatabase.database;
    await db.update(
      'categories',
      {
        'name': category.name,
      },
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  @override
  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
