import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final String currency;
  final String language;
  final bool darkMode;
  final bool enableBiometrics;
  final bool showCents;
  final int startDayOfWeek;
  final bool enableNotifications;
  final bool enableBudgetAlerts;

  AppSettings({
    this.currency = 'USD',
    this.language = 'en',
    this.darkMode = false,
    this.enableBiometrics = false,
    this.showCents = true,
    this.startDayOfWeek = 1,
    this.enableNotifications = true,
    this.enableBudgetAlerts = true,
  });

  AppSettings copyWith({
    String? currency,
    String? language,
    bool? darkMode,
    bool? enableBiometrics,
    bool? showCents,
    int? startDayOfWeek,
    bool? enableNotifications,
    bool? enableBudgetAlerts,
  }) {
    return AppSettings(
      currency: currency ?? this.currency,
      language: language ?? this.language,
      darkMode: darkMode ?? this.darkMode,
      enableBiometrics: enableBiometrics ?? this.enableBiometrics,
      showCents: showCents ?? this.showCents,
      startDayOfWeek: startDayOfWeek ?? this.startDayOfWeek,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      enableBudgetAlerts: enableBudgetAlerts ?? this.enableBudgetAlerts,
    );
  }
}

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  static const _currencyKey = 'currency';
  static const _languageKey = 'language';
  static const _darkModeKey = 'dark_mode';
  static const _biometricsKey = 'biometrics';
  static const _showCentsKey = 'show_cents';
  static const _startDayKey = 'start_day';
  static const _notificationsKey = 'notifications';
  static const _budgetAlertsKey = 'budget_alerts';

  @override
  Future<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      currency: prefs.getString(_currencyKey) ?? 'USD',
      language: prefs.getString(_languageKey) ?? 'en',
      darkMode: prefs.getBool(_darkModeKey) ?? false,
      enableBiometrics: prefs.getBool(_biometricsKey) ?? false,
      showCents: prefs.getBool(_showCentsKey) ?? true,
      startDayOfWeek: prefs.getInt(_startDayKey) ?? 1,
      enableNotifications: prefs.getBool(_notificationsKey) ?? true,
      enableBudgetAlerts: prefs.getBool(_budgetAlertsKey) ?? true,
    );
  }

  Future<void> setCurrency(String currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency);
    state = AsyncValue.data(state.value!.copyWith(currency: currency));
  }

  Future<void> setLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
    state = AsyncValue.data(state.value!.copyWith(language: language));
  }

  Future<void> setDarkMode(bool darkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, darkMode);
    state = AsyncValue.data(state.value!.copyWith(darkMode: darkMode));
  }

  Future<void> setEnableBiometrics(bool enable) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricsKey, enable);
    state = AsyncValue.data(state.value!.copyWith(enableBiometrics: enable));
  }

  Future<void> setShowCents(bool show) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showCentsKey, show);
    state = AsyncValue.data(state.value!.copyWith(showCents: show));
  }

  Future<void> setStartDayOfWeek(int day) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_startDayKey, day);
    state = AsyncValue.data(state.value!.copyWith(startDayOfWeek: day));
  }

  Future<void> setEnableNotifications(bool enable) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enable);
    state = AsyncValue.data(state.value!.copyWith(enableNotifications: enable));
  }

  Future<void> setEnableBudgetAlerts(bool enable) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_budgetAlertsKey, enable);
    state = AsyncValue.data(state.value!.copyWith(enableBudgetAlerts: enable));
  }

  Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    state = const AsyncValue.data(AppSettings());
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(() {
  return SettingsNotifier();
});

final currencySymbolProvider = Provider<String>((ref) {
  final settings = ref.watch(settingsProvider).valueOrNull ?? AppSettings();
  return _getCurrencySymbol(settings.currency);
});

String _getCurrencySymbol(String currency) {
  const symbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'JPY': '¥',
    'CNY': '¥',
    'KRW': '₩',
    'INR': '₹',
    'RUB': '₽',
    'BRL': 'R\$',
    'CAD': 'C\$',
    'AUD': 'A\$',
    'CHF': 'CHF',
    'HKD': 'HK\$',
    'SGD': 'S\$',
    'SEK': 'kr',
    'NOK': 'kr',
    'MXN': '\$',
    'ZAR': 'R',
  };
  return symbols[currency] ?? currency;
}

final themeModeProvider = Provider<bool>((ref) {
  final settings = ref.watch(settingsProvider).valueOrNull ?? AppSettings();
  return settings.darkMode;
});

final supportedCurrenciesProvider = Provider<List<Map<String, String>>>((ref) {
  return [
    {'code': 'USD', 'name': 'US Dollar', 'symbol': '\$'},
    {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
    {'code': 'GBP', 'name': 'British Pound', 'symbol': '£'},
    {'code': 'JPY', 'name': 'Japanese Yen', 'symbol': '¥'},
    {'code': 'CNY', 'name': 'Chinese Yuan', 'symbol': '¥'},
    {'code': 'KRW', 'name': 'Korean Won', 'symbol': '₩'},
    {'code': 'INR', 'name': 'Indian Rupee', 'symbol': '₹'},
    {'code': 'RUB', 'name': 'Russian Ruble', 'symbol': '₽'},
    {'code': 'BRL', 'name': 'Brazilian Real', 'symbol': 'R\$'},
    {'code': 'CAD', 'name': 'Canadian Dollar', 'symbol': 'C\$'},
    {'code': 'AUD', 'name': 'Australian Dollar', 'symbol': 'A\$'},
    {'code': 'CHF', 'name': 'Swiss Franc', 'symbol': 'CHF'},
    {'code': 'HKD', 'name': 'Hong Kong Dollar', 'symbol': 'HK\$'},
    {'code': 'SGD', 'name': 'Singapore Dollar', 'symbol': 'S\$'},
    {'code': 'SEK', 'name': 'Swedish Krona', 'symbol': 'kr'},
    {'code': 'NOK', 'name': 'Norwegian Krone', 'symbol': 'kr'},
    {'code': 'MXN', 'name': 'Mexican Peso', 'symbol': '\$'},
    {'code': 'ZAR', 'name': 'South African Rand', 'symbol': 'R'},
    {'code': 'THB', 'name': 'Thai Baht', 'symbol': '฿'},
    {'code': 'TWD', 'name': 'Taiwan Dollar', 'symbol': 'NT\$'},
  ];
});
