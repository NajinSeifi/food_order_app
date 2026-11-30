import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../db/database_helper.dart';
import '../models.dart';


class PlannerScreen extends StatefulWidget {
  final OrderPlan? editing;
  const PlannerScreen({super.key, this.editing});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final _db = DatabaseHelper.instance;
  final _targetCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  List<FoodItem> _items = [];
  final Set<int> _selected = {};

  double get _target => double.tryParse(_targetCtrl.text) ?? 0;
  double get _total => _items
      .where((f) => _selected.contains(f.id))
      .fold(0.0, (sum, f) => sum + f.cost);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _targetCtrl.dispose();
    super.dispose();
  }

  /// Loads the menu and, when editing, the existing plan's values.
  Future<void> _load() async {
    final items = await _db.getFoodItems();
    final e = widget.editing;
    if (e != null) {
      _date = DateTime.parse(e.date);
      _targetCtrl.text = e.target.toString();
      final planItems = await _db.getPlanItems(e.id);
      _selected
        ..clear()
        ..addAll(planItems.map((f) => f.id!));
    }
    if (mounted) setState(() => _items = items);
  }

  void _snack(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  /// Selects/deselects an item; blocks a selection that would exceed the target.
  void _toggle(FoodItem f) {
    if (_selected.contains(f.id)) {
      setState(() => _selected.remove(f.id));
      return;
    }
    if (_total + f.cost > _target + 0.0001) {
      _snack('Cannot add ${f.name}: total would be '
          '\$${(_total + f.cost).toStringAsFixed(2)}, over your '
          '\$${_target.toStringAsFixed(2)} target.');
      return;
    }
    setState(() => _selected.add(f.id!));
  }

  /// Validates and saves the plan
  Future<void> _save() async {
    if (_target <= 0) return _snack('Enter a target cost first.');
    if (_selected.isEmpty) return _snack('Select at least one food item.');
    if (_total > _target + 0.0001) {
      return _snack('Total is over the target cost.');
    }
    try {
      await _db.savePlan(
        planId: widget.editing?.id,
        date: fmtDate(_date),
        target: _target,
        foodIds: _selected.toList(),
      );
      if (!mounted) return;
      if (widget.editing != null) {
        Navigator.pop(context, true);
      } else {
        _snack('Order plan for ${fmtDate(_date)} saved.');
        setState(() => _selected.clear());
      }
    } on DatabaseException {
      _snack('Another order plan already exists on that date.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final over = _total > _target + 0.0001;
    final body = Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          TextField(
            controller: _targetCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Target cost per day (\$)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today),
            title: Text('Date: ${fmtDate(_date)}'),
            onTap: _pickDate,
          ),
          Text(
            'Total: \$${_total.toStringAsFixed(2)} / \$${_target.toStringAsFixed(2)}',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: over ? Colors.red : null),
          ),
        ]),
      ),
      Expanded(
        child: ListView(children: [
          for (final f in _items)
            CheckboxListTile(
              value: _selected.contains(f.id),
              title: Text(f.name),
              subtitle: Text('\$${f.cost.toStringAsFixed(2)}'),
              onChanged: (_) => _toggle(f),
            ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.save),
            label: Text(widget.editing == null ? 'Save order plan' : 'Update order plan'),
            onPressed: _save,
          ),
        ),
      ),
    ]);

    return widget.editing == null
        ? body
        : Scaffold(
      appBar: AppBar(title: const Text('Edit order plan')),
      body: body,
    );
  }
}