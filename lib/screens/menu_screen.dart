import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../dialogs.dart';
import '../models.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _db = DatabaseHelper.instance;
  List<FoodItem> _items = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Loads the menu from the database
  Future<void> _load() async {
    try {
      final items = await _db.getFoodItems();
      if (mounted) setState(() { _items = items; _error = null; });
    } catch (e) {
      debugPrint('Menu load error: $e');
      if (mounted) setState(() => _error = e.toString());
    }
  }


  Future<void> _showForm([FoodItem? existing]) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final cost = TextEditingController(text: existing?.cost.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? 'Add food item' : 'Update food item'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
          TextField(
            controller: cost,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Cost (\$)'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    final price = double.tryParse(cost.text);
    if (ok != true || name.text.trim().isEmpty || price == null || price < 0) return;
    final item = FoodItem(id: existing?.id, name: name.text.trim(), cost: price);
    if (existing == null) {
      await _db.insertFood(item);
    } else {
      await _db.updateFood(item);
    }
    _load();
  }

  Future<void> _delete(FoodItem f) async {
    if (!await confirmDelete(context, f.name)) return;
    await _db.deleteFood(f.id!);
    _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton(
      onPressed: () => _showForm(),
      child: const Icon(Icons.add),
    ),
    body: _error != null
        ? Padding(
      padding: const EdgeInsets.all(16),
      child: Text('Database error:\n$_error',
          style: const TextStyle(color: Colors.red)),
    )
        : ListView(children: [
      for (final f in _items)
        ListTile(
          title: Text(f.name),
          subtitle: Text('\$${f.cost.toStringAsFixed(2)}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: const Icon(Icons.edit), onPressed: () => _showForm(f)),
            IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(f)),
          ]),
        ),
    ]),
  );
}