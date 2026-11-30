import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  static const List<FoodItem> _seed = [
    FoodItem(name: 'Spinach dip', cost: 8.99),
    FoodItem(name: 'Wings', cost: 12.99),
    FoodItem(name: 'Chicken Souvlaki', cost: 14.99),
    FoodItem(name: 'Fettucino alfredo', cost: 15.99),
    FoodItem(name: 'Greek Salad', cost: 9.49),
    FoodItem(name: 'Caesar Salad', cost: 8.49),
    FoodItem(name: 'Sweet potato fries', cost: 7.99),
    FoodItem(name: 'sea food pasta', cost: 16.99),
    FoodItem(name: 'Grilled Salmon', cost: 21.99),
    FoodItem(name: 'Margherita Pizza', cost: 13.99),
    FoodItem(name: 'fish and chips', cost: 15.49),
    FoodItem(name: 'Tomato Soup', cost: 5.99),
    FoodItem(name: 'French Fries', cost: 4.49),
    FoodItem(name: 'Garlic Bread', cost: 4.99),
    FoodItem(name: 'Brownie', cost: 5.49),
    FoodItem(name: 'Cheesecake', cost: 6.49),
    FoodItem(name: 'Coke', cost: 3.49),
    FoodItem(name: 'Lemonade', cost: 3.49),
    FoodItem(name: 'Espresso', cost: 2.99),
    FoodItem(name: 'Soda Water', cost: 2.49),
  ];

  //Opens the DB; creates the tables on first install and seeds the menu
  // whenever the menu table is empty.
  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'symposium_orders.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE food_items('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'name TEXT NOT NULL, cost REAL NOT NULL)');
        await db.execute('CREATE TABLE order_plans('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'date TEXT NOT NULL UNIQUE, target REAL NOT NULL)');
        await db.execute('CREATE TABLE plan_items('
            'plan_id INTEGER NOT NULL REFERENCES order_plans(id) ON DELETE CASCADE, '
            'food_id INTEGER NOT NULL REFERENCES food_items(id) ON DELETE CASCADE, '
            'PRIMARY KEY (plan_id, food_id))');
      },
      onOpen: (db) async {
        final count = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM food_items'));
        if (count == 0) {
          final batch = db.batch();
          for (final item in _seed) {
            batch.insert('food_items', item.toMap());
          }
          await batch.commit(noResult: true);
        }
      },
    );
  }

  Future<List<FoodItem>> getFoodItems() async {
    final db = await database;
    final rows = await db.query('food_items', orderBy: 'name');
    return rows.map(FoodItem.fromMap).toList();
  }

  Future<void> insertFood(FoodItem f) async =>
      (await database).insert('food_items', f.toMap());

  Future<void> updateFood(FoodItem f) async => (await database)
      .update('food_items', f.toMap(), where: 'id = ?', whereArgs: [f.id]);

  //Deleting a food item also removes it from plans
  Future<void> deleteFood(int id) async =>
      (await database).delete('food_items', where: 'id = ?', whereArgs: [id]);
  Future<List<FoodItem>> getPlanItems(int planId) async {
    final db = await database;
    final rows = await db.rawQuery(
        'SELECT f.* FROM food_items f '
            'JOIN plan_items pi ON pi.food_id = f.id WHERE pi.plan_id = ?',
        [planId]);
    return rows.map(FoodItem.fromMap).toList();
  }

  Future<void> savePlan({
    int? planId,
    required String date,
    required double target,
    required List<int> foodIds,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      int id;
      if (planId == null) {
        await txn.delete('order_plans', where: 'date = ?', whereArgs: [date]);
        id = await txn.insert('order_plans', {'date': date, 'target': target});
      } else {
        id = planId;
        await txn.update('order_plans', {'date': date, 'target': target},
            where: 'id = ?', whereArgs: [id]);
        await txn.delete('plan_items', where: 'plan_id = ?', whereArgs: [id]);
      }
      final batch = txn.batch();
      for (final f in foodIds) {
        batch.insert('plan_items', {'plan_id': id, 'food_id': f});
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<OrderPlan>> _planQuery(
      {String where = '', List<Object?> args = const []}) async {
    final db = await database;
    final rows = await db.rawQuery(
        'SELECT p.id, p.date, p.target, '
            'COALESCE(SUM(f.cost), 0) AS total, COUNT(f.id) AS item_count '
            'FROM order_plans p '
            'LEFT JOIN plan_items pi ON pi.plan_id = p.id '
            'LEFT JOIN food_items f ON f.id = pi.food_id '
            '$where GROUP BY p.id ORDER BY p.date DESC',
        args);
    return rows.map(OrderPlan.fromMap).toList();
  }

  Future<List<OrderPlan>> getPlans() => _planQuery();
  Future<OrderPlan?> getPlanByDate(String date) async {
    final plans = await _planQuery(where: 'WHERE p.date = ?', args: [date]);
    return plans.isEmpty ? null : plans.first;
  }
  Future<void> deletePlan(int id) async =>
      (await database).delete('order_plans', where: 'id = ?', whereArgs: [id]);
}