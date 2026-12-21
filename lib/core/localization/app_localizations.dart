import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multicred_agent/core/localization/app_language.dart';

/// AppLocalizations supports English, Malayalam, and Dual (English + Malayalam) translations.
class AppLocalizations {
  AppLocalizations(this.language);

  final AppLanguage language;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(AppLanguage.english);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// Returns a delegate pinned to the given [AppLanguage] so that
  /// [AppLanguage.english], [AppLanguage.malayalam], and [AppLanguage.dual]
  /// all work and trigger instant rebuilds when switched.
  static LocalizationsDelegate<AppLocalizations> delegateFor(
    AppLanguage language,
  ) =>
      _AppLocalizationsDelegate(overrideLanguage: language);

  static const Map<String, String> _en = <String, String>{
    'appTitle': 'Pristine Agro Agent',
    'fieldAgentPortal': 'Field Agent Portal',
    'getStarted': 'Get Started',
    'welcomeMessage':
        'Manage member deposits, field leads, and commissions in one place.',
    'home': 'Home',
    'leads': 'Leads',
    'team': 'Team',
    'commissions': 'Commissions',
    'career': 'Career',
    'support': 'Support',
    'helpSupport': 'Help & Support',
    'pigmi': 'Pigmi',
    'collect': 'Collect',
    'addCustomer': 'Add Customer',
    'history': 'History',
    'language': 'Language',
    'selectLanguage': 'Select Language',
    'chooseLanguageSubtitle': 'Choose preferred display language',
    'english': 'English',
    'malayalam': 'മലയാളം',
    'dualLanguage': 'English + മലയാളം',
    'darkMode': 'Dark mode',
    'lightMode': 'Light mode',
    'signOut': 'Sign out',
    'login': 'Login',
    'agentCode': 'Agent Code',
    'password': 'Password',
    'notifications': 'Notifications',
    'myProfile': 'Profile',
    'myLeads': 'My Leads',
    'myCommissions': 'My Commissions',
    'myTeam': 'My Team',
    'myShares': 'My Shares',
    'totalCollection': 'Total Collection',
    'dashboard': 'Dashboard',
    'loading': 'Loading...',
    'justAMoment': 'Just a moment',
    'cancel': 'Cancel',
    'apply': 'Apply',
    'save': 'Save',
    'edit': 'Edit',
    'search': 'Search',
    'status': 'Status',
    'active': 'Active',
    'pending': 'Pending',
    'completed': 'Completed',
    'retry': 'Retry',
    'noData': 'No data available',
    'changePassword': 'Change Password',
    'promotion': 'Promotion',
    'rank': 'Rank',
    'branch': 'Branch',
    'recentTransactions': 'Recent Transactions',
    'viewAll': 'View All',
    'filter': 'Filter',
    'amount': 'Amount',
    'date': 'Date',
    'receipt': 'Receipt',
    'customer': 'Customer',
    'phone': 'Phone',
    'address': 'Address',
    'shareCertificate': 'Share Certificate',
    'recruitAgent': 'Recruit Agent',
    'depositSchemes': 'Deposit Schemes',
    'commissionPayout': 'Commission Payout',
    'all': 'All',
    'submit': 'Submit',
    'close': 'Close',
    'confirm': 'Confirm',
    'refresh': 'Refresh',
    'today': 'Today',
    'thisMonth': 'This Month',
    'details': 'Details',
    'notes': 'Notes',
    'email': 'Email',
    'mobile': 'Mobile',
    'appearance': 'Appearance',
    'open': 'Open',
    'closed': 'Closed',
    'resolved': 'Resolved',
    'inProgress': 'In Progress',
    'approved': 'Approved',
    'rejected': 'Rejected',
    'paid': 'Paid',
    'payable': 'Payable',
    'converted': 'Converted',
    'newLead': 'New Lead',
    'buyShares': 'Buy Shares',
    'supportTickets': 'Support Tickets',
  };

