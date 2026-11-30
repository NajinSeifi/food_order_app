import 'package:flutter/material.dart';
import 'package:food_order_app/dialogs.dart';
import 'package:food_order_app/screens/planner_screen.dart';
import '../db/database_helper.dart';
import '../models.dart';

//Search a plan by date and list saved plans (newest first).
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  final _db = DatabaseHelper.instance;
  List<OrderPlan> _plans = [];
  OrderPlan? _found;
  bool _searched = false;
  String _searchedDate = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }
  Future<void> _refresh() async {
    final plans = await _db.getPlans();
    final found = _searched ? await _db.getPlanByDate(_searchedDate) : null;
    if (!mounted) return;
    setState(() {
      _plans = plans;
      _found = found;
    });
  }
  Future<void> _search() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    final date = fmtDate(picked);
    final plan = await _db.getPlanByDate(date);
    if (!mounted) return;
    setState(() {
      _searchedDate = date;
      _found = plan;
      _searched = true;
    });
  }

  Future<void> _showDetails(OrderPlan p) async {
    final items = await _db.getPlanItems(p.id);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Plan for ${p.date}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final f in items) Text('${f.name} - \$${f.cost.toStringAsFixed(2)}'),
          const Divider(),
          Text('Total \$${p.total.toStringAsFixed(2)} of \$${p.target.toStringAsFixed(2)}'),
        ]),
      ),
    );
  }
  // Opens the planner in edit mode
  Future<void> _edit(OrderPlan p) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => PlannerScreen(editing: p)));
    _refresh();
  }
  Future<void> _delete(OrderPlan p) async {
    if (!await confirmDelete(context, 'the plan for ${p.date}')) return;
    await _db.deletePlan(p.id);
    _refresh();
  }

  Widget _planTile(OrderPlan p) => Card(
    child: ListTile(
      title: Text(p.date),
      subtitle: Text('${p.itemCount} items - \$${p.total.toStringAsFixed(2)} '
          'of \$${p.target.toStringAsFixed(2)} target'),
      onTap: () => _showDetails(p),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(icon: const Icon(Icons.edit), onPressed: () => _edit(p)),
        IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(p)),
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(12),
    children: [
      Text('Find plan by date', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        icon: const Icon(Icons.search),
        label: const Text('Pick a date to search'),
        onPressed: _search,
      ),
      if (_searched)
        _found != null
            ? _planTile(_found!)
            : Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text('No order plan found for $_searchedDate.'),
          ),
        ),
      const Divider(height: 32),
      Text('All order plans (newest first)',
          style: Theme.of(context).textTheme.titleMedium),
      if (_plans.isEmpty)
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No order plans saved yet.'),
        ),
      for (final p in _plans) _planTile(p),
    ],
  );
}