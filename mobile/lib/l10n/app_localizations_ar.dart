// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'جهات الاتصال';

  @override
  String get search => 'ابحث عن جهة اتصال';

  @override
  String get addContact => 'إضافة جهة اتصال';

  @override
  String get firstName => 'الاسم';

  @override
  String get lastName => 'اللقب';

  @override
  String get phone => 'الهاتف';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get empty => 'لا توجد جهات اتصال. أضف جهة اتصال أولى.';

  @override
  String get noResults => 'لا توجد نتائج.';

  @override
  String get invalidPhone => 'رقم غير صالح';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get confirmDelete => 'هل تريد حذف جهة الاتصال؟';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get close => 'إغلاق';

  @override
  String get language => 'Français';

  @override
  String get duplicatePhone => 'هذا الرقم موجود بالفعل.';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get detail => 'التفاصيل';

  @override
  String get editContact => 'تعديل جهة الاتصال';

  @override
  String get serverUnreachable => 'تعذّر الوصول إلى الخادم. تحقق من اتصالك.';

  @override
  String get requestTimeout => 'انتهت مهلة الطلب. أعد المحاولة.';

  @override
  String get sessionExpired => 'انتهت الجلسة. سجّل الدخول من جديد.';

  @override
  String get unknownError => 'حدث خطأ ما.';

  @override
  String get contactNotFound => 'جهة الاتصال هذه لم تعد موجودة.';

  @override
  String get invalidInput => 'يرجى التحقق من المعلومات المدخلة.';

  @override
  String get configurationError =>
      'إعداد API غير صالح. استخدم HTTPS. يسمح بـ HTTP للتطوير المحلي فقط عند تفعيله صراحة.';

  @override
  String get rateLimitReached => 'تم تجاوز الحد. حاول مرة أخرى لاحقاً.';

  @override
  String get contactQuotaReached => 'تم الوصول إلى الحد الأقصى لجهات الاتصال.';

  @override
  String get requestTooLarge => 'حجم الطلب أكبر من المسموح.';

  @override
  String get nameTooLong => 'يجب ألا يتجاوز الاسم 80 حرفًا.';

  @override
  String get invalidResponse => 'استجابة الخادم غير صالحة. حاول مرة أخرى.';

  @override
  String get invalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get emailAlreadyUsed => 'عنوان البريد الإلكتروني مستخدم بالفعل.';

  @override
  String get welcome => 'مرحبًا';

  @override
  String get getStarted => 'لنبدأ';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get noAccount => 'ليس لديك حساب؟ أنشئ حسابًا';

  @override
  String get haveAccount => 'لديك حساب؟ سجّل الدخول';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get signUpFailed => 'تعذّر إنشاء الحساب';

  @override
  String get fillBothFields => 'يرجى ملء الحقلين.';

  @override
  String get fillAllFields => 'يرجى ملء جميع الحقول.';

  @override
  String get invalidEmail => 'عنوان بريد إلكتروني غير صالح.';

  @override
  String get passwordTooShort =>
      'يجب أن تحتوي كلمة المرور على 8 أحرف على الأقل.';

  @override
  String get passwordTooLong =>
      'يجب ألا يتجاوز طول كلمة المرور 128 نقطة ترميز Unicode.';

  @override
  String get passwordInvalidUnicode =>
      'كلمة المرور تحتوي على تسلسل Unicode غير صالح.';

  @override
  String get passwordsMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get ok => 'حسنًا';

  @override
  String contactCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جهات اتصال',
      two: 'جهتا اتصال',
      one: 'جهة اتصال واحدة',
      zero: 'لا توجد جهات اتصال',
    );
    return '$_temp0';
  }

  @override
  String get logoutServerNotConfirmed =>
      'تم تسجيل الخروج من هذا الجهاز، لكن الخادم لم يؤكد إلغاء الجلسة.';
}
