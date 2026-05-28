import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/delete_alert_dialog.dart';
import 'package:flutter_application_1/components/item_transaction.dart';
import 'package:flutter_application_1/components/my_gradient.dart';
import 'package:flutter_application_1/models/model_transaction.dart';
import 'package:flutter_application_1/river_states/currency_provider.dart';
import 'package:flutter_application_1/river_states/local_sum_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box<Model_Transaction> transactionBox = Hive.box<Model_Transaction>(
    'transactions',
  );

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<CurrencyProvider>().fetchCurrency());
  }

  double calculateBalance() {
    double total = 0;
    for (var item in transactionBox.values) {
      if (item.type == 'income') {
        total += item.amount;
      } else {
        total -= item.amount;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final sumProvider = context.watch<LocalSumProvider>();
    final real_balance = sumProvider.realTotalBalance;
    return ValueListenableBuilder(
      valueListenable: transactionBox.listenable(),
      builder: (context, Box<Model_Transaction> box, _) {
        final transactions = box.values.toList().reversed.toList();
        return Scaffold(
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 120.0,
                floating: false,
                pinned: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () {
                      context.push('/settings');
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text("My Wallet"),
                  centerTitle: true,
                  background: Container(
                    decoration: const BoxDecoration(gradient: myGradient),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text('Your balance: '),
                      Text(
                        "${real_balance.toStringAsFixed(2)} KGS",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              transactions.isEmpty
                  ? const SliverFillRemaining(
                      child: Center(child: Text('No transactions')),
                    )
                  : SliverList.builder(
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        final tx = transactions[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(29),
                            clipBehavior: Clip.antiAlias,
                            elevation: 1,
                            child: InkWell(
                              splashColor: Colors.blueAccent.withOpacity(0.7),
                              highlightColor: Colors.blue.withOpacity(0.5),
                              onTap: () {
                                deleteAcceptDialog(
                                  context: context,
                                  modelTransaction: tx,
                                );
                              },
                              child: ItemTransaction(transaction: tx),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: const Color.fromARGB(255, 38, 175, 79),
            onPressed: () => context.push('/add_operation'),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }
}
