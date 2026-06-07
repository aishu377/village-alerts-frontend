import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/alert_provider.dart';
import '../providers/location_provider.dart';
import '../widgets/cropxplore_logo.dart';
import '../widgets/alert_card.dart';
import '../utils/app_colors.dart';
import '../models/alert_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final loc = context.read<LocationProvider>();
    final ap = context.read<AlertProvider>();
    await ap.fetchAlerts(
      lat: loc.latitude,
      lon: loc.longitude,
      district: loc.district,
    );
    if (loc.latitude != null) {
      await ap.fetchWeather(loc.latitude!, loc.longitude!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationProvider>();
    final ap = context.watch<AlertProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              // ── Top bar: Logo + Help ──────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Center(child: CropXploreLogo(height: 80)),
                      ),
                      // Help button — green outlined pill
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.help_outline,
                            size: 16, color: AppColors.primary),
                        label: const Text(
                          'Help',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Page title + location subtitle ────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Alerts',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (loc.hasLocation)
                        Row(
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.textSecondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.location_on_outlined,
                              size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 2),
                          Text(
                            loc.locationLine.isNotEmpty
                                ? loc.locationLine
                                : 'Detecting location...',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── Green summary card ────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: _SummaryCard(
                    location: loc.locationLine,
                    totalAlerts: ap.totalAlerts,
                    criticalCount: ap.criticalCount,
                  ),
                ),
              ),

              // ── Search bar ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: _SearchBar(
                    controller: _searchCtrl,
                    onChanged: (v) {
                      ap.setSearchQuery(v);
                      setState(() {});
                    },
                    onClear: () {
                      _searchCtrl.clear();
                      ap.setSearchQuery('');
                      setState(() {});
                    },
                  ),
                ),
              ),

              // ── Category filter chips ─────────────────────────────────
              SliverToBoxAdapter(
                child: _CategoryChips(
                  selected: ap.selectedCategory,
                  onTap: ap.setSelectedCategory,
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // ── "Today's Alerts" header ───────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    children: [
                      // Left green bar accent
                      Container(
                        width: 4,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Today's Alerts",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      if (ap.filteredAlerts.isNotEmpty)
                        Text(
                          '${ap.filteredAlerts.length} of ${ap.totalAlerts}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ── Alert list ────────────────────────────────────────────
              if (ap.isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary),
                  ),
                )
              else if (ap.error != null)
                SliverFillRemaining(
                  child: _ErrorState(onRetry: _refresh),
                )
              else if (ap.filteredAlerts.isEmpty)
                const SliverFillRemaining(child: _EmptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                  sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: Colors.transparent,
                        child: AlertCard(alert: ap.filteredAlerts[i]),
                      ),
                    ),
                    childCount: ap.filteredAlerts.length,
                  ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Summary Card ─────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String location;
  final int totalAlerts;
  final int criticalCount;

  const _SummaryCard({
    required this.location,
    required this.totalAlerts,
    required this.criticalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Location row inside card
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.location_on_outlined,
                  size: 13, color: Colors.white70),
              const SizedBox(width: 3),
              Text(
                location,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Big alert count
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$totalAlerts',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
                const TextSpan(
                  text: ' alerts',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Pills row
          Row(
            children: [
              if (criticalCount > 0)
                _CardPill(
                  icon: Icons.warning_amber_rounded,
                  label: '$criticalCount critical',
                  iconColor: AppColors.severityRed,
                  borderColor: AppColors.severityRed,
                  textColor: AppColors.severityRed,
                ),
              if (criticalCount > 0) const SizedBox(width: 10),
              _CardPill(
                icon: Icons.shield_outlined,
                label: 'Approx area',
                iconColor: Colors.white70,
                borderColor: Colors.white54,
                textColor: Colors.white,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Subtitle
          const Text(
            'Stay safe — prioritised by severity for your village.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color borderColor;
  final Color textColor;

  const _CardPill({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 1.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Search Bar ────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search alerts or villages',
        hintStyle: const TextStyle(
            color: AppColors.textHint, fontSize: 14),
        prefixIcon: const Icon(Icons.search,
            color: AppColors.textHint, size: 20),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear,
                    size: 18, color: AppColors.textHint),
                onPressed: onClear,
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide:
              BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide:
              BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

// ── Category Chips ────────────────────────────────────────────────────────

class _CategoryChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onTap;

  const _CategoryChips(
      {required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = <Map<String, String>>[
      {'key': '', 'label': 'All'},
      ...AlertModel.categoryMeta.entries.map((e) => {
            'key': e.key,
            'label': e.value['label'] as String,
          }),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(), 
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final key = items[i]['key']!;
          final label = items[i]['label']!;
          final isSelected = selected == key;

          return GestureDetector(
            onTap: () =>
                onTap(isSelected && key.isNotEmpty ? '' : key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.chipSelected
                    : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected
                      ? AppColors.chipSelected
                      : Colors.grey.shade300,
                  width: 1.2,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Empty / Error states ──────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('✅', style: TextStyle(fontSize: 52)),
          SizedBox(height: 14),
          Text(
            'No alerts for your area',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Pull down to refresh',
            style:
                TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('Could not load alerts',
              style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
