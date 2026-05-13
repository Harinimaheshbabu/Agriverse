import 'package:flutter/material.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import '../theme/theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: Text(l10n.settings),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            children: [
              _settingsTile(
                context: context,
                icon: Icons.person,
                label: l10n.profile,
                onTap: () {},
              ),
              const SizedBox(height: 14),

              _settingsTile(
                context: context,
                icon: Icons.notifications,
                label: l10n.notifications,
                onTap: () {},
              ),
              const SizedBox(height: 14),

              _settingsTile(
                context: context,
                icon: Icons.help_outline,
                label: l10n.helpSupport,
                onTap: () {},
              ),
              const SizedBox(height: 14),

              _settingsTile(
                context: context,
                icon: Icons.logout,
                label: l10n.logout,
                onTap: () {},
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),

      // ⭐ FIXED FOOTER (NO MORE OVERLAP)
      bottomNavigationBar: SafeArea(
        bottom: true,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _footerItem(Icons.home, l10n.home, "/dashboard", context, theme),
              _footerItem(Icons.show_chart, l10n.monitoring, "/monitoring", context, theme),
              _footerItem(Icons.water_drop, l10n.irrigation, "/irrigation", context, theme),
            ],
          ),
        ),
      ),
    );
  }


  // SETTINGS TILE WIDGET
  Widget _settingsTile({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: colorScheme.primary, size: 26),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: colorScheme.primary.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

  // FOOTER NAVIGATION ITEM
  Widget _footerItem(
      IconData icon, String label, String route, BuildContext context, ThemeData theme) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: theme.colorScheme.primary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
