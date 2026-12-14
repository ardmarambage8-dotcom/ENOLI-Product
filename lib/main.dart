import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDummyKeyForInitializationOnly",
      appId: "1:1234567890:android:abcdef123456",
      messagingSenderId: "1234567890",
      projectId: "enoli-product-app",
      databaseURL: "https://enoli-product-app-default-rtdb.asia-southeast1.firebasedatabase.app/",
    ),
  );
  runApp(const EnoliApp());
}

// Helper: Date normalize ('2026/12/01' -> '2026-12-01') & safe parse for sorting
DateTime parseSafeDate(dynamic rawDate) {
  if (rawDate == null) return DateTime(2000);
  String clean = rawDate.toString().trim().replaceAll('/', '-');
  return DateTime.tryParse(clean) ?? DateTime(2000);
}

class EnoliApp extends StatelessWidget {
  const EnoliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ENOLI PRODUCT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF1B5E20),
        scaffoldBackgroundColor: const Color(0xFF0A0E0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00C853),
          secondary: Color(0xFF66BB6A),
          surface: Color(0xFF141C14),
          error: Color(0xFFEF5350),
        ),
        cardTheme: CardTheme(
          color: const Color(0xFF141C14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF1E331E), width: 1),
          ),
          elevation: 4,
        ),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const FlourStockScreen(),
    const ShopDeliveriesScreen(),
    const HomeSalesScreen(),
    const CoconutExpensesScreen(),
    const OtherExpensesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF00C853),
                image: DecorationImage(
                  image: AssetImage('assets/logo.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ENOLI PRODUCT',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                ),
                Text(
                  'ඉඳිආප්ප ව්‍යාපාරික ගිණුම් | +94 78 235 3367',
                  style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0E160E),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Color(0xFF00C853)),
            onPressed: () => _shareDailyReport(),
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex > 4 ? 4 : _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0E160E),
        selectedItemColor: const Color(0xFF00C853),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.bakery_dining), label: 'පිටි (Flour)'),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'කඩවල් (Shops)'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'ගෙදර (Home)'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_basket), label: 'පොල් / වෙනත්'),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF0A0E0A),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF0E160E)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: Color(0xFF00C853),
                    child: Text('SHC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black)),
                  ),
                  const SizedBox(height: 10),
                  const Text('ENOLI PRODUCT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text('+94 78 235 3367', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                ],
              ),
            ),
            _drawerItem(0, 'Dashboard (දළ විශ්ලේෂණය)', Icons.dashboard),
            _drawerItem(1, 'පිටි මිලදී ගැනීම් & ඉතිරි (Flour)', Icons.bakery_dining),
            _drawerItem(2, 'කඩවල ගිණුම් (Shop Deliveries)', Icons.store),
            _drawerItem(3, 'ගෙදර විකිණුම් (Home Sales)', Icons.home),
            _drawerItem(4, 'පොල් වියදම් (Coconuts)', Icons.shopping_bag),
            _drawerItem(5, 'වෙනත් වියදම් (Other Expenses)', Icons.miscellaneous_services),
            const Divider(color: Color(0xFF1E331E)),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFF00C853)),
              title: const Text('About App', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF141C14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFF00C853), width: 1),
                    ),
                    title: Row(
                      children: [
                        ClipOval(
                          child: Image.asset('assets/logo.png', width: 40, height: 40, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 12),
                        const Text('ENOLI PRODUCT', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    content: const Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ඉඳිආප්ප ව්‍යාපාරික ගිණුම් කළමනාකරණ ඇප් එක', style: TextStyle(color: Colors.white70, fontSize: 13)),
                        SizedBox(height: 8),
                        Text('Version: 1.1.0', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text('Client Contact: +94 78 235 3367', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Divider(color: Color(0xFF1E331E), height: 24),
                        Text('Developed by', style: TextStyle(color: Colors.grey, fontSize: 11)),
                        SizedBox(height: 4),
                        Text('TecPro Software Home', style: TextStyle(color: Color(0xFF00C853), fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('Aruna Ruwandipa', style: TextStyle(color: Colors.white, fontSize: 13)),
                        SizedBox(height: 4),
                        Text('WhatsApp: 0715700312', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK', style: TextStyle(color: Color(0xFF00C853))),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(int index, String title, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: _selectedIndex == index ? const Color(0xFF00C853) : Colors.grey),
      title: Text(title, style: TextStyle(color: _selectedIndex == index ? const Color(0xFF00C853) : Colors.white)),
      selected: _selectedIndex == index,
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
        Navigator.pop(context);
      },
    );
  }

  void _shareDailyReport() async {
    final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final String reportText = """
📊 ENOLI PRODUCT - දෛනික වාර්තාව ($today)
--------------------------------------
ENOLI PRODUCT | Idi Appa Business
Contact: +94 78 235 3367
""";
    await Share.share(reportText);
  }
}

// ---------------- DASHBOARD SCREEN ----------------
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  double totalIncome = 0.0;
  double totalExpenses = 0.0;
  double totalDue = 0.0;
  double flourExpenses = 0.0;
  double coconutExpenses = 0.0;
  double otherExpenses = 0.0;
  double shopIncome = 0.0;
  double homeIncome = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchSummaryData();
  }

  void _fetchSummaryData() {
    _dbRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return;

      double fExp = 0, cExp = 0, oExp = 0, sInc = 0, hInc = 0, sDue = 0;

      if (data['flour'] != null) {
        (data['flour'] as Map).forEach((k, v) {
          fExp += double.tryParse(v['amount']?.toString() ?? '0') ?? 0;
        });
      }
      if (data['coconuts'] != null) {
        (data['coconuts'] as Map).forEach((k, v) {
          cExp += double.tryParse(v['amount']?.toString() ?? '0') ?? 0;
        });
      }
      if (data['other_expenses'] != null) {
        (data['other_expenses'] as Map).forEach((k, v) {
          oExp += double.tryParse(v['amount']?.toString() ?? '0') ?? 0;
        });
      }
      if (data['shops'] != null) {
        (data['shops'] as Map).forEach((k, v) {
          sInc += double.tryParse(v['paid_amount']?.toString() ?? '0') ?? 0;
          sDue += double.tryParse(v['due_amount']?.toString() ?? '0') ?? 0;
        });
      }
      if (data['home_sales'] != null) {
        (data['home_sales'] as Map).forEach((k, v) {
          hInc += double.tryParse(v['amount']?.toString() ?? '0') ?? 0;
        });
      }

      if (!mounted) return;
      setState(() {
        flourExpenses = fExp;
        coconutExpenses = cExp;
        otherExpenses = oExp;
        shopIncome = sInc;
        homeIncome = hInc;
        totalDue = sDue;

        totalIncome = shopIncome + homeIncome;
        totalExpenses = flourExpenses + coconutExpenses + otherExpenses;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    double netProfit = totalIncome - totalExpenses;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'දෛනික සාරාංශය (Daily Summary Overview)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00C853)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _statCard('මුළු ආදායම (Income)', 'රු. ${totalIncome.toStringAsFixed(2)}', Colors.greenAccent, Icons.trending_up),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard('මුළු වියදම (Expenses)', 'රු. ${totalExpenses.toStringAsFixed(2)}', Colors.redAccent, Icons.trending_down),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  'ශුද්ධ ලාභය (Net Profit)',
                  'රු. ${netProfit.toStringAsFixed(2)}',
                  netProfit >= 0 ? const Color(0xFF00C853) : Colors.orangeAccent,
                  Icons.monetization_on,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard('කඩවල හිඟ මුදල් (Total Due)', 'රු. ${totalDue.toStringAsFixed(2)}', Colors.amberAccent, Icons.account_balance_wallet),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('වියදම් සහ ආදායම් බෙදී යාම (Breakdown)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _breakdownRow('පිටි වියදම් (Flour Expenses)', flourExpenses, Colors.redAccent),
          _breakdownRow('පොල් වියදම් (Coconut Expenses)', coconutExpenses, Colors.orangeAccent),
          _breakdownRow('වෙනත් වියදම් (Other Expenses)', otherExpenses, Colors.amberAccent),
          _breakdownRow('කඩවලින් ආදායම (Shop Income)', shopIncome, Colors.greenAccent),
          _breakdownRow('ගෙදර විකිණුම් (Home Sales)', homeIncome, Colors.tealAccent),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _breakdownRow(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(fontSize: 14)),
            ],
          ),
          Text('රු. ${value.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ---------------- FLOUR STOCK SCREEN ----------------
class FlourStockScreen extends StatefulWidget {
  const FlourStockScreen({super.key});

  @override
  State<FlourStockScreen> createState() => _FlourStockScreenState();
}

class _FlourStockScreenState extends State<FlourStockScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child('flour');
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
  final _kgController = TextEditingController();
  final _amountController = TextEditingController();
  final _remainingKgController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('පිටි මිලදී ගැනීම් සහ ඉතිරි තොග (Flour Stock)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00C853))),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _dateController,
                        decoration: const InputDecoration(labelText: 'දිනය (Date)', prefixIcon: Icon(Icons.calendar_today)),
                        validator: (v) => v!.isEmpty ? 'දිනය ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _kgController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'මිලදී ගත් ප්‍රමාණය (kg)', prefixIcon: Icon(Icons.scale)),
                        validator: (v) => v!.isEmpty ? 'කිලෝග්‍රෑම් ගණන ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'වියදම් වූ මුදල (Amount රු.)', prefixIcon: Icon(Icons.attach_money)),
                        validator: (v) => v!.isEmpty ? 'මුදල ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _remainingKgController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'ඉතිරි පිටි ප්‍රමාණය (Remaining kg)', prefixIcon: Icon(Icons.inventory)),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C853),
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: _saveFlourData,
                        child: const Text('සේව් කරන්න (Save Flour Entry)', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('පෙර වාර්තා (Flour Records)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              _buildRecordsList(),
            ],
          ),
        ),
      ),
    );
  }

  void _saveFlourData() {
    if (_formKey.currentState!.validate()) {
      final String id = _dbRef.push().key!;
      _dbRef.child(id).set({
        'id': id,
        'date': _dateController.text.replaceAll('/', '-'),
        'kg': _kgController.text,
        'amount': _amountController.text,
        'remaining_kg': _remainingKgController.text.isEmpty ? '0' : _remainingKgController.text,
      }).then((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('පිටි දත්ත සාර්ථකව ඇතුළත් කෙරුණා!')));
        _kgController.clear();
        _amountController.clear();
        _remainingKgController.clear();
      });
    }
  }

  Widget _buildRecordsList() {
    return StreamBuilder(
      stream: _dbRef.onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('තවම දත්ත ඇතුළත් කර නැත'),
          );
        }
        final Map records = snapshot.data!.snapshot.value as Map;
        final list = records.values.toList();
        list.sort((a, b) => parseSafeDate(b['date']).compareTo(parseSafeDate(a['date'])));

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final item = list[i];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text('${item['date']} - මිලදී ගත් ප්‍රමාණය: ${item['kg']} kg'),
                subtitle: Text('වියදම: රු. ${item['amount']} | ඉතිරි: ${item['remaining_kg']} kg'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => _dbRef.child(item['id']).remove(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------- SHOPS SCREEN (BUNDLED + LONG PRESS HISTORY) ----------------
class ShopDeliveriesScreen extends StatefulWidget {
  const ShopDeliveriesScreen({super.key});

  @override
  State<ShopDeliveriesScreen> createState() => _ShopDeliveriesScreenState();
}

class _ShopDeliveriesScreenState extends State<ShopDeliveriesScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child('shops');
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
  final _shopController = TextEditingController();
  final _givenController = TextEditingController();
  final _returnedController = TextEditingController();
  final _unitPriceController = TextEditingController(text: "15");
  final _paidController = TextEditingController();

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: parseSafeDate(_dateController.text),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('කඩවල ගිණුම් (Shop Deliveries & Ledger)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00C853))),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        onTap: _pickDate,
                        decoration: const InputDecoration(
                          labelText: 'දිනය (Date - ක්ලික් කර තෝරන්න)',
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        validator: (v) => v!.isEmpty ? 'දිනය ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _shopController,
                        decoration: const InputDecoration(labelText: 'කඩයේ නම / අංකය (Shop Name)', prefixIcon: Icon(Icons.store)),
                        validator: (v) => v!.isEmpty ? 'කඩයේ නම ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _givenController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'දුන්න ගණන', prefixIcon: Icon(Icons.arrow_upward)),
                              validator: (v) => v!.isEmpty ? 'ගණන' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _returnedController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'ඉතිරි', prefixIcon: Icon(Icons.arrow_downward)),
                              validator: (v) => v!.isEmpty ? 'ඉතිරි ගණන' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _unitPriceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'එකක මිල (රු.)', prefixIcon: Icon(Icons.tag)),
                              validator: (v) => v!.isEmpty ? 'මිල' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _paidController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'දුන් මුදල (රු.)', prefixIcon: Icon(Icons.payments)),
                              validator: (v) => v!.isEmpty ? 'දුන් මුදල' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C853),
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: _saveShopData,
                        child: const Text('සේව් කරන්න (Save Delivery)', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'කඩවල Bundles (පරණ විස්තර බැලීමට ඔබාගෙන සිටින්න)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 4),
              const Text(
                'Hold / Tap a shop bundle to view full history sorted by date',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              _buildBundledShopList(),
            ],
          ),
        ),
      ),
    );
  }

  void _saveShopData() {
    if (_formKey.currentState!.validate()) {
      final double given = double.tryParse(_givenController.text) ?? 0;
      final double returned = double.tryParse(_returnedController.text) ?? 0;
      final double unitPrice = double.tryParse(_unitPriceController.text) ?? 15;
      final double paid = double.tryParse(_paidController.text) ?? 0;

      final double sold = given - returned;
      final double totalValue = sold * unitPrice;
      final double due = totalValue - paid;

      final String cleanDate = _dateController.text.trim().replaceAll('/', '-');
      final String cleanShop = _shopController.text.trim();

      final String id = _dbRef.push().key!;
      _dbRef.child(id).set({
        'id': id,
        'date': cleanDate,
        'shop_name': cleanShop,
        'given_qty': given.toInt(),
        'returned_qty': returned.toInt(),
        'sold_qty': sold.toInt(),
        'unit_price': unitPrice,
        'total_value': totalValue,
        'paid_amount': paid,
        'due_amount': due,
      }).then((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('කඩයේ දත්ත සාර්ථකව ඇතුළත් කෙරුණා!')));
        _shopController.clear();
        _givenController.clear();
        _returnedController.clear();
        _paidController.clear();
      });
    }
  }

  // Group records by shop name into Bundles
  Widget _buildBundledShopList() {
    return StreamBuilder(
      stream: _dbRef.onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('තවම දත්ත ඇතුළත් කර නැත'),
          );
        }

        final Map records = snapshot.data!.snapshot.value as Map;
        final Map<String, List> grouped = {};

        records.forEach((key, value) {
          final Map item = Map.from(value as Map);
          final String shopName = (item['shop_name'] ?? 'Unknown').toString().trim();
          grouped.putIfAbsent(shopName, () => []);
          grouped[shopName]!.add(item);
        });

        // Sort entries inside each bundle by date descending (newest first)
        grouped.forEach((shopName, items) {
          items.sort((a, b) => parseSafeDate(b['date']).compareTo(parseSafeDate(a['date'])));
        });

        // Sort bundles by latest delivery date descending
        final shopNames = grouped.keys.toList();
        shopNames.sort((a, b) {
          final latestA = parseSafeDate(grouped[a]!.first['date']);
          final latestB = parseSafeDate(grouped[b]!.first['date']);
          return latestB.compareTo(latestA);
        });

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: shopNames.length,
          itemBuilder: (context, i) {
            final String shopName = shopNames[i];
            final List items = grouped[shopName]!;

            int totalSold = 0;
            double totalPaid = 0;
            double totalDue = 0;
            for (final item in items) {
              totalSold += int.tryParse(item['sold_qty']?.toString() ?? '0') ?? 0;
              totalPaid += double.tryParse(item['paid_amount']?.toString() ?? '0') ?? 0;
              totalDue += double.tryParse(item['due_amount']?.toString() ?? '0') ?? 0;
            }
            final String latestDate = items.first['date'].toString().replaceAll('/', '-');

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onLongPress: () => _showShopHistoryModal(shopName, items),
                onTap: () => _showShopHistoryModal(shopName, items),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFF1E331E),
                        child: Icon(Icons.store, color: Color(0xFF00C853)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$shopName  (${items.length} වාර්තා)',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'අවසන් දිනය: $latestDate',
                              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                            ),
                            Text(
                              'මුළු විකුණූ: $totalSold | ගෙවා ඇත: රු. ${totalPaid.toStringAsFixed(0)}',
                              style: const TextStyle(fontSize: 12, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'හිඟ: රු. ${totalDue.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: totalDue > 0 ? Colors.amberAccent : const Color(0xFF00C853),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Icon(Icons.history, color: Colors.grey, size: 18),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Modal sheet showing all sorted past records for the selected shop
  void _showShopHistoryModal(String shopName, List items) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0E160E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.92,
          minChildSize: 0.4,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(4)),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$shopName - පරණ විස්තර',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00C853)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Color(0xFF1E331E), height: 1),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final item = items[i];
                      final double due = double.tryParse(item['due_amount']?.toString() ?? '0') ?? 0;
                      final String displayDate = item['date'].toString().replaceAll('/', '-');
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(
                            displayDate,
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          subtitle: Text(
                            'දුන්න: ${item['given_qty']} | ඉතිරි: ${item['returned_qty']} | විකුණූ: ${item['sold_qty']}\nගෙවා ඇත: රු. ${item['paid_amount']}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'හිඟ: රු. ${due.toStringAsFixed(0)}',
                                style: TextStyle(
                                  color: due > 0 ? Colors.amberAccent : const Color(0xFF00C853),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                                onPressed: () {
                                  _dbRef.child(item['id']).remove();
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ---------------- HOME SALES SCREEN ----------------
class HomeSalesScreen extends StatefulWidget {
  const HomeSalesScreen({super.key});

  @override
  State<HomeSalesScreen> createState() => _HomeSalesScreenState();
}

class _HomeSalesScreenState extends State<HomeSalesScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child('home_sales');
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
  final _qtyController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ගෙදර විකිණුම් (Home Retail Sales)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00C853))),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _dateController,
                        decoration: const InputDecoration(labelText: 'දිනය (Date)', prefixIcon: Icon(Icons.calendar_today)),
                        validator: (v) => v!.isEmpty ? 'දිනය ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'විකුණූ ගණන (Quantity)', prefixIcon: Icon(Icons.shopping_cart)),
                        validator: (v) => v!.isEmpty ? 'ගණන ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'ලැබුණු මුදල (Amount රු.)', prefixIcon: Icon(Icons.attach_money)),
                        validator: (v) => v!.isEmpty ? 'මුදල ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C853),
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: _saveHomeSales,
                        child: const Text('සේව් කරන්න (Save Home Sales)', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('පෙර ගෙදර විකිණුම් වාර්තා', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              _buildHomeSalesList(),
            ],
          ),
        ),
      ),
    );
  }

  void _saveHomeSales() {
    if (_formKey.currentState!.validate()) {
      final String id = _dbRef.push().key!;
      _dbRef.child(id).set({
        'id': id,
        'date': _dateController.text.replaceAll('/', '-'),
        'qty': _qtyController.text,
        'amount': _amountController.text,
      }).then((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ගෙදර විකිණුම් සාර්ථකව ඇතුළත් කෙරුණා!')));
        _qtyController.clear();
        _amountController.clear();
      });
    }
  }

  Widget _buildHomeSalesList() {
    return StreamBuilder(
      stream: _dbRef.onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return const Padding(padding: EdgeInsets.all(16.0), child: Text('තවම දත්ත ඇතුළත් කර නැත'));
        }
        final Map records = snapshot.data!.snapshot.value as Map;
        final list = records.values.toList();
        list.sort((a, b) => parseSafeDate(b['date']).compareTo(parseSafeDate(a['date'])));

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final item = list[i];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text('${item['date']} - විකුණූ ගණන: ${item['qty']}'),
                subtitle: Text('මුදල: රු. ${item['amount']}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => _dbRef.child(item['id']).remove(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------- COCONUT EXPENSES SCREEN ----------------
class CoconutExpensesScreen extends StatefulWidget {
  const CoconutExpensesScreen({super.key});

  @override
  State<CoconutExpensesScreen> createState() => _CoconutExpensesScreenState();
}

class _CoconutExpensesScreenState extends State<CoconutExpensesScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child('coconuts');
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
  final _qtyBoughtController = TextEditingController();
  final _amountController = TextEditingController();
  final _usedPerDayController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('පොල් වියදම් (Coconut Expenses)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00C853))),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _dateController,
                        decoration: const InputDecoration(labelText: 'දිනය (Date)', prefixIcon: Icon(Icons.calendar_today)),
                        validator: (v) => v!.isEmpty ? 'දිනය ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _qtyBoughtController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'මිලදී ගත් ගෙඩි ගණන (Nuts Bought)', prefixIcon: Icon(Icons.circle)),
                        validator: (v) => v!.isEmpty ? 'ගෙඩි ගණන ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'වියදම් වූ මුදල (Amount රු.)', prefixIcon: Icon(Icons.attach_money)),
                        validator: (v) => v!.isEmpty ? 'මුදල ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _usedPerDayController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'දිනට ගිය ගණන (Used per day)', prefixIcon: Icon(Icons.restaurant)),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C853),
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: _saveCoconutData,
                        child: const Text('සේව් කරන්න (Save Coconut Entry)', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('පොල් ගිණුම් වාර්තා', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              _buildCoconutList(),
            ],
          ),
        ),
      ),
    );
  }

  void _saveCoconutData() {
    if (_formKey.currentState!.validate()) {
      final String id = _dbRef.push().key!;
      _dbRef.child(id).set({
        'id': id,
        'date': _dateController.text.replaceAll('/', '-'),
        'qty_bought': _qtyBoughtController.text,
        'amount': _amountController.text,
        'used_per_day': _usedPerDayController.text.isEmpty ? '0' : _usedPerDayController.text,
      }).then((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('පොල් දත්ත සාර්ථකව ඇතුළත් කෙරුණා!')));
        _qtyBoughtController.clear();
        _amountController.clear();
        _usedPerDayController.clear();
      });
    }
  }

  Widget _buildCoconutList() {
    return StreamBuilder(
      stream: _dbRef.onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return const Padding(padding: EdgeInsets.all(16.0), child: Text('තවම දත්ත ඇතුළත් කර නැත'));
        }
        final Map records = snapshot.data!.snapshot.value as Map;
        final list = records.values.toList();
        list.sort((a, b) => parseSafeDate(b['date']).compareTo(parseSafeDate(a['date'])));

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final item = list[i];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text('${item['date']} - ගත් ගෙඩි ගණන: ${item['qty_bought']}'),
                subtitle: Text('වියදම: රු. ${item['amount']} | දිනට ගිය ගණන: ${item['used_per_day']}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => _dbRef.child(item['id']).remove(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------- OTHER EXPENSES SCREEN ----------------
class OtherExpensesScreen extends StatefulWidget {
  const OtherExpensesScreen({super.key});

  @override
  State<OtherExpensesScreen> createState() => _OtherExpensesScreenState();
}

class _OtherExpensesScreenState extends State<OtherExpensesScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child('other_expenses');
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
  final _itemController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('වෙනත් වියදම් (Gas, Dara, Bags, etc.)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00C853))),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _dateController,
                        decoration: const InputDecoration(labelText: 'දිනය (Date)', prefixIcon: Icon(Icons.calendar_today)),
                        validator: (v) => v!.isEmpty ? 'දිනය ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _itemController,
                        decoration: const InputDecoration(labelText: 'භාණ්ඩය / විස්තරය (Item / Expense Description)', prefixIcon: Icon(Icons.shopping_bag)),
                        validator: (v) => v!.isEmpty ? 'වියදම පිළිබඳ විස්තරයක් ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'වියදම් වූ මුදල (Amount රු.)', prefixIcon: Icon(Icons.attach_money)),
                        validator: (v) => v!.isEmpty ? 'මුදල ඇතුළත් කරන්න' : null,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C853),
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: _saveOtherExpense,
                        child: const Text('සේව් කරන්න (Save Expense)', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('වෙනත් වියදම් වාර්තා', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              _buildOtherExpensesList(),
            ],
          ),
        ),
      ),
    );
  }

  void _saveOtherExpense() {
    if (_formKey.currentState!.validate()) {
      final String id = _dbRef.push().key!;
      _dbRef.child(id).set({
        'id': id,
        'date': _dateController.text.replaceAll('/', '-'),
        'item_name': _itemController.text,
        'amount': _amountController.text,
      }).then((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('වියදම සාර්ථකව ඇතුළත් කෙරුණා!')));
        _itemController.clear();
        _amountController.clear();
      });
    }
  }

  Widget _buildOtherExpensesList() {
    return StreamBuilder(
      stream: _dbRef.onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return const Padding(padding: EdgeInsets.all(16.0), child: Text('තවම දත්ත ඇතුළත් කර නැත'));
        }
        final Map records = snapshot.data!.snapshot.value as Map;
        final list = records.values.toList();
        list.sort((a, b) => parseSafeDate(b['date']).compareTo(parseSafeDate(a['date'])));

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final item = list[i];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text('${item['date']} - ${item['item_name']}'),
                subtitle: Text('වියදම: රු. ${item['amount']}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => _dbRef.child(item['id']).remove(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
