import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/core/constants/app_colors.dart';
import 'package:cantine_universitaire/core/constants/app_strings.dart';
import 'package:cantine_universitaire/features/crowd_level/providers/crowd_providers.dart';

class CrowdScreen extends ConsumerStatefulWidget {
  const CrowdScreen({super.key});

  @override
  ConsumerState<CrowdScreen> createState() => _CrowdScreenState();
}

class _CrowdScreenState extends ConsumerState<CrowdScreen> {
  String _selectedCanteen = 'all';

  @override
  Widget build(BuildContext context) {
    final crowdLevels = ref.watch(crowdLevelsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.crowdLevels),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(crowdLevelsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Legend
              _buildLegend(),
              const SizedBox(height: 16),

              // Canteen Filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All Canteens', 'all'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Main Canteen', 'main'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Engineering', 'engineering'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Sports', 'sports'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Canteen Cards
              crowdLevels.when(
                data: (data) => Column(
                  children: [
                    if (_selectedCanteen == 'all' || _selectedCanteen == 'main')
                      _buildCanteenCard(
                        'Main Canteen',
                        'Building A, Ground Floor',
                        data['main'],
                      ),
                    if (_selectedCanteen == 'all' ||
                        _selectedCanteen == 'engineering')
                      _buildCanteenCard(
                        'Engineering Canteen',
                        'Engineering Building, 2nd Floor',
                        data['engineering'],
                      ),
                    if (_selectedCanteen == 'all' || _selectedCanteen == 'sports')
                      _buildCanteenCard(
                        'Sports Canteen',
                        'Sports Complex',
                        data['sports'],
                      ),
                  ],
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text('Error: $error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(crowdLevelsProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Report Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showReportDialog(context),
                  icon: const Icon(Icons.report_outlined),
                  label: const Text(AppStrings.reportCrowd),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Peak Hours Info
              _buildPeakHoursCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _legendItem('Empty', AppColors.crowdEmpty),
            _legendItem('Low', AppColors.crowdLow),
            _legendItem('Medium', AppColors.crowdMedium),
            _legendItem('High', AppColors.crowdHigh),
            _legendItem('Packed', AppColors.crowdPacked),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedCanteen == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedCanteen = value;
        });
      },
      selectedColor: AppColors.primary,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }

  Widget _buildCanteenCard(String name, String location, dynamic data) {
    final currentCount = data?['currentCount'] ?? 0;
    final maxCapacity = data?['maxCapacity'] ?? 100;
    final status = data?['status'] ?? 'low';
    final percentage = maxCapacity > 0 ? currentCount / maxCapacity : 0.0;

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
                value: percentage,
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
                  '$currentCount / $maxCapacity people',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  '${(percentage * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeakHoursCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.access_time, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  AppStrings.peakHours,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _peakHourRow('11:30 AM - 1:00 PM', 'Lunch rush', true),
            _peakHourRow('12:00 PM - 2:00 PM', 'Busiest period', true),
            _peakHourRow('7:30 AM - 9:00 AM', 'Breakfast', false),
            _peakHourRow('6:00 PM - 8:00 PM', 'Dinner', false),
          ],
        ),
      ),
    );
  }

  Widget _peakHourRow(String time, String label, bool isPeak) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isPeak ? Icons.warning_amber : Icons.check_circle,
            size: 16,
            color: isPeak ? Colors.orange : AppColors.success,
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: const TextStyle(fontSize: 12),
          ),
          const Spacer(),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isPeak ? Colors.orange : AppColors.success,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    String selectedLevel = 'low';
    int waitMinutes = 10;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text(AppStrings.reportCrowd),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('How busy is it right now?'),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _reportOption('Empty', 'empty', 0, selectedLevel, (level) {
                      setDialogState(() {
                        selectedLevel = level;
                        waitMinutes = 0;
                      });
                    }),
                    _reportOption('Low', 'low', 5, selectedLevel, (level) {
                      setDialogState(() {
                        selectedLevel = level;
                        waitMinutes = 5;
                      });
                    }),
                    _reportOption(
                        'Medium', 'medium', 15, selectedLevel, (level) {
                      setDialogState(() {
                        selectedLevel = level;
                        waitMinutes = 15;
                      });
                    }),
                    _reportOption('High', 'high', 25, selectedLevel, (level) {
                      setDialogState(() {
                        selectedLevel = level;
                        waitMinutes = 25;
                      });
                    }),
                    _reportOption(
                        'Packed', 'packed', 45, selectedLevel, (level) {
                      setDialogState(() {
                        selectedLevel = level;
                        waitMinutes = 45;
                      });
                    }),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Estimated wait: $waitMinutes minutes',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Thank you for your report!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Submit'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _reportOption(
    String label,
    String value,
    int wait,
    String selected,
    Function(String) onSelect,
  ) {
    final isSelected = selected == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelect(value),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }
}