  static const Map<String, String> _ml = <String, String>{
    'appTitle': 'പ്രിസ്റ്റൈൻ അഗ്രോ ഏജന്റ്',
    'fieldAgentPortal': 'ഫീൽഡ് ഏജന്റ് പോർട്ടൽ',
    'getStarted': 'ആരംഭിക്കുക',
    'welcomeMessage':
        'അംഗങ്ങളുടെ നിക്ഷേപങ്ങൾ, ഫീൽഡ് ലീഡുകൾ, കമ്മീഷനുകൾ എന്നിവ ഒരിടത്ത് കൈകാര്യം ചെയ്യുക.',
    'home': 'ഹോം',
    'leads': 'ലീഡുകൾ',
    'team': 'ടീം',
    'commissions': 'കമ്മീഷനുകൾ',
    'career': 'കരിയർ',
    'support': 'സപ്പോർട്ട്',
    'helpSupport': 'സഹായവും പിന്തുണയും',
    'pigmi': 'പിഗ്മി',
    'collect': 'ശേഖരിക്കുക',
    'addCustomer': 'ഉപഭോക്താവിനെ ചേർക്കുക',
    'history': 'ചരിത്രം',
    'language': 'ഭാഷ',
    'selectLanguage': 'ഭാഷ തിരഞ്ഞെടുക്കുക',
    'chooseLanguageSubtitle': 'ഇഷ്ടപ്പെട്ട ഡിസ്പ്ലേ ഭാഷ തിരഞ്ഞെടുക്കുക',
    'english': 'English',
    'malayalam': 'മലയാളം',
    'dualLanguage': 'English + മലയാളം',
    'darkMode': 'ഡാർക്ക് മോഡ്',
    'lightMode': 'ലൈറ്റ് മോഡ്',
    'signOut': 'സൈൻ ഔട്ട്',
    'login': 'ലോഗിൻ',
    'agentCode': 'ഏജന്റ് കോഡ്',
    'password': 'പാസ്‌വേഡ്',
    'notifications': 'അറിയിപ്പുകൾ',
    'myProfile': 'പ്രൊഫൈൽ',
    'myLeads': 'എന്റെ ലീഡുകൾ',
    'myCommissions': 'എന്റെ കമ്മീഷനുകൾ',
    'myTeam': 'എന്റെ ടീം',
    'myShares': 'എന്റെ ഷെയറുകൾ',
    'totalCollection': 'ആകെ ശേഖരണം',
    'dashboard': 'ഡാഷ്‌ബോർഡ്',
    'loading': 'ലോഡ് ചെയ്യുന്നു...',
    'justAMoment': 'ഒരു നിമിഷം കാത്തിരിക്കുക',
    'cancel': 'റദ്ദാക്കുക',
    'apply': 'അപ്ലൈ ചെയ്യുക',
    'save': 'സേവ് ചെയ്യുക',
    'edit': 'എഡിറ്റ് ചെയ്യുക',
    'search': 'തിരയുക',
    'status': 'സ്റ്റാറ്റസ്',
    'active': 'ആക്ടീവ്',
    'pending': 'പെൻഡിംഗ്',
    'completed': 'പൂർത്തിയായി',
    'retry': 'വീണ്ടും ശ്രമിക്കുക',
    'noData': 'വിവരങ്ങൾ ലഭ്യമല്ല',
    'changePassword': 'പാസ്‌വേഡ് മാറ്റുക',
    'promotion': 'പ്രൊമോഷൻ',
    'rank': 'റാങ്ക്',
    'branch': 'ബ്രാഞ്ച്',
    'recentTransactions': 'സമീപകാല ഇടപാടുകൾ',
    'viewAll': 'എല്ലാം കാണുക',
    'filter': 'ഫിൽട്ടർ',
    'amount': 'തുക',
    'date': 'തീയതി',
    'receipt': 'രസീത്',
    'customer': 'ഉപഭോക്താവ്',
    'phone': 'ഫോൺ',
    'address': 'വിലാസം',
    'shareCertificate': 'ഷെയർ സർട്ടിഫിക്കറ്റ്',
    'recruitAgent': 'ഏജന്റിനെ ചേർക്കുക',
    'depositSchemes': 'നിക്ഷേപ പദ്ധതികൾ',
    'commissionPayout': 'കമ്മീഷൻ പേഔട്ട്',
    'all': 'എല്ലാം',
    'submit': 'സമർപ്പിക്കുക',
    'close': 'അടയ്ക്കുക',
    'confirm': 'സ്ഥിരീകരിക്കുക',
    'refresh': 'പുതുക്കുക',
    'today': 'ഇന്ന്',
    'thisMonth': 'ഈ മാസം',
    'details': 'വിവരങ്ങൾ',
    'notes': 'കുറിപ്പുകൾ',
    'email': 'ഇമെയിൽ',
    'mobile': 'മൊബൈൽ',
    'appearance': 'രൂപം',
    'open': 'തുറന്നത്',
    'closed': 'അടച്ചത്',
    'resolved': 'പരിഹരിച്ചു',
    'inProgress': 'പുരോഗതിയിൽ',
    'approved': 'അംഗീകരിച്ചു',
    'rejected': 'നിരസിച്ചു',
    'paid': 'നൽകി',
    'payable': 'നൽകാനുള്ളത്',
    'converted': 'പരിവർത്തനം ചെയ്തു',
    'newLead': 'പുതിയ ലീഡ്',
    'buyShares': 'ഷെയർ വാങ്ങുക',
    'supportTickets': 'സപ്പോർട്ട് ടിക്കറ്റുകൾ',
  };

