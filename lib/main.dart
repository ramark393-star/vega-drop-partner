import 'package:flutter/material.dart';

void main() {
  runApp(const VegaDropPartnerApp());
}

class VegaDropPartnerApp extends StatefulWidget {
  const VegaDropPartnerApp({super.key});

  @override
  State<VegaDropPartnerApp> createState() => _VegaDropPartnerAppState();
}

class _VegaDropPartnerAppState extends State<VegaDropPartnerApp> {
  bool isDarkMode = true;

  @override
  Widget me(BuildContext context) {
    return MaterialApp(
      title: 'VEGA DROP Partner',
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFF6366F1),
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6366F1),
          secondary: Color(0xFF10B981),
          surface: Color(0xFF1E293B),
        ),
      ),
      home: DeliveryPartnerHomeScreen(
        isDarkMode: isDarkMode,
        onToggleTheme: () => setState(() => isDarkMode = !isDarkMode),
      ),
    );
  }
}

class DeliveryPartnerHomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  const DeliveryPartnerHomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<DeliveryPartnerHomeScreen> createState() => _DeliveryPartnerHomeScreenState();
}

class _DeliveryPartnerHomeScreenState extends State<DeliveryPartnerHomeScreen> {
  int _selectedIndex = 0;
  bool _isOnline = true;
  double _todayEarnings = 1485.50;
  int _completedOrders = 12;

  final List<Map<String, dynamic>> _activeDeliveries = [
    {
      'id': 'ORD-9842',
      'pickup': 'Bawarchi Restaurant, MG Road',
      'dropoff': 'Plot 42, Gayatri Nagar',
      'customer': 'Rahul Sharma',
      'amount': '₹165.00',
      'status': 'Picking Up',
      'dist': '2.4 km',
    },
    {
      'id': 'ORD-9845',
      'pickup': 'Spice Express, Vijayawada',
      'dropoff': 'Flat 302, Green Meadows',
      'customer': 'Priya Verma',
      'amount': '₹210.00',
      'status': 'Order Assigned',
      'dist': '4.1 km',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.two_wheeler, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              'VEGA DROP Partner',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.wb_sunny : Icons.nightlight_round),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardTab(),
          _buildOrdersTab(),
          _buildEarningsTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.local_shipping_rounded), label: 'Deliveries'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Earnings'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Status Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isOnline
                  ? [const Color(0xFF10B981), const Color(0xFF059669)]
                  : [const Color(0xFF64748B), const Color(0xFF475569)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: (_isOnline ? Colors.green : Colors.grey).withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isOnline ? 'YOU ARE ONLINE' : 'YOU ARE OFFLINE',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isOnline ? 'Ready to receive orders' : 'Switch online to accept deliveries',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              Switch(
                value: _isOnline,
                activeColor: Colors.white,
                onChanged: (val) => setState(() => _isOnline = val),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Quick Stats Grid
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Today\'s Earnings',
                '₹${_todayEarnings.toStringAsFixed(2)}',
                Icons.payments_rounded,
                Colors.amber,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Completed',
                '$_completedOrders Orders',
                Icons.task_alt_rounded,
                Colors.tealAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        const Text(
          'Active Requests',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        ..._activeDeliveries.map((ord) => _buildDeliveryCard(ord)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildDeliveryCard(Map<String, dynamic> ord) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Chip(
                label: Text(ord['status']),
                backgroundColor: const Color(0xFF6366F1).withOpacity(0.15),
                side: BorderSide.none,
              ),
              Text(
                ord['amount'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.storefront_rounded, size: 18, color: Colors.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ord['pickup'],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on_rounded, size: 18, color: Colors.redAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ord['dropoff'],
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Accepted ${ord['id']}')),
                    );
                  },
                  child: const Text('Accept Order'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView.builder(
        itemCount: _activeDeliveries.length,
        itemBuilder: (ctx, idx) => _buildDeliveryCard(_activeDeliveries[idx]),
      ),
    );
  }

  Widget _buildEarningsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              const Text('Weekly Payout Balance', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              const Text(
                '₹8,920.00',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF6366F1),
                ),
                onPressed: () {},
                icon: const Icon(Icons.account_balance_rounded),
                label: const Text('Withdraw Funds'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: Color(0xFF6366F1),
            child: Icon(Icons.person, size: 40, color: Colors.white),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text('Partner #VD-4920', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const Center(
          child: Text('Rating: 4.9 ★ (150+ Deliveries)', style: TextStyle(color: Colors.grey)),
        ),
        const SizedBox(height: 24),
        const ListTile(
          leading: Icon(Icons.directions_bike),
          title: Text('Vehicle Info'),
          subtitle: Text('Honda Activa 6G - AP 16 AB 1234'),
        ),
        const ListTile(
          leading: Icon(Icons.verified_user),
          title: Text('Verification Status'),
          subtitle: Text('Documents Verified ✓', style: TextStyle(color: Colors.green)),
        ),
      ],
    );
  }
}
