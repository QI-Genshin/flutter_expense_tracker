import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../utils/constants/app_constants.dart';
import '../../data/services/data_import_export_service.dart';
import '../providers/providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        data: (settings) => ListView(
          children: [
            _buildSection(
              title: 'General',
              children: [
                _buildThemeTile(context, ref, themeMode),
                _buildCurrencyTile(context, ref, settings.currency),
                _buildLanguageTile(context, ref, settings.language),
              ],
            ),
            _buildSection(
              title: 'Display',
              children: [
                _buildSwitchTile(
                  icon: Icons.attach_money,
                  title: 'Show Cents',
                  subtitle: 'Display decimal places in amounts',
                  value: settings.showCents,
                  onChanged: (value) => ref.read(settingsProvider.notifier).setShowCents(value),
                ),
                _buildSwitchTile(
                  icon: Icons.calendar_today,
                  title: 'Week Starts on Monday',
                  subtitle: 'Change first day of week',
                  value: settings.startDayOfWeek == 1,
                  onChanged: (value) => ref.read(settingsProvider.notifier).setStartDayOfWeek(value ? 1 : 0),
                ),
              ],
            ),
            _buildSection(
              title: 'Notifications',
              children: [
                _buildSwitchTile(
                  icon: Icons.notifications,
                  title: 'Enable Notifications',
                  subtitle: 'Receive reminders and alerts',
                  value: settings.enableNotifications,
                  onChanged: (value) => ref.read(settingsProvider.notifier).setEnableNotifications(value),
                ),
                _buildSwitchTile(
                  icon: Icons.warning,
                  title: 'Budget Alerts',
                  subtitle: 'Get notified when approaching budget limits',
                  value: settings.enableBudgetAlerts,
                  onChanged: (value) => ref.read(settingsProvider.notifier).setEnableBudgetAlerts(value),
                ),
              ],
            ),
            _buildSection(
              title: 'Security',
              children: [
                _buildSwitchTile(
                  icon: Icons.fingerprint,
                  title: 'Biometric Authentication',
                  subtitle: 'Use fingerprint or face ID',
                  value: settings.enableBiometrics,
                  onChanged: (value) => ref.read(settingsProvider.notifier).setEnableBiometrics(value),
                ),
              ],
            ),
            _buildSection(
              title: 'Data Management',
              children: [
                _buildActionTile(
                  icon: Icons.upload,
                  title: 'Export Data',
                  subtitle: 'Export all data as JSON or CSV',
                  onTap: () => _showExportDialog(context, ref),
                ),
                _buildActionTile(
                  icon: Icons.download,
                  title: 'Import Data',
                  subtitle: 'Import data from JSON or CSV file',
                  onTap: () => _showImportDialog(context, ref),
                ),
              ],
            ),
            _buildSection(
              title: 'About',
              children: [
                _buildActionTile(
                  icon: Icons.info,
                  title: 'About',
                  subtitle: 'Version 1.0.0',
                  onTap: () => _showAboutDialog(context),
                ),
                _buildActionTile(
                  icon: Icons.privacy_tip,
                  title: 'Privacy Policy',
                  subtitle: 'Read our privacy policy',
                  onTap: () {},
                ),
                _buildActionTile(
                  icon: Icons.description,
                  title: 'Terms of Service',
                  subtitle: 'Read our terms of service',
                  onTap: () {},
                ),
              ],
            ),
            _buildSection(
              title: 'Danger Zone',
              children: [
                _buildActionTile(
                  icon: Icons.delete_forever,
                  title: 'Delete All Data',
                  subtitle: 'Permanently delete all your data',
                  titleColor: AppColors.expense,
                  onTap: () => _showDeleteAllConfirmation(context, ref),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingXL),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppDimensions.paddingM, AppDimensions.paddingL, AppDimensions.paddingM, AppDimensions.paddingS),
          child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildThemeTile(BuildContext context, WidgetRef ref, bool isDarkMode) {
    return ListTile(
      leading: const Icon(Icons.dark_mode, color: AppColors.primary),
      title: const Text('Dark Mode'),
      subtitle: const Text('Switch between light and dark theme'),
      trailing: DropdownButton<String>(
        value: isDarkMode ? 'dark' : 'light',
        underline: const SizedBox(),
        items: const [
          DropdownMenuItem(value: 'light', child: Text('Light')),
          DropdownMenuItem(value: 'dark', child: Text('Dark')),
          DropdownMenuItem(value: 'system', child: Text('System')),
        ],
        onChanged: (value) {
          ref.read(settingsProvider.notifier).setDarkMode(value == 'dark');
        },
      ),
    );
  }

  Widget _buildCurrencyTile(BuildContext context, WidgetRef ref, String currentCurrency) {
    final currencies = ref.read(supportedCurrenciesProvider);
    final current = currencies.firstWhere((c) => c['code'] == currentCurrency, orElse: () => currencies.first);

    return ListTile(
      leading: const Icon(Icons.attach_money, color: AppColors.primary),
      title: const Text('Currency'),
      subtitle: Text('${current['symbol']} - ${current['name']}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        showModalBottomSheet(
          context: context,
          builder: (context) => SizedBox(
            height: 400,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(AppDimensions.paddingM),
                  child: Text('Select Currency', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: currencies.length,
                    itemBuilder: (context, index) {
                      final currency = currencies[index];
                      final isSelected = currency['code'] == currentCurrency;
                      return ListTile(
                        leading: Text(currency['symbol']!, style: const TextStyle(fontSize: 20)),
                        title: Text(currency['name']!),
                        subtitle: Text(currency['code']!),
                        trailing: isSelected ? const Icon(Icons.check, color: AppColors.primary) : null,
                        selected: isSelected,
                        onTap: () {
                          ref.read(settingsProvider.notifier).setCurrency(currency['code']!);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageTile(BuildContext context, WidgetRef ref, String currentLanguage) {
    final languages = [
      {'code': 'en', 'name': 'English'},
      {'code': 'zh', 'name': '中文'},
      {'code': 'ja', 'name': '日本語'},
      {'code': 'es', 'name': 'Español'},
    ];
    final current = languages.firstWhere((l) => l['code'] == currentLanguage, orElse: () => languages.first);

    return ListTile(
      leading: const Icon(Icons.language, color: AppColors.primary),
      title: const Text('Language'),
      subtitle: Text(current['name']!),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        showModalBottomSheet(
          context: context,
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(AppDimensions.paddingM),
                child: Text('Select Language', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ),
              ...languages.map((lang) => ListTile(
                title: Text(lang['name']!),
                trailing: lang['code'] == currentLanguage ? const Icon(Icons.check, color: AppColors.primary) : null,
                selected: lang['code'] == currentLanguage,
                onTap: () {
                  ref.read(settingsProvider.notifier).setLanguage(lang['code']!);
                  Navigator.pop(context);
                },
              )),
              const SizedBox(height: AppDimensions.paddingL),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 12)) : null,
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: titleColor ?? AppColors.primary),
      title: Text(title, style: TextStyle(color: titleColor)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 12)) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _showExportDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose export format:'),
            const SizedBox(height: AppDimensions.paddingM),
            ListTile(
              leading: const Icon(Icons.code, color: AppColors.primary),
              title: const Text('JSON'),
              subtitle: const Text('Full data backup'),
              onTap: () async {
                Navigator.pop(context);
                await _exportJson(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_chart, color: AppColors.primary),
              title: const Text('CSV'),
              subtitle: const Text('Transactions only'),
              onTap: () async {
                Navigator.pop(context);
                await _exportCsv(context, ref);
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ],
      ),
    );
  }

  Future<void> _exportJson(BuildContext context, WidgetRef ref) async {
    try {
      final service = DataImportExportService();
      final json = await service.exportToJson();
      await service.shareExport(json, 'expense_tracker_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Export completed')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e'), backgroundColor: AppColors.expense));
      }
    }
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    try {
      final service = DataImportExportService();
      final csv = await service.exportTransactionsToCsv();
      await service.shareExport(csv, 'expense_tracker_transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Export completed')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e'), backgroundColor: AppColors.expense));
      }
    }
  }

  void _showImportDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Data'),
        content: const Text('Select a JSON backup file to import. Existing data will be preserved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _importJson(context, ref);
            },
            child: const Text('Select File'),
          ),
        ],
      ),
    );
  }

  Future<void> _importJson(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      if (file.path == null) return;

      final service = DataImportExportService();
      final content = await service.readImportFile(file.path!);
      if (content != null) {
        await service.importFromJson(content);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Import completed')));
          ref.invalidate(booksProvider);
          ref.invalidate(transactionsProvider(ref.watch(currentMonthParamsProvider)));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Import failed: $e'), backgroundColor: AppColors.expense));
      }
    }
  }

  void _showDeleteAllConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Data'),
        content: const Text('This will permanently delete all your books, transactions, categories, and budgets. This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(booksProvider.notifier).initializeDefaultBook();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All data deleted')));
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: const Text('Delete Everything'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Expense Tracker',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 32),
      ),
      children: const [
        Text('A simple, offline-first personal expense tracking app that works across all platforms.'),
      ],
    );
  }
}
