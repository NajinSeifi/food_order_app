import 'package:intl/intl.dart';

String fmtDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

class FoodItem {
  final int? id;
  final String name;
  final double cost;
  const FoodItem({this.id, required this.name, required this.cost});

  Map<String, Object?> toMap() =>
      {if (id != null) 'id': id, 'name': name, 'cost': cost};

  factory FoodItem.fromMap(Map<String, Object?> m) => FoodItem(
    id: m['id'] as int,
    name: m['name'] as String,
    cost: (m['cost'] as num).toDouble(),
  );
}
class OrderPlan {
  final int id;
  final String date;
  final double target;
  final double total;
  final int itemCount;
  const OrderPlan({
    required this.id,
    required this.date,
    required this.target,
    required this.total,
    required this.itemCount,
  });

  factory OrderPlan.fromMap(Map<String, Object?> m) => OrderPlan(
    id: m['id'] as int,
    date: m['date'] as String,
    target: (m['target'] as num).toDouble(),
    total: (m['total'] as num).toDouble(),
    itemCount: m['item_count'] as int,
  );
}