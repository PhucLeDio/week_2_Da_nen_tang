import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  static const String boxName = 'expensesBox';
  late Future<void> _initFuture;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initFuture = Hive.openBox<Map>(boxName);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _addExpense() async {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    if (title.isEmpty || amount == null) return;
    final box = Hive.box<Map>(boxName);
    await box.add({'title': title, 'amount': amount, 'date': DateTime.now().toIso8601String()});
    _titleController.clear();
    _amountController.clear();
  }

  List<PieChartSectionData> _buildChartSections(Box<Map> box) {
    final totals = <String, double>{};
    for (final key in box.keys) {
      final item = box.get(key) as Map?;
      if (item == null) continue;
      final title = (item['title'] as String?) ?? 'Other';
      final amount = (item['amount'] as num?)?.toDouble() ?? 0;
      totals.update(title, (v) => v + amount, ifAbsent: () => amount);
    }
    final colors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.brown,
    ];
    int i = 0;
    return totals.entries.map((e) {
      final color = colors[i++ % colors.length];
      return PieChartSectionData(
        color: color,
        value: e.value,
        title: e.key,
        radius: 50,
        titleStyle: const TextStyle(fontSize: 10, color: Colors.white),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return ValueListenableBuilder(
          valueListenable: Hive.box<Map>(boxName).listenable(),
          builder: (context, Box<Map> box, _) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Add Expense', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _titleController,
                          decoration: const InputDecoration(labelText: 'Title'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Amount'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(onPressed: _addExpense, child: const Text('Add')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    child: PieChart(PieChartData(sections: _buildChartSections(box))),
                  ),
                  const SizedBox(height: 16),
                  const Text('List', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: box.length,
                      itemBuilder: (context, index) {
                        final key = box.keyAt(index);
                        final item = box.get(key) as Map?;
                        final title = (item?['title'] as String?) ?? '';
                        final amount = (item?['amount'] as num?)?.toDouble() ?? 0;
                        return ListTile(
                          title: Text(title),
                          trailing: Text(amount.toStringAsFixed(2)),
                          onLongPress: () => box.delete(key),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}


