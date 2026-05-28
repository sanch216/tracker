import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/item_transaction.dart';
import 'package:flutter_application_1/components/my_gradient.dart';
import 'package:flutter_application_1/models/model_category.dart';
import 'package:flutter_application_1/models/model_transaction.dart';
import 'package:hive_flutter/hive_flutter.dart';

class FilterPage extends StatefulWidget {
  const FilterPage({super.key});

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  late List<Model_Category> redCategories;
  late List<Model_Category> greenCategories;
  String? _selectedCategory;
  String _selectedType = 'income';

  @override
  void initState() {
    super.initState();
    redCategories = Model_Category.getRedCategories();
    greenCategories = Model_Category.getGreenCategories();
  }

  Widget _buildFilterChip(String label, String type) {
    final bool isSelected = _selectedType == type;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: type == 'income'
          ? Colors.green.shade100
          : Colors.red.shade100,
      onSelected: (bool selected) {
        if (selected) {
          setState(() {
            _selectedType = type;
            _selectedCategory = null;
            for (var c in redCategories) {
              c.isSelected = false;
            }
            for (var c in greenCategories) {
              c.isSelected = false;
            }
          });
        }
      },
    );
  }

  Widget _buildCategoryList(List<Model_Category> categories, Color themeColor) {
    return SizedBox(
      height: 85,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final item = categories[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                for (var c in redCategories) {
                  c.isSelected = false;
                }
                for (var c in greenCategories) {
                  c.isSelected = false;
                }
                if (_selectedCategory == item.name) {
                  _selectedCategory = null;
                  item.isSelected = false;
                } else {
                  item.isSelected = true;
                  _selectedCategory = item.name;
                }
              });
            },
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.isSelected
                        ? themeColor.withOpacity(0.2)
                        : Colors.white,
                    border: Border.all(
                      color: themeColor,
                      width: item.isSelected ? 3 : 1,
                    ),
                  ),
                  child: item.icon,
                ),
                const SizedBox(height: 4),
                Text(item.name, style: const TextStyle(fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Filter"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: myGradient),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFilterChip('Доход', 'income'),
              const SizedBox(width: 10),
              _buildFilterChip('Расход', 'outcome'),
            ],
          ),
          const SizedBox(height: 16),
          _selectedType == 'income'
              ? _buildCategoryList(greenCategories, Colors.green)
              : _buildCategoryList(redCategories, Colors.red),
          const SizedBox(height: 10),
          const Divider(),
          Expanded(
            child: Builder(
              builder: (context) {
                if (!Hive.isBoxOpen('history')) {
                  return const Center(child: Text("History box not open"));
                }
                return ValueListenableBuilder(
                  valueListenable: Hive.box<Model_Transaction>('history').listenable(),
                  builder: (context, Box<Model_Transaction> box, _) {
                    var hisTransactions = box.values.toList().reversed.toList();
                    
                    hisTransactions = hisTransactions.where((tx) {
                      // Some transactions might have 'income ' or 'income' as type
                      bool matchesType = tx.type?.trim() == _selectedType;
                      bool matchesCategory = _selectedCategory == null || tx.category == _selectedCategory;
                      return matchesType && matchesCategory;
                    }).toList();

                    if (hisTransactions.isEmpty) {
                      return const Center(child: Text("No transactions found"));
                    }

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: hisTransactions.length,
                      itemBuilder: (context, index) {
                        final tx = hisTransactions[index];
                        return Column(
                          children: [
                            ItemTransaction(transaction: tx),
                            Padding(
                              padding: const EdgeInsets.only(
                                right: 20,
                                bottom: 10,
                              ),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  "Wallet :  ${tx.balanceAtPoint?.toStringAsFixed(2) ?? '0.00'} KGS",
                                  style: const TextStyle(
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            const Divider(indent: 20, endIndent: 20),
                          ],
                        );
                      },
                    );
                  },
                );
              }
            ),
          ),
        ],
      ),
    );
  }
}
