/// Centralized Modern Standard Arabic copy for the Aid Connect auth flow.
abstract final class AppStrings {
  static const String appName = 'Aid Connect';
  static const String appTagline = 'منصة التضامن والمساعدة الإنسانية';

  // Role selection
  static const String welcomeTitle = 'مرحباً بك في Aid Connect';
  static const String welcomeQuestion = 'كيف يمكننا مساعدتك؟';
  static const String welcomeDescription =
      'اختر الدور المناسب لك لنوجّهك إلى الخطوة التالية بكل سهولة.';

  static const String roleHelpSeekerTitle = 'أحتاج إلى مساعدة';
  static const String roleHelpSeekerDescription =
      'اطلب الدعم الإنساني بسرعة أو أنشئ حساباً لمتابعة طلباتك.';

  static const String roleVolunteerTitle = 'أريد التطوع';
  static const String roleVolunteerDescription =
      'ساهم بوقتك ومهاراتك لمساندة المحتاجين ضمن شبكة موثوقة.';

  static const String roleAssociationTitle = 'أمثل جمعية';
  static const String roleAssociationDescription =
      'سجّل جمعيتك لتنظيم الموارد وتنسيق الاستجابة للحالات الإنسانية.';

  static const String privacyFooter =
      'معلوماتك محفوظة بسرية تامة وتُستخدم فقط لتقديم المساعدة وتنسيقها.';

  // Common auth labels
  static const String login = 'تسجيل الدخول';
  static const String register = 'إنشاء حساب';
  static const String createAccount = 'إنشاء الحساب';
  static const String continueAction = 'متابعة';
  static const String optionalTag = '(اختياري)';
  static const String firstName = 'الاسم الأول';
  static const String lastName = 'اللقب / اسم العائلة';
  static const String phoneNumber = 'رقم الهاتف';
  static const String email = 'البريد الإلكتروني';
  static const String phoneOrEmail = 'رقم الهاتف أو البريد الإلكتروني';
  static const String password = 'كلمة المرور';
  static const String confirmPassword = 'تأكيد كلمة المرور';
  static const String associationName = 'اسم الجمعية';
  static const String contactPersonSection = 'بيانات الشخص المسؤول عن التواصل';
  static const String contactFirstName = 'الاسم الأول للمسؤول';
  static const String contactLastName = 'لقب المسؤول';

  static const String firstNameHint = 'أدخل اسمك الأول';
  static const String lastNameHint = 'أدخل اللقب أو اسم العائلة';
  static const String phoneHint = '0550 12 34 56';
  static const String emailHint = 'example@domain.dz';
  static const String phoneOrEmailHint = '0550 12 34 56 أو example@domain.dz';
  static const String passwordHint = 'أدخل كلمة مرور من 8 أحرف على الأقل';
  static const String loginPasswordHint = 'أدخل كلمة المرور';
  static const String confirmPasswordHint = 'أعد إدخال كلمة المرور';
  static const String associationNameHint = 'مثال: جمعية الإحسان الخيرية';

  static const String haveAccountPrefix = 'لديك حساب بالفعل؟';
  static const String noAccountPrefix = 'ليس لديك حساب؟';
  static const String showPasswordTooltip = 'إظهار كلمة المرور';
  static const String hidePasswordTooltip = 'إخفاء كلمة المرور';
  static const String backTooltip = 'رجوع';
  static const String changeRole = 'تغيير الدور';

  // Help seeker phone verification (Step 1)
  static const String helpSeekerPhoneTitle = 'التحقق من رقم الهاتف';
  static const String helpSeekerPhoneHeading = 'أدخل رقم هاتفك للمتابعة';
  static const String helpSeekerPhoneSubtitle =
      'سنرسل لك رمز تحقق عبر رسالة نصية قصيرة (SMS) للتأكد من صحة رقمك قبل المتابعة.';
  static const String sendVerificationCode = 'إرسال رمز التحقق';
  static const String alreadyHaveAccountLogin = 'لدي حساب بالفعل؟ تسجيل الدخول';
  static const String phoneFormatHint =
      'يُقبل الرقم الجزائري بصيغة 05 أو 06 أو 07 (مثال: 0550 12 34 56).';

  // Help seeker SMS OTP verification (Step 2)
  static const String otpScreenTitle = 'تأكيد رقم الهاتف';
  static const String otpHeading = 'أدخل رمز التحقق';
  static const String otpSubtitlePrefix =
      'أدخل الرمز المكون من 4 أرقام الذي أُرسل إلى الرقم:';
  static const String verifyCodeAction = 'تأكيد الرمز';
  static const String resendCode = 'إعادة إرسال الرمز';
  static const String resendCodeCountdownPrefix = 'يمكنك إعادة الإرسال بعد';
  static const String secondsUnit = 'ثانية';
  static const String changePhoneNumber = 'تغيير رقم الهاتف';
  static const String otpHintNote =
      'تحقق من الرسائل النصية على هاتفك. إذا لم يصلك الرمز، يمكنك طلب إعادة إرساله.';

  // Help seeker post-verification choice (Step 3)
  static const String helpSeekerChoiceTitle = 'اختيار الخطوة التالية';
  static const String phoneVerifiedBadge = 'تم التحقق';
  static const String phoneVerifiedMessage =
      'تم التحقق من رقم هاتفك بنجاح.';
  static const String helpSeekerChoiceHeading = 'ماذا تريد أن تفعل الآن؟';
  static const String helpSeekerChoiceSubtitle =
      'يمكنك إرسال طلب مساعدة مباشرة الآن، أو إكمال تسجيل حسابك لاستخدام التطبيق لاحقاً.';
  static const String sendHelpRequestNow = 'إرسال طلب مساعدة الآن';
  static const String sendHelpRequestNowDescription =
      'الانتقال مباشرة إلى صفحة إرسال طلب المساعدة.';
  static const String notNow = 'ليس الآن';
  static const String notNowDescription =
      'إكمال تسجيل حسابك بشكل عادي للاستفادة من جميع المزايا لاحقاً.';

