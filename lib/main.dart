import 'package:flutter/material.dart';

void main() => runApp(const VegaDropApp());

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
          crossAxisAlignment: CrossAxisAlignment.start,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('నమస్కారం, Partner! / Hello, Partner!',
                  style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 8),
              const Text('Ready to deliver?',
                  style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isOnline ? 'మీరు ONLINE లో ఉన్నారు' : 'మీరు OFFLINE లో ఉన్నారు',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Switch(
                    value: isOnline,
                    activeColor: gold,
                    onChanged: (value) => setState(() => isOnline = value),
                  ),
                ],
              ),
              Text(
                isOnline ? 'You can receive delivery requests.' : 'ఆర్డర్లు పొందడానికి ONLINE చేయండి.',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: statCard('ఈ రోజు ఆదాయం', '₹0', Icons.currency_rupee)),
            const SizedBox(width: 12),
            Expanded(child: statCard('డెలివరీలు', '0', Icons.delivery_dining)),
          ],
        ),
        const SizedBox(height: 22),
        const Text('కొత్త ఆర్డర్ / Demo order',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (!isOnline)
          emptyState(Icons.toggle_on_outlined, 'ఆన్‌లైన్‌కు మారండి',
              'Go ONLINE to become available for delivery requests.')
        else if (delivered)
          emptyState(Icons.check_circle_outline, 'డెలివరీ పూర్తయింది',
              'Demo order completed. Real orders need a server connection.')
        else
          orderCard(),
        const SizedBox(height: 18),
        const Text('త్వరిత సూచనలు / Quick tips',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        tipTile(Icons.verified_user_outlined, 'మీ వివరాలు పూర్తి చేయండి', 'Complete your partner profile and verification.'),
        tipTile(Icons.bike_scooter, 'సురక్షితంగా డ్రైవ్ చేయండి', 'Wear a helmet and follow traffic rules.'),
      ],
    );
  }

  Widget statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: green),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ]),
    );
  }

  Widget orderCard() {
    final status = delivered ? 'Completed' : pickedUp ? 'Picked up' : accepted ? 'Accepted' : 'New request';
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('VEGA DEMO-1001', style: TextStyle(fontWeight: FontWeight.bold)),
            Chip(label: Text(status), backgroundColor: const Color(0xFFE7F5ED)),
          ]),
          const Divider(height: 24),
          const Row(children: [
            Icon(Icons.storefront, color: green),
            SizedBox(width: 10),
            Expanded(child: Text('Pickup: Benz Circle, Vijayawada\nపికప్ స్థలం', style: TextStyle(height: 1.5))),
          ]),
          const SizedBox(height: 14),
          const Row(children: [
            Icon(Icons.location_on, color: Colors.redAccent),
            SizedBox(width: 10),
            Expanded(child: Text('Drop: Governorpet, Vijayawada\nడెలివరీ స్థలం', style: TextStyle(height: 1.5))),
          ]),
          const SizedBox(height: 14),
          const Row(children: [
            Icon(Icons.currency_rupee, color: green),
            SizedBox(width: 6),
            Text('Demo payout: ₹45', style: TextStyle(fontWeight: FontWeight.bold)),
            Spacer(),
            Icon(Icons.two_wheeler, size: 20),
            SizedBox(width: 4),
            Text('Bike'),
          ]),
          const SizedBox(height: 16),
          if (!accepted)
            SizedBox(width: double.infinity, child: FilledButton(
              onPressed: () => setState(() => accepted = true),
              child: const Text('ఆర్డర్ అంగీకరించండి / Accept order'),
            ))
          else if (!pickedUp)
            SizedBox(width: double.infinity, child: FilledButton(
              onPressed: () => setState(() => pickedUp = true),
              child: const Text('పికప్ పూర్తయింది / Mark picked up'),
            ))
          else if (!delivered)
            SizedBox(width: double.infinity, child: FilledButton(
              onPressed: () => setState(() => delivered = true),
              child: const Text('డెలివరీ పూర్తయింది / Complete delivery'),
            ))
          else
            const Text('డెలివరీ విజయవంతంగా పూర్తయింది!', style: TextStyle(color: green, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('ఇది UI పరీక్ష కోసం ఇచ్చిన డెమో ఆర్డర్ మాత్రమే; నిజమైన కస్టమర్ ఆర్డర్ కాదు.',
              style: TextStyle(fontSize: 11, color: Colors.black54)),
        ]),
      ),
    );
  }

  Widget emptyState(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        Icon(icon, size: 42, color: navy),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 5),
        Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
      ]),
    );
  }

  Widget tipTile(IconData icon, String title, String subtitle) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: green),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
      ),
    );
  }

  Widget earningsPage() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('ఆదాయం / Earnings', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      statCard('ఈ రోజు ఆదాయం / Today', '₹0', Icons.today),
      const SizedBox(height: 12),
      statCard('ఈ వారం / This week', '₹0', Icons.date_range),
      const SizedBox(height: 12),
      statCard('మొత్తం డెలివరీలు / Total deliveries', '0', Icons.inventory_2_outlined),
      const SizedBox(height: 16),
      const Text('మీ నిజమైన ఆదాయం ఇక్కడ చూపించడానికి backend మరియు payout వ్యవస్థను కనెక్ట్ చేయాలి.',
          style: TextStyle(color: Colors.black54)),
    ]);
  }

  Widget profilePage() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const CircleAvatar(radius: 38, backgroundColor: navy, child: Icon(Icons.person, color: Colors.white, size: 42)),
      const SizedBox(height: 12),
      const Center(child: Text('VEGA DROP Partner', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
      const Center(child: Text('Vijayawada • Bike Partner')),
      const SizedBox(height: 20),
      profileTile(Icons.person_outline, 'వ్యక్తిగత వివరాలు / Personal details'),
      profileTile(Icons.badge_outlined, 'డాక్యుమెంట్లు / Documents'),
      profileTile(Icons.account_balance, 'బ్యాంక్ వివరాలు / Bank details'),
      profileTile(Icons.help_outline, 'సహాయం / Help & support'),
      profileTile(Icons.privacy_tip_outlined, 'గోప్యతా విధానం / Privacy policy'),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: () => showMessage('Logout flow will be added with secure login.'),
        icon: const Icon(Icons.logout),
        label: const Text('లాగ్ అవుట్ / Log out'),
      ),
    ]);
  }

  Widget profileTile(IconData icon, String title) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: navy),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showMessage('ఈ ఫీచర్ backend integration తర్వాత అందుబాటులో ఉంటుంది.'),
      ),
    );
  }
}
