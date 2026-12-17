import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const InvozoraApp());
}

const Color brandYellow = Color(0xFFFFC928);
const Color navy = Color(0xFF17212B);
const Color pageBg = Color(0xFFF4F6F8);

class InvozoraApp extends StatelessWidget {
  const InvozoraApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'INVOZORA',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: pageBg,
      colorScheme: ColorScheme.fromSeed(seedColor: brandYellow, primary: navy),
      appBarTheme: const AppBarTheme(backgroundColor: brandYellow, foregroundColor: navy, elevation: 0),
      cardTheme: CardThemeData(color: Colors.white, elevation: 0.5, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
    ),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  DateTime? lastBack;
  final invoices = <String>[];
  final quotations = <String>[];
  final purchases = <String>[];

  void toast(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));

  Future<void> handleBack() async {
    if (tab != 0) {
      setState(() => tab = 0);
      return;
    }
    final now = DateTime.now();
    if (lastBack == null || now.difference(lastBack!) > const Duration(seconds: 2)) {
      lastBack = now;
      toast('আবার Back চাপলে অ্যাপ বন্ধ হবে');
      return;
    }
    await SystemNavigator.pop();
  }

  void addEntry(String type, List<String> list) {
    final party = TextEditingController();
    final amount = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('নতুন $type'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: party, decoration: const InputDecoration(labelText: 'Party / Client Name')),
          const SizedBox(height: 10),
          TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount (₹)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final value = double.tryParse(amount.text.trim());
            if (party.text.trim().isEmpty || value == null || value <= 0) {
              toast('Party name ও সঠিক amount লিখুন');
              return;
            }
            setState(() => list.insert(0, '${party.text.trim()}  •  ₹${value.toStringAsFixed(2)}'));
            Navigator.pop(dialogContext);
            toast('$type যোগ হয়েছে (এখনকার preview-তে স্থায়ীভাবে সেভ হয় না)');
          }, child: const Text('Save')),
        ],
      ),
    );
  }

  Widget section(String title, {String? trailing}) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 22, 2, 11),
    child: Row(children: [
      Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: navy))),
      if (trailing != null) Text(trailing, style: const TextStyle(fontSize: 11, color: Colors.black45)),
    ]),
  );

  Widget summary(String title, int count, IconData icon, VoidCallback onTap) => Expanded(
    child: Card(child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(18),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 4), child: Column(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: brandYellow.withValues(alpha: .22), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: navy, size: 21)),
        const SizedBox(height: 9),
        Text('$count', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navy)),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w600)),
      ])),
    )),
  );

  Widget actionGrid(List<_Action> items) => GridView.builder(
    itemCount: items.length,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 9, mainAxisSpacing: 9, childAspectRatio: .82),
    itemBuilder: (context, index) {
      final item = items[index];
      return Card(child: InkWell(
        onTap: item.onTap, borderRadius: BorderRadius.circular(16),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 39, height: 39, decoration: BoxDecoration(color: brandYellow.withValues(alpha: .22), borderRadius: BorderRadius.circular(13)), child: Icon(item.icon, color: navy, size: 21)),
          const SizedBox(height: 8),
          Text(item.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, height: 1.15, fontWeight: FontWeight.w700, color: navy)),
        ])),
      ));
    },
  );

  Widget dashboard() => ListView(padding: const EdgeInsets.fromLTRB(15, 14, 15, 24), children: [
    Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, Color(0xFF344657)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Expanded(child: Text('BUSINESS DASHBOARD', style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w700))), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: brandYellow, borderRadius: BorderRadius.circular(20)), child: const Text('HS', style: TextStyle(fontWeight: FontWeight.w900, color: navy)))]),
        const SizedBox(height: 15),
        const Text('HS Construction', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        const Text('Waterproofing Solutions', style: TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: 14),
        const Text('Manage your business in one place', style: TextStyle(color: Colors.white70, fontSize: 11)),
      ]),
    ),
    section('Business Summary'),
    Row(children: [
      summary('Invoices', invoices.length, Icons.receipt_long_rounded, () => showEntries('Invoices', invoices)),
      const SizedBox(width: 9),
      summary('Quotations', quotations.length, Icons.request_quote_rounded, () => showEntries('Quotations', quotations)),
      const SizedBox(width: 9),
      summary('Purchases', purchases.length, Icons.shopping_bag_rounded, () => showEntries('Purchases', purchases)),
    ]),
    section('Quick Actions', trailing: '8 shortcuts'),
    actionGrid([
      _Action('Create Invoice', Icons.add_card_rounded, () => addEntry('Invoice', invoices)),
      _Action('Quotation', Icons.request_quote_rounded, () => addEntry('Quotation', quotations)),
      _Action('Purchase', Icons.shopping_cart_rounded, () => addEntry('Purchase', purchases)),
      _Action('Payment Receipt', Icons.payments_rounded, () => setState(() => tab = 1)),
      _Action('Debit Note', Icons.note_alt_rounded, () => toast('Debit Note পরের আপডেটে যোগ হবে')),
      _Action('Credit Note', Icons.credit_score_rounded, () => toast('Credit Note পরের আপডেটে যোগ হবে')),
      _Action('Delivery Challan', Icons.local_shipping_rounded, () => toast('Delivery Challan পরের আপডেটে যোগ হবে')),
      _Action('Reports', Icons.bar_chart_rounded, () => toast('Reports পরের আপডেটে যোগ হবে')),
    ]),
    section('More Options', trailing: 'Business tools'),
    actionGrid([
      _Action('Expenses', Icons.account_balance_wallet_rounded, () => toast('Expenses পরের আপডেটে যোগ হবে')),
      _Action('Inventory', Icons.inventory_2_rounded, () => toast('Inventory পরের আপডেটে যোগ হবে')),
      _Action('Ledgers', Icons.menu_book_rounded, () => toast('Ledgers পরের আপডেটে যোগ হবে')),
      _Action('Job Work', Icons.handyman_rounded, () => toast('Job Work পরের আপডেটে যোগ হবে')),
    ]),
    section('Business Overview'),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      _overview('Total invoices', invoices.length),
      const Divider(height: 22),
      _overview('Total quotations', quotations.length),
      const Divider(height: 22),
      _overview('Total purchases', purchases.length),
      const SizedBox(height: 10),
      const Text('Preview build: entries are temporary. Permanent storage, GST PDF and backup are not included yet.', style: TextStyle(fontSize: 11, color: Colors.black54)),
    ]))),
  ]);

  Widget _overview(String label, int value) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(color: Colors.black54)), Text('$value', style: const TextStyle(fontWeight: FontWeight.w800, color: navy))]);

  void showEntries(String title, List<String> entries) => showModalBottomSheet<void>(
    context: context, isScrollControlled: true, showDragHandle: true,
    builder: (context) => SafeArea(child: Padding(padding: const EdgeInsets.all(18), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      if (entries.isEmpty) const Padding(padding: EdgeInsets.all(28), child: Text('No records yet')),
      ...entries.map((e) => ListTile(leading: const Icon(Icons.description_outlined), title: Text(e))),
    ]))),
  );

  Widget otherPage(String title, IconData icon, String subtitle) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 76, height: 76, decoration: BoxDecoration(color: brandYellow.withValues(alpha: .25), borderRadius: BorderRadius.circular(24)), child: Icon(icon, size: 36, color: navy)),
    const SizedBox(height: 16),
    Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 8),
    Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
  ])));

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      dashboard(),
      otherPage('Payments', Icons.payments_rounded, 'Payment tracking will be added in the next version.'),
      otherPage('Settings', Icons.settings_rounded, 'HS Construction & Waterproofing Solutions'),
      otherPage('Contact', Icons.support_agent_rounded, 'Business contact details will be added here.'),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) { if (!didPop) handleBack(); },
      child: Scaffold(
        appBar: AppBar(
          title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('INVOZORA', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
            Text('HS Construction & Waterproofing Solutions', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
          ]),
          actions: [IconButton(onPressed: () => addEntry('Invoice', invoices), icon: const Icon(Icons.add_circle_outline_rounded), tooltip: 'Create invoice')],
        ),
        body: SafeArea(child: IndexedStack(index: tab, children: pages)),
        bottomNavigationBar: NavigationBar(
          height: 68,
          selectedIndex: tab,
          onDestinationSelected: (index) => setState(() => tab = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments_rounded), label: 'Payments'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: 'Settings'),
            NavigationDestination(icon: Icon(Icons.support_agent_outlined), selectedIcon: Icon(Icons.support_agent_rounded), label: 'Contact'),
          ],
        ),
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