  /// Returns translated string based on current [language] setting.
  String translate(String key) {
    final String enVal = _en[key] ?? key;
    final String mlVal = _ml[key] ?? enVal;
    return bi(enVal, mlVal);
  }

  /// Inline bilingual helper for English, Malayalam, and Dual mode.
  String bi(String en, String ml) {
    switch (language) {
      case AppLanguage.english:
        return en;
      case AppLanguage.malayalam:
        return ml;
      case AppLanguage.dual:
        if (en == ml || ml.isEmpty) return en;
        return '$en / $ml';
    }
  }

  /// Automatically translates common status badge labels across all sections.
  String localizeStatus(String rawLabel) {
    final String normalized = rawLabel.trim().toLowerCase();
    return switch (normalized) {
      'active' => bi(rawLabel, 'ആക്ടീവ്'),
      'inactive' => bi(rawLabel, 'നിഷ്ക്രിയം'),
      'pending' => bi(rawLabel, 'പെൻഡിംഗ്'),
      'pending review' => bi(rawLabel, 'അവലോകനത്തിൽ'),
      'under review' => bi(rawLabel, 'പരിശോധനയിൽ'),
      'approved' => bi(rawLabel, 'അംഗീകരിച്ചു'),
      'rejected' => bi(rawLabel, 'നിരസിച്ചു'),
      'payable' => bi(rawLabel, 'നൽകാനുള്ളത്'),
      'paid' => bi(rawLabel, 'നൽകി'),
      'new' => bi(rawLabel, 'പുതിയത്'),
      'contacted' => bi(rawLabel, 'ബന്ധപ്പെട്ടു'),
      'interested' => bi(rawLabel, 'താൽപ്പര്യമുണ്ട്'),
      'converted' => bi(rawLabel, 'പരിവർത്തനം ചെയ്തു'),
      'not interested' => bi(rawLabel, 'താൽപ്പര്യമില്ല'),
      'in progress' => bi(rawLabel, 'പുരോഗതിയിൽ'),
      'eligible for promotion' => bi(rawLabel, 'പ്രൊമോഷന് അർഹതയുണ്ട്'),
      'promoted' => bi(rawLabel, 'പ്രൊമോഷൻ ലഭിച്ചു'),
      'completed' => bi(rawLabel, 'പൂർത്തിയായി'),
      'open' => bi(rawLabel, 'തുറന്നത്'),
      'closed' => bi(rawLabel, 'അടച്ചത്'),
      'resolved' => bi(rawLabel, 'പരിഹരിച്ചു'),
      'verified' => bi(rawLabel, 'പരിശോധിച്ചുറപ്പിച്ചു'),
      'cancelled' || 'canceled' => bi(rawLabel, 'റദ്ദാക്കി'),
      _ => rawLabel,
    };
  }

