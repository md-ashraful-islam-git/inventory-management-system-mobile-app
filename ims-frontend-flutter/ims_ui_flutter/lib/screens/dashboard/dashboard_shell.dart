import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../core/app_theme.dart';
import '../auth/login_screen.dart';
import '../category/category_list_screen.dart';
import '../product/product_grid_screen.dart';
import '../product/product_form_screen.dart';
import '../supplier/supplier_list_screen.dart';
import '../transaction/transaction_list_screen.dart';
import '../transaction/purchase_form_screen.dart';
import '../transaction/sell_form_screen.dart';
import '../profile/profile_screen.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/product_provider.dart';
import '../../models/transaction_model.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _selectedIndex = 0;

  final List<String> _titles = [
    'Dashboard',
    'Transactions',
    'Categories',
    'Products',
    'Suppliers',
    'Purchase',
    'Sell',
    'Profile',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context); // Close drawer
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
      transactionProvider.fetchStats();
      transactionProvider.fetchTransactions(page: 0, size: 5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        leading: _selectedIndex != 0 
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => setState(() => _selectedIndex = 0),
            )
          : Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
        title: Text(_titles[_selectedIndex]),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.surfaceGrey),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: AppTheme.primaryTeal,
                child: Icon(Icons.inventory, color: Colors.white, size: 40),
              ),
              accountName: Text(authProvider.user?.name ?? 'Admin User', style: const TextStyle(fontWeight: FontWeight.bold)),
              accountEmail: Text(authProvider.user?.email ?? 'admin@ims.com'),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem(0, Icons.dashboard_outlined, 'Dashboard'),
                  _buildDrawerItem(1, Icons.history_outlined, 'Transactions'),
                  _buildDrawerItem(2, Icons.category_outlined, 'Categories'),
                  _buildDrawerItem(3, Icons.inventory_2_outlined, 'Products'),
                  _buildDrawerItem(4, Icons.local_shipping_outlined, 'Suppliers'),
                  const Divider(color: Colors.white10),
                  _buildDrawerItem(5, Icons.shopping_cart_outlined, 'Purchase'),
                  _buildDrawerItem(6, Icons.sell_outlined, 'Sell'),
                  const Divider(color: Colors.white10),
                  _buildDrawerItem(7, Icons.person_outline, 'Profile'),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.redAccent),
                    title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
                    onTap: () async {
                      Navigator.pop(context);
                      await authProvider.logout();
                    },
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('v1.0.0', style: TextStyle(color: AppTheme.textGrey, fontSize: 12)),
            ),
          ],
        ),
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getBottomNavIndex(_selectedIndex),
        onTap: _onBottomNavTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.surfaceGrey,
        selectedItemColor: AppTheme.primaryTeal,
        unselectedItemColor: AppTheme.textGrey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), label: 'Products'),
          BottomNavigationBarItem(icon: Icon(Icons.history_outlined), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
      floatingActionButton: (_selectedIndex == 0 || _selectedIndex == 3)
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProductFormScreen()),
                ).then((_) {
                  Provider.of<ProductProvider>(context, listen: false).fetchProducts();
                });
              },
              backgroundColor: AppTheme.primaryTeal,
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            )
          : null,
    );
  }

  int _getBottomNavIndex(int index) {
    if (index == 0) return 0;
    if (index == 3) return 1;
    if (index == 1) return 2;
    if (index == 7) return 3;
    return 0;
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      if (index == 0) _selectedIndex = 0;
      if (index == 1) _selectedIndex = 3;
      if (index == 2) _selectedIndex = 1;
      if (index == 3) _selectedIndex = 7;
    });
  }

  Widget _buildDrawerItem(int index, IconData icon, String title) {
    final isSelected = _selectedIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppTheme.primaryTeal : AppTheme.textGrey),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppTheme.primaryTeal : AppTheme.textWhite,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: () => _onItemTapped(index),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardContent();
      case 1:
        return const TransactionListScreen();
      case 2:
        return const CategoryListScreen();
      case 3:
        return const ProductGridScreen();
      case 4:
        return const SupplierListScreen();
      case 5:
        return const PurchaseFormScreen();
      case 6:
        return const SellFormScreen();
      case 7:
        return const ProfileScreen();
      default:
        return _buildDashboardContent();
    }
  }

  Widget _buildDashboardContent() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final stats = provider.stats;
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Overview', style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 8),
              Text('Track your business performance', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 32),
              GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                childAspectRatio: 1.1,
                children: [
                  StatCard(
                    title: 'Total Revenue', 
                    value: stats?.totalSales.toStringAsFixed(0) ?? '0', 
                    icon: Icons.analytics_outlined, 
                    color: AppTheme.successGreen
                  ),
                  StatCard(
                    title: 'Current Stock', 
                    value: stats?.totalProducts.toString() ?? '0', 
                    icon: Icons.layers_outlined, 
                    color: AppTheme.primaryTeal
                  ),
                  StatCard(
                    title: 'Low Alerts', 
                    value: stats?.lowStockCount.toString() ?? '0', 
                    icon: Icons.notification_important_outlined, 
                    color: AppTheme.errorRed
                  ),
                  StatCard(
                    title: 'Partners', 
                    value: stats?.totalSuppliers.toString() ?? '0', 
                    icon: Icons.handshake_outlined, 
                    color: Colors.orangeAccent
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge),
                  TextButton(
                    onPressed: () => setState(() => _selectedIndex = 1),
                    child: const Text('View Report', style: TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildRecentTransactionsList(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentTransactionsList(TransactionProvider provider) {
    if (provider.isLoading && provider.transactions.isEmpty) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(40.0),
        child: CircularProgressIndicator(color: AppTheme.primaryTeal),
      ));
    }
    if (provider.transactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: AppTheme.surfaceGrey,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: const Column(
          children: [
            Icon(Icons.history_toggle_off, color: AppTheme.textGrey, size: 48),
            SizedBox(height: 16),
            Text('No recent activity found', style: TextStyle(color: AppTheme.textGrey)),
          ],
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.transactions.length > 5 ? 5 : provider.transactions.length,
      itemBuilder: (context, index) {
        final t = provider.transactions[index];
        final isPositive = t.transactionType == TransactionType.SALE;
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.surfaceGrey,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.03)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isPositive ? AppTheme.successGreen : AppTheme.errorRed).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isPositive ? Icons.add_chart_outlined : Icons.shopping_bag_outlined,
                  color: isPositive ? AppTheme.successGreen : AppTheme.errorRed,
                  size: 22,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.product?.name ?? 'Stock Movement', style: const TextStyle(color: AppTheme.textWhite, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(t.transactionType.toString().split('.').last, style: const TextStyle(color: AppTheme.textGrey, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          t.createdAt != null ? DateFormat('MMM dd, HH:mm').format(t.createdAt!) : '',
                          style: const TextStyle(color: AppTheme.textGrey, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isPositive ? '+' : '-'}${t.totalPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: isPositive ? AppTheme.successGreen : AppTheme.errorRed,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text('Qty: ${t.totalProducts}', style: const TextStyle(color: AppTheme.textGrey, fontSize: 11)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.03),
            Colors.transparent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.02),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value, 
                style: GoogleFonts.outfit(
                  fontSize: 26, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.white, 
                  letterSpacing: -0.8
                )
              ),
              const SizedBox(height: 4),
              Text(
                title.toUpperCase(), 
                style: const TextStyle(
                  fontSize: 10, 
                  color: AppTheme.textGrey, 
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2
                )
              ),
            ],
          ),
        ],
      ),
    );
  }
}
