import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {}
  runApp(const VegaDropApp());
}

const navy = Color(0xFF142F46);
const gold = Color(0xFFF6C445);
const green = Color(0xFF18865B);

class VegaDropApp extends StatelessWidget {
  const VegaDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VEGA DROP Partner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const PartnerHomePage(),
    );
  }
}

class PartnerHomePage extends StatefulWidget {
  const PartnerHomePage({super.key});

  @override
  State<PartnerHomePage> createState() => _PartnerHomePageState();
}

class _PartnerHomePageState extends State<PartnerHomePage> {
  bool isOnline = false;
  int selectedTab = 0;
  bool accepted = false;
  bool pickedUp = false;
  bool delivered = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      dashboard(),
      earningsPage(),
      profilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('VEGA DROP', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            Text('PARTNER • విజయవాడ', style: TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => showMessage('కొత్త నోటిఫికేషన్లు లేవు • No new notifications'),
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: pages[selectedTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) => setState(() => selectedTab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Earnings'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('నమస్కారం, Partner! / Hello, Partner!',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 8),
              const Text('Ready to deliver?',
                style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isOnline ? 'ఆన్‌లైన్ • Online' : 'ఆఫ్‌లైన్ • Offline',
                    style: TextStyle(color: isOnline ? gold : Colors.white70, fontWeight: FontWeight.bold)),
                  Switch(
                    value: isOnline,
                    activeColor: gold,
                    onChanged: (v) => setState(() {
                      isOnline = v;
                      showMessage(v ? 'మీరు ఆన్‌లైన్‌లోకి వచ్చారు' : 'మీరు ఆఫ్‌లైన్‌లోకి వెళ్లారు');
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!isOnline)
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'ఆర్డర్లు స్వీకరించడానికి ఆన్‌లైన్ స్విచ్ ఆన్ చేయండి\nTurn on online switch to start receiving orders.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          )
        else
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ప్రస్తుత ఆర్డర్ • Active Order',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: navy)),
                  const Divider(height: 24),
                  const Text('Order #VD-8942', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 6),
                  const Text('పికప్: బెసెంట్ రోడ్డు, విజయవాడ', style: TextStyle(color: Colors.black87)),
                  const Text('డ్రాప్: బందర్ రోడ్డు, విజయవాడ', style: TextStyle(color: Colors.black87)),
                  const SizedBox(height: 12),
                  const Text('సంపాదన • Payout: ₹145', style: TextStyle(fontWeight: FontWeight.bold, color: green, fontSize: 16)),
                  const SizedBox(height: 16),
                  if (!accepted)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
                      onPressed: () => setState(() {
                        accepted = true;
                        showMessage('ఆర్డర్ స్వీకరించబడింది • Order accepted');
                      }),
                      child: const Text('ఆర్డర్ అంగీకరించు • Accept Order'),
                    )
                  else ...[
                    CheckboxListTile(
                      value: pickedUp,
                      title: const Text('ఆర్డర్ పికప్ చేయబడింది • Item Picked Up'),
                      onChanged: (v) => setState(() => pickedUp = v ?? false),
                    ),
                    CheckboxListTile(
                      value: delivered,
                      enabled: pickedUp,
                      title: const Text('డెలివరీ పూర్తయింది • Item Delivered'),
                      onChanged: (v) => setState(() {
                        delivered = v ?? false;
                        if (delivered) {
                          showMessage('డెలివరీ విజయవంతంగా పూర్తయింది! • Order Completed!');
                        }
                      }),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget earningsPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            title: Text('ఈరోజు సంపాదన • Today\'s Earnings'),
            subtitle: Text('₹680 • 5 డెలివరీలు'),
          ),
        ),
        Card(
          child: ListTile(
            title: Text('ఈ వారం సంపాదన • Weekly Earnings'),
            subtitle: Text('₹4,250 • 31 డెలివరీలు'),
          ),
        ),
      ],
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            leading: Icon(Icons.person),
            title: Text('రమేష్ వర్మ • Ramesh Varma'),
            subtitle: Text('ID: VD-PARTNER-409'),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.two_wheeler),
            title: Text('వాహనం • Vehicle'),
            subtitle: Text('AP 16 XX 1234 (Bike)'),
          ),
        ),
      ],
    );
  }
}
