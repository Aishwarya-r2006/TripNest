import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/trip_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/cards/glass_card.dart';
import '../../widgets/buttons/gradient_button.dart';

class MoreFeaturesScreen extends StatelessWidget {
  const MoreFeaturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<TripProvider>(builder: (context, provider, _) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(child: SingleChildScrollView(physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('More Features', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: theme.colorScheme.onSurface, letterSpacing: -0.5)).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 20),

            // Premium Card
            if (!provider.isPremium)
              GlassCard(gradient: AppConstants.purplePinkGradient, padding: const EdgeInsets.all(24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('TripNest Premium PRO', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                      child: const Text('PRO', style: TextStyle(color: AppConstants.primaryPurple, fontWeight: FontWeight.w800, fontSize: 11))),
                  ]),
                  const SizedBox(height: 8),
                  const Text('Unlock unlimited trips, cloud backups, smart receipt scanning, and professional reports.', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
                  const SizedBox(height: 20),
                  GradientButton(label: 'Upgrade Now', icon: Icons.star_rounded, textColor: AppConstants.primaryPurple,
                    gradient: const LinearGradient(colors: [Colors.white, Colors.white]), borderRadius: 12,
                    onPressed: () => _showPricingDialog(context, provider)),
                ])).animate().fadeIn(delay: 100.ms, duration: 500.ms).scale(begin: const Offset(0.95, 0.95))
            else
              GlassCard(gradient: AppConstants.forestGradient, padding: const EdgeInsets.all(24),
                child: Row(children: [
                  const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Premium Active ⭐', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    SizedBox(height: 6),
                    Text('You have access to all premium features!', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ])),
                  Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
                    child: const Center(child: Text('👑', style: TextStyle(fontSize: 24)))),
                ])).animate().fadeIn(delay: 100.ms, duration: 500.ms),

            const SizedBox(height: 24),
            Text('Power Tools', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface)),
            const SizedBox(height: 16),

            // Feature grid
            GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 1.1,
              children: [
                _featureCard(context, 'Export Report', 'View trip summary', Icons.description_rounded, AppConstants.successGreen,
                  () => _showExportReport(context, provider)),
                _featureCard(context, 'Multi-currency', 'Auto-convert currencies', Icons.currency_exchange_rounded, AppConstants.accentOrange,
                  () { _showCurrencySelector(context); }),
                _featureCard(context, 'Undo Delete', 'Restore deleted expenses', Icons.undo_rounded, AppConstants.primaryPurple,
                  () { provider.undoDeleteExpense(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Last deletion undone!'), behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))); }),
                _featureCard(context, 'Reset Data', 'Reset to demo data', Icons.refresh_rounded, AppConstants.infoBlue,
                  () { showDialog(context: context, builder: (c) => AlertDialog(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    title: const Text('Reset Data?'), content: const Text('This will replace all your data with demo data.'),
                    actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                      TextButton(onPressed: () { provider.resetToSeedData(); Navigator.pop(c); }, child: const Text('Reset', style: TextStyle(color: AppConstants.errorRed)))])); }),
              ]),

            const SizedBox(height: 20),
            Text('Settings & System', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface)),
            const SizedBox(height: 12),

            Container(decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(22), boxShadow: isDark ? AppConstants.darkSoftShadow : AppConstants.softShadow),
              child: Column(children: [
                SwitchListTile(value: provider.offlineSync, onChanged: (val) => provider.toggleOfflineSync(val),
                  secondary: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.wifi_off_rounded, color: Colors.blue, size: 18)),
                  title: Text('Offline Sync Mode', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: theme.colorScheme.onSurface)),
                  subtitle: Text('Allows adding bills without network.', style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                  activeThumbColor: AppConstants.primaryPurple),
                const Divider(height: 1, indent: 56),
                SwitchListTile(value: provider.isDarkMode, onChanged: (val) => provider.toggleDarkMode(val),
                  secondary: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.wb_sunny_rounded, color: Colors.amber, size: 18)),
                  title: Text('Dark Theme', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: theme.colorScheme.onSurface)),
                  subtitle: Text('Switch UI to dark mode.', style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                  activeThumbColor: AppConstants.primaryPurple),
              ])).animate().fadeIn(delay: 500.ms, duration: 400.ms),

            const SizedBox(height: 24),

            // Logout button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout_rounded, color: AppConstants.errorRed),
                label: const Text('Sign Out', style: TextStyle(color: AppConstants.errorRed, fontWeight: FontWeight.w600, fontSize: 15)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppConstants.errorRed, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ).animate().fadeIn(delay: 600.ms, duration: 400.ms),

            const SizedBox(height: 40),
          ]))),
      );
    });
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out?', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('You will be signed out of your account. Your local data will be preserved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              context.read<TripAuthProvider>().logout();
            },
            child: const Text('Sign Out', style: TextStyle(color: AppConstants.errorRed, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  /// Shows an instant report summary (no loading spinner)
  void _showExportReport(BuildContext context, TripProvider provider) {
    final theme = Theme.of(context);
    final trips = provider.trips;
    double totalExpenses = 0;
    int totalExpenseCount = 0;
    for (final trip in trips) {
      totalExpenses += trip.totalSpent;
      totalExpenseCount += trip.expenses.where((e) => !e.isDeleted).length;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: AppConstants.borderLight, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Text('📊 Expense Report', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: theme.colorScheme.onSurface)),
                    const Spacer(),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    // Summary stats
                    Row(
                      children: [
                        _reportStatCard(context, 'Total Trips', '${trips.length}', Icons.flight_takeoff_rounded, AppConstants.primaryPurple),
                        const SizedBox(width: 12),
                        _reportStatCard(context, 'Total Expenses', Helpers.formatCurrency(totalExpenses), Icons.account_balance_wallet_rounded, AppConstants.successGreen),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _reportStatCard(context, 'Transactions', '$totalExpenseCount', Icons.receipt_long_rounded, AppConstants.accentOrange),
                        const SizedBox(width: 12),
                        _reportStatCard(context, 'Premium', provider.isPremium ? 'Active' : 'Free', Icons.star_rounded, AppConstants.warningAmber),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Per-trip breakdown
                    Text('Trip Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface)),
                    const SizedBox(height: 12),

                    if (trips.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: Text('No trips yet', style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.5)))),
                      )
                    else
                      ...trips.map((trip) {
                        final expenseCount = trip.expenses.where((e) => !e.isDeleted).length;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: theme.brightness == Brightness.dark ? AppConstants.darkSoftShadow : AppConstants.softShadow,
                          ),
                          child: Row(
                            children: [
                              Text(trip.emoji, style: const TextStyle(fontSize: 28)),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(trip.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: theme.colorScheme.onSurface)),
                                    const SizedBox(height: 2),
                                    Text('$expenseCount expenses  •  ${trip.participants.length} people',
                                        style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                                  ],
                                ),
                              ),
                              Text(Helpers.formatCurrency(trip.totalSpent),
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: theme.colorScheme.onSurface)),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reportStatCard(BuildContext context, String label, String value, IconData icon, Color color) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: theme.colorScheme.onSurface)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
          ],
        ),
      ),
    );
  }

  Widget _featureCard(BuildContext context, String title, String desc, IconData icon, Color color, VoidCallback onTap) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(22), boxShadow: isDark ? AppConstants.darkSoftShadow : AppConstants.softShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 18)),
        const SizedBox(height: 12),
        Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface)),
        const SizedBox(height: 4),
        Text(desc, style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.5), height: 1.3)),
      ])).animate().fadeIn(duration: 400.ms));
  }

  void _showPricingDialog(BuildContext context, TripProvider provider) {
    final theme = Theme.of(context);
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(28),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppConstants.borderLight, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              const Center(child: Text('⭐', style: TextStyle(fontSize: 48))),
              const SizedBox(height: 12),
              Center(child: Text('TripNest Premium PRO', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: theme.colorScheme.onSurface))),
              const SizedBox(height: 20),
              ..._premiumFeatures.map((f) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
                const Icon(Icons.check_circle_rounded, color: AppConstants.successGreen, size: 20), const SizedBox(width: 10),
                Expanded(child: Text(f, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface))),
              ]))),
              const SizedBox(height: 24),
              // Monthly
              Container(margin: const EdgeInsets.only(bottom: 12), width: double.infinity, height: 52,
                decoration: BoxDecoration(gradient: AppConstants.primaryGradient, borderRadius: BorderRadius.circular(16), boxShadow: AppConstants.purpleShadow),
                child: ElevatedButton(onPressed: () => _confirmUpgrade(context, provider, '₹199/month'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: const Text('Continue with Monthly — ₹199/mo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)))),
              // Yearly
              Container(width: double.infinity, height: 52,
                decoration: BoxDecoration(border: Border.all(color: AppConstants.primaryPurple, width: 2), borderRadius: BorderRadius.circular(16)),
                child: ElevatedButton(onPressed: () => _confirmUpgrade(context, provider, '₹999/year'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, foregroundColor: AppConstants.primaryPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: const Text('Continue with Yearly — ₹999/yr (Save 58%)', style: TextStyle(fontWeight: FontWeight.w600)))),
              const SizedBox(height: 12),
              Center(child: TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.5))))),
            ]),
          ),
        ),
      ));
  }

  void _confirmUpgrade(BuildContext context, TripProvider provider, String plan) {
    Navigator.pop(context);
    showDialog(context: context, builder: (c) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('⭐ Confirm Upgrade', style: TextStyle(fontWeight: FontWeight.w700)),
      content: Text('Subscribe to TripNest Premium PRO at $plan?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
        TextButton(onPressed: () {
          provider.upgradeToPremium();
          Navigator.pop(c);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Welcome to Premium PRO! ⭐🎉'),
            behavior: SnackBarBehavior.floating, backgroundColor: AppConstants.successGreen,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
        }, child: const Text('Upgrade!', style: TextStyle(fontWeight: FontWeight.w600))),
      ]));
  }

  void _showCurrencySelector(BuildContext context) {
    final provider = context.read<TripProvider>();
    showModalBottomSheet(context: context, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => Container(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Select Currency', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
        const SizedBox(height: 16),
        ...['🇮🇳 INR — Indian Rupee', '🇺🇸 USD — US Dollar', '🇪🇺 EUR — Euro', '🇬🇧 GBP — British Pound', '🇯🇵 JPY — Japanese Yen'].map((item) {
          final code = item.split(' ')[1];
          final isCurrent = provider.currencyCode == code;
          return ListTile(
            title: Text(item),
            leading: Icon(isCurrent ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                color: isCurrent ? AppConstants.primaryPurple : null),
            onTap: () {
              provider.setCurrency(code);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Currency updated to: $code'),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ));
            },
          );
        }),
      ])));
  }

  static const _premiumFeatures = ['Unlimited trips', 'Cloud backup & sync', 'Smart receipt scanning', 'Export PDF & CSV reports', 'Advanced analytics', 'Custom themes'];
}