  /// Whether the active display mode includes Malayalam.
  bool get isMalayalam => language == AppLanguage.malayalam;
  bool get isDual => language == AppLanguage.dual;

  /// Helper getters for typed usage.
  String get appTitle => translate('appTitle');
  String get fieldAgentPortal => translate('fieldAgentPortal');
  String get getStarted => translate('getStarted');
  String get welcomeMessage => translate('welcomeMessage');
  String get home => translate('home');
  String get leads => translate('leads');
  String get team => translate('team');
  String get commissions => translate('commissions');
  String get career => translate('career');
  String get support => translate('support');
  String get helpSupport => translate('helpSupport');
  String get pigmi => translate('pigmi');
  String get collect => translate('collect');
  String get addCustomer => translate('addCustomer');
  String get history => translate('history');
  String get languageTitle => translate('language');
  String get selectLanguage => translate('selectLanguage');
  String get chooseLanguageSubtitle => translate('chooseLanguageSubtitle');
  String get darkMode => translate('darkMode');
  String get lightMode => translate('lightMode');
  String get signOut => translate('signOut');
  String get login => translate('login');
  String get agentCode => translate('agentCode');
  String get password => translate('password');
  String get notifications => translate('notifications');
  String get myProfile => translate('myProfile');
  String get myLeads => translate('myLeads');
  String get myCommissions => translate('myCommissions');
  String get myTeam => translate('myTeam');
  String get myShares => translate('myShares');
  String get totalCollection => translate('totalCollection');
  String get dashboard => translate('dashboard');
  String get loading => translate('loading');
  String get justAMoment => translate('justAMoment');
  String get cancel => translate('cancel');
  String get apply => translate('apply');
  String get save => translate('save');
  String get edit => translate('edit');
  String get search => translate('search');
  String get status => translate('status');
  String get active => translate('active');
  String get pending => translate('pending');
  String get completed => translate('completed');
  String get retry => translate('retry');
  String get noData => translate('noData');
  String get changePassword => translate('changePassword');
  String get promotion => translate('promotion');
  String get rank => translate('rank');
  String get branch => translate('branch');
  String get recentTransactions => translate('recentTransactions');
  String get viewAll => translate('viewAll');
  String get filter => translate('filter');
  String get amount => translate('amount');
  String get date => translate('date');
  String get receipt => translate('receipt');
  String get customer => translate('customer');
  String get phone => translate('phone');
  String get address => translate('address');
  String get shareCertificate => translate('shareCertificate');
  String get recruitAgent => translate('recruitAgent');
  String get depositSchemes => translate('depositSchemes');
  String get commissionPayout => translate('commissionPayout');
  String get supportTickets => translate('supportTickets');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate({this.overrideLanguage});

  final AppLanguage? overrideLanguage;

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ml'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    final AppLanguage lang =
        overrideLanguage ?? AppLanguage.fromCode(locale.languageCode);
    return SynchronousFuture<AppLocalizations>(AppLocalizations(lang));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) =>
      old.overrideLanguage != overrideLanguage;
}

extension AppLocalizationsExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String tr(String key) => AppLocalizations.of(this).translate(key);
  String bi(String en, String ml) => AppLocalizations.of(this).bi(en, ml);
}
