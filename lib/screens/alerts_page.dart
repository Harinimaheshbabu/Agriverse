import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import '../theme/theme.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {

  bool alertsEnabled = true; // kept for logic consistency, but no switch

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    String lastUpdated =
        "${l10n.today} • ${DateFormat('hh:mm a').format(DateTime.now())}";

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: false,
        title: Text(
          l10n.alerts,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: IconThemeData(color: colorScheme.primary),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LAST UPDATED
              Text(
                "${l10n.lastUpdated} $lastUpdated",
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 20),

              sectionTitle(context, l10n.todaysAlerts),

              alertItem(context, "🔴", l10n.highTemperature),
              alertItem(context, "🟡", l10n.lowMoistureDetected),
              alertItem(context, "🟢", l10n.irrigationComplete),

              const SizedBox(height: 28),

              sectionTitle(context, l10n.yesterday),

              alertItem(context, "🔴", l10n.pumpTurnedOn),

              const SizedBox(height: 90),
            ],
          ),
        ),
      ),

      // FOOTER
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          color: theme.scaffoldBackgroundColor,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              footerItem(context, Icons.home, l10n.home, () {
                Navigator.pushNamed(context, "/dashboard");
              }),
              footerItem(context, Icons.show_chart, l10n.monitor, () {
                Navigator.pushNamed(context, "/monitoring");
              }),
              footerItem(context, Icons.water_drop, l10n.irrigation, () {
                Navigator.pushNamed(context, "/irrigation");
              }),
            ],
          ),
        ),
      ),
    );
  }

  // SECTION TITLE WITH AGRIVERSE STYLE
  Widget sectionTitle(BuildContext context, String title) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ALERT ITEM — UPDATED TO AGRIVERSE STYLE
  Widget alertItem(BuildContext context, String icon, String text) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          // ICON BOX
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(icon, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FOOTER ITEM
  Widget footerItem(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
