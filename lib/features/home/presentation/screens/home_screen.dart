import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/core/constants/app_colors.dart';
import 'package:cantine_universitaire/core/constants/app_strings.dart';
import 'package:cantine_universitaire/app/routes.dart';
import 'package:cantine_universitaire/features/auth/providers/auth_providers.dart';
import 'package:cantine_universitaire/features/home/presentation/widgets/quick_action_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeTab(context, currentUser),
          const _CrowdLevelTab(),
          const _MenuTab(),
          const _OrdersTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: AppStrings.home,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: AppStrings.crowdLevels,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu_outlined),
            activeIcon: Icon(Icons.restaurant_menu),
            label: AppStrings.menu,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: AppStrings.myOrders,
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context, AsyncValue<dynamic> userAsync) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.welcomeBack} 👋',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      userAsync.when(
                        data: (user) => user?.displayName ?? 'Student',
                        loading: () => 'Student',
                        error: (_, __) => 'Student',
                      ),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    _showProfileMenu(context);
                  },
                  icon: const CircleAvatar(
                    backgroundColor: AppColors.primaryContainer,
                    child: Icon(Icons.person, color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Actions
            const Text(
              AppStrings.quickActions,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.people,
                    title: AppStrings.crowdLevels,
                    subtitle: 'Live crowd data',
                    color: AppColors.crowdEmpty,
                    onTap: () => setState(() => _currentIndex = 1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.restaurant_menu,
                    title: AppStrings.viewMenu,
                    subtitle: "Today's meals",
                    color: AppColors.secondary,
                    onTap: () => setState(() => _currentIndex = 2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.shopping_bag,
                    title: AppStrings.preOrder,
                    subtitle: 'Reserve your meal',
                    color: Colors.orange,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.preOrder),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.account_balance_wallet,
                    title: AppStrings.wallet,
                    subtitle: 'Your balance',
                    color: Colors.purple,
                    onTap: () => _showWalletDialog(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Wallet Balance Card
            _buildWalletCard(userAsync),
            const SizedBox(height: 24),

            // Announcements
            const Text(
              'Announcements',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildAnnouncementCard(
              'New Menu Available!',
              'Check out today\'s delicious meals',
              Icons.restaurant,
              AppColors.primary,
            ),
            const SizedBox(height: 8),
            _buildAnnouncementCard(
              'Express Line Open',
              'Pre-order to skip the line',
              Icons.speed,
              AppColors.secondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletCard(AsyncValue<dynamic> userAsync) {
    return Card(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(
              Icons.account_balance_wallet,
              color: Colors.white,
              size: 48,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppStrings.walletBalance,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${userAsync.when(
                      data: (user) => user?.walletBalance.toStringAsFixed(0) ?? '0',
                      loading: () => '0',
                      error: (_, __) => '0',
                    )} DZD',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => _showWalletDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
              ),
              child: const Text('Top Up'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text(
                AppStrings.logout,
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                ref.read(authProvider.notifier).logout();
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showWalletDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                AppStrings.topUpWallet,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Select amount to top up:',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [100, 200, 500, 1000].map((amount) {
                  return ActionChip(
                    label: Text('$amount DZD'),
                    onPressed: () {
                      Navigator.pop(context);
                      // Navigate to payment
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// Crowd Level Tab
class _CrowdLevelTab extends StatelessWidget {
  const _CrowdLevelTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.crowdLevels,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Live occupancy updates',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: [
                  _buildCanteenCard(
                    context,
                    'Main Canteen',
                    'Building A, Ground Floor',
                    0.45,
                    'medium',
                    15,
                  ),
                  _buildCanteenCard(
                    context,
                    'Engineering Canteen',
                    'Engineering Building',
                    0.78,
                    'high',
                    25,
                  ),
                  _buildCanteenCard(
                    context,
                    'Sports Canteen',
                    'Sports Complex',
                    0.2,
                    'low',
                    5,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCanteenCard(
    BuildContext context,
    String name,
    String location,
    double occupancy,
    String status,
    int waitMinutes,
  ) {
    Color statusColor;
    String statusText;

    switch (status) {
      case 'empty':
        statusColor = AppColors.crowdEmpty;
        statusText = AppStrings.empty;
        break;
      case 'low':
        statusColor = AppColors.crowdLow;
        statusText = AppStrings.low;
        break;
      case 'medium':
        statusColor = AppColors.crowdMedium;
        statusText = AppStrings.medium;
        break;
      case 'high':
        statusColor = AppColors.crowdHigh;
        statusText = AppStrings.high;
        break;
      case 'packed':
        statusColor = AppColors.crowdPacked;
        statusText = AppStrings.packed;
        break;
      default:
        statusColor = AppColors.crowdLow;
        statusText = AppStrings.low;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        location,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Occupancy Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: occupancy,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(occupancy * 100).toInt()}% occupied',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  waitMinutes > 0 ? '~$waitMinutes min wait' : 'No wait!',
                  style: TextStyle(
                    fontSize: 12,
                    color: waitMinutes > 10 ? AppColors.error : AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  _showReportDialog(context, name);
                },
                icon: const Icon(Icons.report_outlined, size: 18),
                label: const Text(AppStrings.reportCrowd),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReportDialog(BuildContext context, String canteenName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Report: $canteenName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('How busy is it right now?'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildReportChip(context, 'Empty', AppColors.crowdEmpty, 0),
                _buildReportChip(context, 'Low', AppColors.crowdLow, 10),
                _buildReportChip(context, 'Medium', AppColors.crowdMedium, 20),
                _buildReportChip(context, 'High', AppColors.crowdHigh, 30),
                _buildReportChip(context, 'Packed', AppColors.crowdPacked, 45),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildReportChip(
    BuildContext context,
    String label,
    Color color,
    int waitMinutes,
  ) {
    return ActionChip(
      avatar: Icon(Icons.circle, size: 8, color: color),
      label: Text(label),
      onPressed: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reported: $label crowd level'),
            backgroundColor: AppColors.success,
          ),
        );
      },
    );
  }
}

// Menu Tab
class _MenuTab extends StatelessWidget {
  const _MenuTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.menu,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Category Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildCategoryChip('All', true),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Breakfast', false),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Lunch', false),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Dinner', false),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  _buildMenuCard(
                    context,
                    'Couscous',
                    'Traditional Algerian couscous with vegetables and meat',
                    150,
                    'Lunch',
                    ['Halal', 'High Protein'],
                    4.5,
                    128,
                  ),
                  _buildMenuCard(
                    context,
                    'Chorba',
                    'Traditional soup with vermicelli and chickpeas',
                    80,
                    'Lunch',
                    ['Halal', 'Vegetarian'],
                    4.2,
                    89,
                  ),
                  _buildMenuCard(
                    context,
                    'Pasta Bolognese',
                    'Italian pasta with meat sauce',
                    120,
                    'Lunch',
                    ['Halal'],
                    4.0,
                    67,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {},
      selectedColor: AppColors.primary,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    String name,
    String description,
    double price,
    String category,
    List<String> tags,
    double rating,
    int ratingCount,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.restaurant,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            '$rating ($ratingCount)',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const Spacer(),
                          Text(
                            '$price DZD',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: tags
                  .map((tag) => Chip(
                        label: Text(
                          tag,
                          style: const TextStyle(fontSize: 10),
                        ),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.preOrder);
                },
                icon: const Icon(Icons.shopping_bag),
                label: const Text('Pre-Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Orders Tab
class _OrdersTab extends StatelessWidget {
  const _OrdersTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  AppStrings.orderHistory,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 80,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.noOrders,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Place your first order!',
                      style: TextStyle(
                        color: Colors.grey[400],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.menu);
                      },
                      icon: const Icon(Icons.restaurant_menu),
                      label: const Text('Browse Menu'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
