import 'package:flutter/widgets.dart';
import '../services/app_language_service.dart';

/// Centralized bilingual dictionary supporting English and Urdu Nastaliq per SRDS §4.3.2.
class AppStrings {
  static const Map<String, Map<String, String>> _localizedValues = {
    // Top-Level Navigation
    'nav_home': {
      'en': 'Home',
      'ur': 'ہوم',
    },
    'nav_tracking': {
      'en': 'Tracking',
      'ur': 'ٹریکنگ',
    },
    'nav_wellness': {
      'en': 'Wellness',
      'ur': 'صحت',
    },
    'nav_community': {
      'en': 'Village',
      'ur': 'کمیونٹی',
    },
    'nav_chat': {
      'en': 'Chat',
      'ur': 'ساتھی',
    },
    'nav_toolkit': {
      'en': 'Toolkit',
      'ur': 'ٹول کٹ',
    },
    'nav_profile': {
      'en': 'Profile',
      'ur': 'پروفائل',
    },

    // Header & Greetings
    'greeting_subtitle': {
      'en': "you're doing great, mama.",
      'ur': "آپ بہت اچھا کر رہی ہیں، پیاری امی۔",
    },
    'greeting_title': {
      'en': 'How are you today?',
      'ur': 'آج آپ کیسی محسوس کر رہی ہیں؟',
    },
    'sos_button': {
      'en': 'SOS',
      'ur': 'مدد',
    },

    // Dashboard Status & EPDS
    'mood_check_in': {
      'en': 'Daily Mood Check-in',
      'ur': 'روزانہ موڈ چیک ان',
    },
    'tap_to_assess': {
      'en': 'Tap to take your gentle emotional check-in',
      'ur': 'اپنا دوستانہ جذباتی جائزہ لینے کے لیے ٹیپ کریں',
    },
    'latest_check_in': {
      'en': 'Latest Check-in',
      'ur': 'تازہ ترین جائزہ',
    },

    // Routine & Wellness
    'segment_routine': {
      'en': 'Routine',
      'ur': 'معمول',
    },
    'segment_infant': {
      'en': 'Infant',
      'ur': 'شیر خوار',
    },
    'meds_reminder': {
      'en': 'Medicine Reminder',
      'ur': 'دوائی کی یاد دہانی',
    },
    'hydration': {
      'en': 'Hydration',
      'ur': 'پانی پینا',
    },
    'sleep': {
      'en': 'Sleep',
      'ur': 'نیند',
    },
    'glasses_count': {
      'en': 'glasses today',
      'ur': 'گلاس آج',
    },
    'hours_slept': {
      'en': 'hours slept',
      'ur': 'گھنٹے نیند',
    },
    'adherence_title': {
      'en': 'Weekly Adherence',
      'ur': 'ہفتہ وار باقاعدگی',
    },
    'add_medicine': {
      'en': '+ add medicine',
      'ur': '+ دوائی شامل کریں',
    },

    // Infant Growth & Alerts
    'weight_percentile': {
      'en': 'Weight Percentile',
      'ur': 'وزن کا فیصد (Percentile)',
    },
    'length_percentile': {
      'en': 'Length Percentile',
      'ur': 'لمبائی کا فیصد (Percentile)',
    },
    'head_circ_percentile': {
      'en': 'Head Circ. Percentile',
      'ur': 'سر کا گھیراؤ (Percentile)',
    },
    'log_growth': {
      'en': 'Log Growth',
      'ur': 'نشوونما درج کریں',
    },
    'growth_history': {
      'en': 'Growth History',
      'ur': 'نشوونما کی تاریخ',
    },
    'recent_feedings': {
      'en': 'Recent Feedings',
      'ur': 'حالیہ فیڈنگز',
    },
    'log_new_feeding': {
      'en': 'Log New Feeding',
      'ur': 'نئی فیڈنگ درج کریں',
    },
    'clinical_advisory': {
      'en': 'Clinical Advisory: Pediatric assessment advised (< P3 / > P97)',
      'ur': 'طبی مشورہ: ماہر اطفال سے معائنہ تجویز کیا جاتا ہے (< P3 / > P97)',
    },
    'clinical_alert_title': {
      'en': 'Clinical Decision Alert',
      'ur': 'طبی فیصلہ الرٹ',
    },
    'pediatric_advisory_subtitle': {
      'en': 'SRDS §5.6.2 Pediatric Advisory',
      'ur': 'SRDS §5.6.2 ماہر اطفال کی رہنمائی',
    },
    'helpline_1166': {
      'en': 'Helpline (1166)',
      'ur': 'ہیلپ لائن (1166)',
    },
    'acknowledge': {
      'en': 'Acknowledge',
      'ur': 'تسلیم کیا',
    },
    'save_measurement': {
      'en': 'Save Measurement',
      'ur': 'پیمائش محفوظ کریں',
    },
    'save_feeding': {
      'en': 'Save Feeding Session',
      'ur': 'فیڈنگ محفوظ کریں',
    },

    // Emergency SOS
    'emergency_title': {
      'en': 'Emergency Assistance & Hotlines',
      'ur': 'ہنگامی مدد اور ہیلپ لائنز',
    },
    'call_now': {
      'en': 'Call',
      'ur': 'کال کریں',
    },
    'close': {
      'en': 'Close',
      'ur': 'بند کریں',
    },

    // Privacy & Right to Erasure (SRDS §4.2.7)
    'privacy_security': {
      'en': 'Privacy & Security',
      'ur': 'رازداری اور تحفظ',
    },
    'export_clinical_summary': {
      'en': 'Export Clinical Summary',
      'ur': 'طبی خلاصہ برآمد کریں',
    },
    'right_to_erasure': {
      'en': 'Right to Erasure (SRDS §4.2.7)',
      'ur': 'ڈیٹا مٹانے کا حق (SRDS §4.2.7)',
    },
    'delete_all_data': {
      'en': 'Erase All Data',
      'ur': 'تمام ڈیٹا مٹائیں',
    },
    'erase_all_data': {
      'en': 'Erase All Data',
      'ur': 'تمام ڈیٹا مٹائیں',
    },
    'confirm_erasure_title': {
      'en': 'Permanently Erase All Data?',
      'ur': 'کیا آپ واقعی تمام ڈیٹا مٹانا چاہتی ہیں؟',
    },
    'confirm_erasure_desc': {
      'en': 'This will permanently delete all on-device assessments, medication schedules, infant vitals, and logs. This action cannot be undone.',
      'ur': 'یہ تمام مقامی جائزے، ادویات کے معمولات اور بچے کی نشوونما کا ڈیٹا مستقل طور پر مٹا دے گا۔ یہ عمل واپس نہیں ہو سکتا۔',
    },
    'cancel': {
      'en': 'Cancel',
      'ur': 'منسوخ کریں',
    },
    'erased_success': {
      'en': 'All local data has been permanently erased.',
      'ur': 'تمام مقامی ڈیٹا کامیابی سے مٹا دیا گیا ہے۔',
    },
  };

  /// Returns localized string for given key.
  static String get(String key, {bool? isUrdu}) {
    final useUrdu = isUrdu ?? AppLanguageService.instance.isUrdu;
    final langCode = useUrdu ? 'ur' : 'en';

    if (_localizedValues.containsKey(key)) {
      return _localizedValues[key]?[langCode] ?? _localizedValues[key]?['en'] ?? key;
    }
    return key;
  }
}

/// Extension on BuildContext for quick string localization
extension TranslationExtension on BuildContext {
  String tr(String key) => AppStrings.get(key);
}