  // Help seeker launch placeholder (Step 4A)
  static const String launchScreenTitle = 'إرسال طلب مساعدة';
  static const String launchPlaceholderHeading = 'صفحة إرسال طلب المساعدة';
  static const String launchPlaceholderMessage =
      'ستُضاف تفاصيل وتدفق إرسال طلب المساعدة في الخطوة القادمة.';

  // Help seeker auth (Login / Complete registration - Step 4B)
  static const String helpSeekerAuthTitle = 'حساب طالب المساعدة';
  static const String helpSeekerCompleteRegistrationTitle = 'إكمال التسجيل';
  static const String helpSeekerLoginSubtitle =
      'سجّل دخولك لمتابعة طلباتك والوصول إلى حسابك.';
  static const String helpSeekerRegisterSubtitle =
      'أكمل بياناتك الأساسية لإنشاء حسابك ومتابعة طلبات المساعدة بسهولة.';

  // Volunteer auth
  static const String volunteerAuthTitle = 'حساب المتطوع';
  static const String volunteerLoginSubtitle =
      'سجّل دخولك للمساهمة في دعم المبادرات والطلبات الإنسانية.';
  static const String volunteerRegisterSubtitle =
      'أنشئ حساب متطوع للانضمام إلى فريق Aid Connect.';
  static const String volunteerRequirementNote =
      'يتطلب الدخول كمتطوع إتمام تسجيل الدخول أو إنشاء حساب موثّق حفاظاً على سلامة المستفيدين.';

  // Association auth
  static const String associationAuthTitle = 'حساب الجمعية';
  static const String associationLoginSubtitle =
      'سجّل دخولك لإدارة أنشطة جمعيتك وتنسيق المساعدات.';
  static const String associationRegisterSubtitle =
      'أدخل البيانات الأساسية للجمعية والشخص المسؤول عن التواصل.';
  static const String associationRequirementNote =
      'يجب إتمام تسجيل الدخول أو التسجيل قبل الوصول إلى لوحة تحكم الجمعية.';

  // Backend integration status message (honest, no fake success)
  static const String backendNotReadyTitle = 'الخدمة قيد الربط بالخادم';
  static const String backendNotReadyMessage =
      'تم التحقق من صحة البيانات بنجاح. لم يُرسل أي طلب بعد لأن ربط التطبيق بواجهة FastAPI غير مفعّل في هذه المرحلة.';

  // Shared post-auth home shell
  static const String roleBadgeHelpSeeker = 'طالب المساعدة';
  static const String roleBadgeVolunteer = 'متطوع';
  static const String roleBadgeAssociation = 'جمعية';
  static const String tabPlaceholderNotice = 'سيتم إضافة محتوى هذا القسم قريباً';

  // Help seeker bottom navigation tabs
  static const String hsTabHome = 'الرئيسية';
  static const String hsTabHomeDescription =
      'ملخص سريع لحالتك مع اختصار مباشر لإرسال طلب مساعدة عند الحاجة.';
  static const String hsTabRequests = 'طلباتي';
  static const String hsTabRequestsDescription =
      'عرض طلبات المساعدة المُرسلة ومتابعة حالتها والتحديثات الخاصة بها.';
  static const String hsTabNotifications = 'الإشعارات';
  static const String hsTabNotificationsDescription =
      'التنبيهات الفورية وتحديثات الجمعيات المتكفلة بطلباتك.';
  static const String hsTabProfile = 'حسابي';
  static const String hsTabProfileDescription =
      'بياناتك الشخصية، رقم الهاتف، جهة الاتصال في الطوارئ والإعدادات.';

  // Volunteer bottom navigation tabs
  static const String volTabHome = 'الرئيسية';
  static const String volTabHomeDescription =
      'إدارة حالة توفرك للتطوع واستعراض ملخص نشاطك الإنساني.';
  static const String volTabOpportunities = 'فرص التطوع';
  static const String volTabOpportunitiesDescription =
      'تصفح نداءات الدعم والمساعدة المفتوحة من الجمعيات القريبة.';
  static const String volTabParticipations = 'مشاركاتي';
  static const String volTabParticipationsDescription =
      'متابعة المهام التي قبلتها والجمعيات التي تتعاون معها.';
  static const String volTabProfile = 'حسابي';
  static const String volTabProfileDescription =
      'إدارة معلوماتك الشخصية ومهاراتك التطوعية وإعدادات الحساب.';

  // Association bottom navigation tabs
  static const String assocTabRequests = 'الطلبات';
  static const String assocTabRequestsDescription =
      'استقبال ومراجعة طلبات المساعدة المسندة إلى الجمعية ومتابعة تنفيذها.';
  static const String assocTabResources = 'الموارد';
  static const String assocTabResourcesDescription =
      'إدارة المخزون المتاح والمحجوز والطاقة الاستيعابية للموارد.';
  static const String assocTabVolunteers = 'المتطوعون';
  static const String assocTabVolunteersDescription =
      'تنظيم نداءات الدعم وتنسيق المتطوعين المشاركين في المهام.';
  static const String assocTabProfile = 'الجمعية';
  static const String assocTabProfileDescription =
      'ملف الجمعية، مناطق التغطية، وسائل التواصل وإدارة الأعضاء.';
}
