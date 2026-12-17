import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const InvozoraApp());
}

class InvozoraApp extends StatelessWidget {
  const InvozoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'INVOZORA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFFC928)),
        scaffoldBackgroundColor: const Color(0xFFF5F6F8),
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedTab = 0;
  final List<String> invoices = [];
  final List<String> quotations = [];
  final List<String> purchases = [];

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void addEntry(String title, List<String> destination) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('New $title'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Party name')),
            TextField(controller: amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text.trim());
              if (nameController.text.trim().isEmpty || amount == null || amount <= 0) {
                showMessage('Please enter a party name and valid amount.');
                return;
              }
              setState(() => destination.insert(0, '${nameController.text.trim()} — ₹${amount.toStringAsFixed(2)}'));
              Navigator.pop(dialogContext);
              showMessage('$title added. Note: this preview does not save data after closing.');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  );

  Widget summaryCard(String title, int count, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
            child: Column(
              children: [
                Icon(icon, size: 25),
                const SizedBox(height: 8),
                Text('$count', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget actionGrid(List<_Action> actions) {
    return GridView.builder(
      itemCount: actions.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final action = actions[index];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: action.onTap,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(action.icon, size: 25, color: const Color(0xFF806000)),
                  const SizedBox(height: 7),
                  Text(action.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(0xFF17212B), borderRadius: BorderRadius.circular(18)),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back', style: TextStyle(color: Colors.white70)),
              SizedBox(height: 6),
              Text('HS Construction', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
              Text('Waterproofing Solutions', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        sectionTitle('Business Summary'),
        Row(children: [
          summaryCard('Invoices', invoices.length, Icons.receipt_long, () => showEntries('Invoices', invoices)),
          summaryCard('Quotations', quotations.length, Icons.request_quote, () => showEntries('Quotations', quotations)),
          summaryCard('Purchases', purchases.length, Icons.shopping_bag, () => showEntries('Purchases', purchases)),
        ]),
        sectionTitle('Quick Actions'),
        actionGrid([
          _Action('Create Invoice', Icons.add_circle_outline, () => addEntry('Invoice', invoices)),
          _Action('Quotation', Icons.request_quote, () => addEntry('Quotation', quotations)),
          _Action('Purchase', Icons.shopping_cart, () => addEntry('Purchase', purchases)),
          _Action('Payment Receipt', Icons.payments, () => setState(() => selectedTab = 1)),
          _Action('Debit Note', Icons.note_alt, () => showMessage('Coming in a future update')),
          _Action('Credit Note', Icons.credit_score, () => showMessage('Coming in a future update')),
          _Action('Delivery Challan', Icons.local_shipping, () => showMessage('Coming in a future update')),
          _Action('Reports', Icons.bar_chart, () => showMessage('Coming in a future update')),
        ]),
        sectionTitle('More Options'),
        actionGrid([
          _Action('Expenses', Icons.money_off, () => showMessage('Coming in a future update')),
          _Action('Inventory', Icons.inventory_2, () => showMessage('Coming in a future update')),
          _Action('Ledgers', Icons.menu_book, () => showMessage('Coming in a future update')),
          _Action('Job Work', Icons.handyman, () => showMessage('Coming in a future update')),
        ]),
        sectionTitle('Business Overview'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _overviewRow('Total invoices', invoices.length),
                const Divider(),
                _overviewRow('Total quotations', quotations.length),
                const Divider(),
                _overviewRow('Total purchases', purchases.length),
                const SizedBox(height: 10),
                const Text('Preview version: entries are temporary. PDF export and permanent data storage are not available yet.', style: TextStyle(fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _overviewRow(String title, int count) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [Text(title), Text('$count', style: const TextStyle(fontWeight: FontWeight.bold))],
  );

  void showEntries(String title, List<String> entries) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (entries.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No entries yet')),
            ...entries.map((entry) => ListTile(title: Text(entry))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      dashboard(),
      const Center(child: Text('Payments')),
      const Center(child: Text('Settings — HS Construction')),
      const Center(child: Text('Contact — HS Construction')),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFC928),
        foregroundColor: const Color(0xFF17212B),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('INVOZORA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
            Text('HS Construction & Waterproofing Solutions', style: TextStyle(fontSize: 10)),
          ],
        ),
      ),
      body: SafeArea(child: pages[selectedTab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) => setState(() => selectedTab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), label: 'Payments'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
          NavigationDestination(icon: Icon(Icons.call_outlined), label: 'Contact'),
        ],
      ),
    );
  }
}

class _Action {
  const _Action(this.title, this.icon, this.onTap);
  final String title;
  final IconData icon;
  final VoidCallback onTap;
}
