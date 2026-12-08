import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/database/app_database.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'order_local_datasource.dart';

class OrderSqliteLocalDatasource implements OrderLocalDatasource {
  final AppDatabase _appDatabase;

  OrderSqliteLocalDatasource(this._appDatabase);

  @override
  Future<List<OrderModel>> getAll() async {
    final db = await _appDatabase.database;
    final orderRows = await db.query('orders', orderBy: 'date DESC');

    final orders = <OrderModel>[];
    for (final orderRow in orderRows) {
      final orderId = orderRow['id'] as String;
      final itemRows = await db.query(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [orderId],
      );

      final items = itemRows.map((itemRow) {
        final product = ProductModel(
          id: itemRow['product_id'] as String,
          name: itemRow['product_name'] as String,
          price: (itemRow['product_price'] as num).toDouble(),
          imageUrl: itemRow['product_image_url'] as String,
          category: itemRow['product_category'] as String,
          isFavorite: (itemRow['product_is_favorite'] as int) == 1,
        );
        return OrderItem(
          product: product,
          quantity: itemRow['quantity'] as int,
        );
      }).toList();

      final client = ClientModel(
        id: orderRow['client_id'] as String,
        name: orderRow['client_name'] as String,
        email: orderRow['client_email'] as String,
        phone: orderRow['client_phone'] as String,
      );

      orders.add(
        OrderModel(
          id: orderId,
          client: client,
          items: items,
          date: DateTime.parse(orderRow['date'] as String),
        ),
      );
    }

    return orders;
  }

  @override
  Future<void> add(OrderModel order) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.insert(
        'orders',
        {
          'id': order.id,
          'client_id': order.client.id,
          'client_name': order.client.name,
          'client_email': order.client.email,
          'client_phone': order.client.phone,
          'date': order.date.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await _insertItems(txn, order.id, order.items);
    });
  }

  @override
  Future<void> update(OrderModel order) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.update(
        'orders',
        {
          'client_id': order.client.id,
          'client_name': order.client.name,
          'client_email': order.client.email,
          'client_phone': order.client.phone,
          'date': order.date.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [order.id],
      );

      await txn.delete(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [order.id],
      );

      await _insertItems(txn, order.id, order.items);
    });
  }

  @override
  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> _insertItems(
    Transaction txn,
    String orderId,
    List<OrderItem> items,
  ) async {
    for (final item in items) {
      await txn.insert('order_items', {
        'order_id': orderId,
        'product_id': item.product.id,
        'product_name': item.product.name,
        'product_price': item.product.price,
        'product_image_url': item.product.imageUrl,
        'product_category': item.product.category,
        'product_is_favorite': item.product.isFavorite ? 1 : 0,
        'quantity': item.quantity,
      });
    }
  }
}
