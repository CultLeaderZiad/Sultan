// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'سلطان';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navEntries => 'المعاملات';

  @override
  String get navPlan => 'الخطة';

  @override
  String get navZakat => 'الزكاة';

  @override
  String get navMore => 'المزيد';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get undo => 'تراجع';

  @override
  String get edit => 'تعديل';

  @override
  String get amount => 'المبلغ';

  @override
  String get invalidAmount => 'اكتب مبلغ أكبر من صفر';

  @override
  String get invalidNumber => 'اكتب رقم صحيح';

  @override
  String get nameField => 'الاسم';

  @override
  String get nameRequired => 'اكتب الاسم';

  @override
  String get loadFailed => 'تعذّر فتح بياناتك. أغلق التطبيق وافتحه من جديد.';

  @override
  String hello(String name) {
    return 'أهلاً $name';
  }

  @override
  String get safeToday => 'تقدر تصرف النهارده';

  @override
  String get overToday => 'عدّيت حد النهارده بـ';

  @override
  String get monthShort => 'الشهر ده ناقص';

  @override
  String get noIncomeYet => 'سجّل دخل الشهر ده عشان تعرف تقدر تصرف كام كل يوم.';

  @override
  String get addIncome => 'سجّل دخل';

  @override
  String daysLeftInMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count يوم في الشهر',
      few: 'باقي $count أيام في الشهر',
      two: 'باقي يومين في الشهر',
      one: 'آخر يوم في الشهر',
    );
    return '$_temp0';
  }

  @override
  String spentTodayLine(String amount) {
    return 'صرفت النهارده $amount';
  }

  @override
  String get friezeWithin => 'في الحدود';

  @override
  String get friezeOver => 'فوق الحد';

  @override
  String get friezeAhead => 'لسه جاي';

  @override
  String friezeDay(String amount, int day) {
    return 'يوم $day: $amount';
  }

  @override
  String get income => 'دخل';

  @override
  String get expense => 'مصروف';

  @override
  String get spending => 'المصاريف';

  @override
  String get setAside => 'ادخار';

  @override
  String get comingUp => 'محتاج انتباهك';

  @override
  String get recentEntries => 'آخر المعاملات';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get noEntries => 'لسه مفيش معاملات';

  @override
  String get noEntriesHint => 'سجّل أول مصروف أو دخل، مش هياخد ثواني.';

  @override
  String get noMatches => 'مفيش معاملات مطابقة للبحث';

  @override
  String get addEntry => 'معاملة جديدة';

  @override
  String get editEntry => 'تعديل المعاملة';

  @override
  String get entrySaved => 'اتحفظت المعاملة';

  @override
  String get entryDeleted => 'اتحذفت المعاملة';

  @override
  String get note => 'ملاحظة (اختياري)';

  @override
  String get date => 'التاريخ';

  @override
  String get category => 'التصنيف';

  @override
  String get doubtfulIncome => 'من مصدر فيه شبهة';

  @override
  String get doubtfulHint => 'زي الفوايد. سلطان هيفكرك بيه لحد ما تخرجه.';

  @override
  String get search => 'ابحث في الملاحظات والتصنيفات';

  @override
  String get filterAll => 'الكل';

  @override
  String get today => 'النهارده';

  @override
  String get yesterday => 'امبارح';

  @override
  String budgetOver(String amount, String category) {
    return '$category عدّى الميزانية بـ $amount';
  }

  @override
  String budgetNear(String amount, String category) {
    return '$category: باقي $amount من الميزانية';
  }

  @override
  String gamiyaDue(String amount, String name) {
    return '$name: ادفع $amount';
  }

  @override
  String gamiyaCollect(String amount, String name) {
    return '$name: اقبض $amount';
  }

  @override
  String purifyTitle(String amount) {
    return 'أخرِج $amount من دخل فيه شبهة';
  }

  @override
  String purifyBody(String amount) {
    return 'هنسجّل إن الدخل اتطهّر، ونضيف $amount تحت الصدقات.';
  }

  @override
  String get purifyAction => 'أخرجته';

  @override
  String get purifyNote => 'تطهير دخل فيه شبهة';

  @override
  String get purifyDone => 'اتسجّل إنك أخرجته';

  @override
  String zakatSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الزكاة مستحقة بعد $count يوم',
      few: 'الزكاة مستحقة بعد $count أيام',
      two: 'الزكاة مستحقة بعد يومين',
      one: 'الزكاة مستحقة بكرة',
      zero: 'الزكاة مستحقة النهارده',
    );
    return '$_temp0';
  }

  @override
  String get budgets => 'الميزانية';

  @override
  String get goals => 'الأهداف';

  @override
  String get gamiyat => 'الجمعيات';

  @override
  String get budgetsHint => 'اضغط على تصنيف وحدد له حد شهري.';

  @override
  String get noLimit => 'من غير حد';

  @override
  String budgetFor(String category) {
    return 'الحد الشهري لـ $category';
  }

  @override
  String get budgetZeroHint => 'اكتب 0 لإلغاء الحد';

  @override
  String ofAmount(String part, String whole) {
    return '$part من $whole';
  }

  @override
  String leftAmount(String amount) {
    return 'باقي $amount';
  }

  @override
  String overAmount(String amount) {
    return 'زيادة $amount';
  }

  @override
  String get newGoal => 'هدف جديد';

  @override
  String get noGoals => 'بتحوّش لإيه؟';

  @override
  String get noGoalsHint =>
      'جواز، عربية، عمرة. حدد المبلغ وسلطان يحسب لك تحوّش كام في الشهر.';

  @override
  String get goalTarget => 'المبلغ المطلوب';

  @override
  String get goalDeadline => 'تاريخ الهدف (اختياري)';

  @override
  String goalPerMonth(String amount) {
    return '$amount في الشهر وتوصل في ميعادك';
  }

  @override
  String get goalReached => 'وصلت لهدفك';

  @override
  String get deposit => 'إضافة';

  @override
  String get withdraw => 'سحب';

  @override
  String withdrawTooMuch(String amount) {
    return 'الهدف فيه $amount بس';
  }

  @override
  String get deleteGoalBody => 'هنحذف كل إيداعاته كمان، والفلوس هترجع متاحة.';

  @override
  String get deleteGamiyaBody => 'هنحذف كل الدفعات المسجلة فيها كمان.';

  @override
  String get newGamiya => 'جمعية جديدة';

  @override
  String get noGamiyat => 'تابع جمعيتك';

  @override
  String get noGamiyatHint =>
      'سجّل القسط وعدد المشتركين ودورك، وسلطان يقول لك تدفع امتى وتقبض امتى.';

  @override
  String get share => 'القسط الشهري';

  @override
  String get members => 'عدد المشتركين';

  @override
  String get myTurn => 'دوري';

  @override
  String get startDate => 'أول قسط';

  @override
  String get turnRange => 'من 1 لحد عدد المشتركين';

  @override
  String get membersRange => 'من 2 لحد 60';

  @override
  String get pot => 'هتقبض';

  @override
  String potOn(String amount, String date) {
    return '$amount يوم $date';
  }

  @override
  String paidRounds(int paid, int total) {
    return 'دفعت $paid من $total';
  }

  @override
  String nextPayment(String date) {
    return 'القسط الجاي $date';
  }

  @override
  String overduePayment(String date) {
    return 'القسط كان يوم $date';
  }

  @override
  String get payShare => 'سجّل القسط';

  @override
  String get collectPot => 'سجّل القبض';

  @override
  String get collected => 'قبضتها';

  @override
  String get finished => 'خلصت';

  @override
  String savedToGoal(String name) {
    return 'اتضافت لـ $name';
  }

  @override
  String get zakatDue => 'الزكاة المستحقة';

  @override
  String zakatDueOn(String date) {
    return 'مستحقة يوم $date';
  }

  @override
  String get belowNisab => 'أقل من النصاب، مفيش زكاة عليك';

  @override
  String belowNisabBy(String amount) {
    return 'ناقص $amount عن النصاب';
  }

  @override
  String get zakatableWealth => 'المال اللي عليه زكاة';

  @override
  String get nisab => 'النصاب';

  @override
  String get nisabGold => '85 جم ذهب';

  @override
  String get nisabSilver => '595 جم فضة';

  @override
  String get nisabBasis => 'النصاب محسوب على';

  @override
  String get hawl => 'الحول';

  @override
  String get hawlStart => 'مالك وصل النصاب امتى؟';

  @override
  String get hawlPick => 'اختار التاريخ';

  @override
  String hawlLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count يوم على اكتمال الحول',
      few: 'باقي $count أيام على اكتمال الحول',
      two: 'باقي يومين على اكتمال الحول',
      one: 'باقي يوم على اكتمال الحول',
      zero: 'الحول اكتمل النهارده',
    );
    return '$_temp0';
  }

  @override
  String get yourWealth => 'اللي تملكه';

  @override
  String get cash => 'كاش ورصيد البنك';

  @override
  String goldKarat(int karat) {
    return 'ذهب عيار $karat';
  }

  @override
  String get silver => 'فضة';

  @override
  String get grams => 'جم';

  @override
  String get tradeGoods => 'بضاعة للبيع';

  @override
  String get owedToMe => 'فلوس ليك عند الناس';

  @override
  String get owedHint => 'اللي متوقع يرجعلك بس';

  @override
  String get debtsDue => 'ديون مستحقة عليك دلوقتي';

  @override
  String get fillFromRecords => 'املا من سجلاتي';

  @override
  String get filledFromRecords => 'اتملا الكاش والذهب وفلوس الجمعيات من سجلاتك';

  @override
  String get metalPrices => 'أسعار الذهب والفضة';

  @override
  String get goldPrice24 => 'جرام الذهب عيار 24';

  @override
  String get silverPrice => 'جرام الفضة';

  @override
  String get updatePrices => 'حدّث الأسعار';

  @override
  String pricesUpdated(String date) {
    return 'آخر تحديث $date';
  }

  @override
  String get pricesManual => 'مكتوبة بإيدك';

  @override
  String get pricesFailed =>
      'تعذّر جلب الأسعار. راجع الإنترنت أو اكتبها بنفسك.';

  @override
  String get pricesNeeded => 'ضيف أسعار الذهب والفضة عشان نحسب النصاب';

  @override
  String get pricesNote =>
      'السعر العالمي، من غير فرق السوق المحلي أو المصنعية.';

  @override
  String get recordZakat => 'سجّل إنك دفعتها';

  @override
  String get zakatRecorded => 'اتسجلت الزكاة تحت الصدقات';

  @override
  String get zakatNote => 'زكاة المال';

  @override
  String get zakatDisclaimer =>
      'المذاهب مختلفة في ذهب الزينة، وخصم الديون، والنصاب بالذهب أو الفضة. اسأل عالم تثق فيه عن حالتك.';

  @override
  String get reports => 'التقارير';

  @override
  String get reportsHint => 'فلوسك راحت فين، شهر بشهر';

  @override
  String get whereItWent => 'راحت فين';

  @override
  String get sixMonths => 'آخر ست شهور';

  @override
  String get noSpending => 'مفيش مصاريف متسجلة الشهر ده';

  @override
  String get kept => 'الباقي';

  @override
  String get learn => 'دليل الحلال';

  @override
  String get learnHint => 'إيه اللي تبعد عنه، وإزاي تكسب';

  @override
  String get learnMoney => 'تحط فلوسك فين';

  @override
  String get learnEarn => 'طرق للكسب';

  @override
  String get verdictOk => 'جائز';

  @override
  String get verdictConditions => 'بشروط';

  @override
  String get verdictDisputed => 'محل خلاف';

  @override
  String get verdictAvoid => 'ابعد عنه';

  @override
  String get learnDisclaimer =>
      'معلومات عامة للتعريف، مش فتوى ولا نصيحة استثمارية.';

  @override
  String source(String name) {
    return 'المصدر: $name';
  }

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'حسب الجهاز';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'غامق';

  @override
  String get currency => 'العملة';

  @override
  String get currencyNote => 'بيغيّر رمز العملة بس، من غير تحويل للمبالغ.';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get exportHint => 'كل معاملاتك، لـ Excel أو Google Sheets';

  @override
  String get exportFailed => 'تعذّرت مشاركة الملف';

  @override
  String get eraseAll => 'مسح كل البيانات';

  @override
  String get eraseBody =>
      'كل المعاملات والميزانيات والأهداف والجمعيات على الجهاز هتتمسح، ومش هتقدر ترجعها.';

  @override
  String get erase => 'امسح';

  @override
  String get privacyNote => 'من غير حساب، بياناتك بتفضل على جهازك بس.';

  @override
  String get account => 'الحساب';

  @override
  String get accountHint => 'سجّل دخولك عشان بياناتك تتحفظ وتفتحها من أي جهاز';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة السر';

  @override
  String get passwordRule => '8 حروف أو أكتر';

  @override
  String get invalidEmail => 'اكتب بريد إلكتروني صحيح';

  @override
  String get haveAccount => 'عندي حساب';

  @override
  String get needAccount => 'معنديش حساب';

  @override
  String get continueGoogle => 'الدخول بحساب Google';

  @override
  String get forgot => 'نسيت كلمة السر؟';

  @override
  String resetSent(String email) {
    return 'لو فيه حساب بـ $email، هيوصلك رابط لتغيير كلمة السر.';
  }

  @override
  String get authWrong => 'البريد أو كلمة السر غلط';

  @override
  String get authInUse => 'البريد ده له حساب بالفعل. سجّل دخولك بيه.';

  @override
  String get authWeak => 'اختار كلمة سر أقوى';

  @override
  String get authOffline => 'مفيش اتصال. راجع الإنترنت وجرّب تاني.';

  @override
  String get authMany => 'محاولات كتير. استنى كام دقيقة وجرّب تاني.';

  @override
  String get authFailed => 'العملية ما تمتش. جرّب تاني.';

  @override
  String syncedAs(String email) {
    return 'بياناتك محفوظة على $email';
  }

  @override
  String get demoNotUploaded => 'البيانات التجريبية مش هتتضاف لحسابك.';

  @override
  String get guestUploaded => 'كل اللي سجلته لحد دلوقتي هيتضاف لحسابك.';

  @override
  String get unsyncedTitle => 'فيه تعديلات لسه ما اتحفظتش';

  @override
  String get unsyncedBody => 'إنت أوفلاين. لو خرجت دلوقتي التعديلات دي هتضيع.';

  @override
  String get signOutAnyway => 'اخرج برضه';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountBody => 'سجلاتك ومنشوراتك وتعليقاتك هتتمسح نهائياً.';

  @override
  String get accountDeleted => 'اتحذف الحساب';

  @override
  String get syncFailed => 'فيه تعديل ما اتحفظش واترجع زي ما كان';

  @override
  String get cloudOff => 'الجزء ده لسه متفعّلش';

  @override
  String get cloudOffHint =>
      'محتاج حساب سلطان، وهيشتغل أول ما الحسابات تتفتح. باقي التطبيق شغال على جهازك عادي.';

  @override
  String get signInFirst => 'سجّل دخولك الأول';

  @override
  String get verifyFirst => 'أكّد بريدك عشان تكتب';

  @override
  String verifyHint(String email) {
    return 'افتح الرابط اللي بعتناه على $email وارجع هنا.';
  }

  @override
  String get verifyDone => 'أكّدته';

  @override
  String get verifyResend => 'ابعته تاني';

  @override
  String get verifySent => 'اتبعت الرابط';

  @override
  String get verifyNotYet => 'لسه ما اتأكدش';

  @override
  String get community => 'المجتمع';

  @override
  String get communityHint => 'نصايح وأسئلة من ناس بتحوّش زيك';

  @override
  String get topicTip => 'نصيحة';

  @override
  String get topicQuestion => 'سؤال';

  @override
  String get topicSuccess => 'تجربة نجاح';

  @override
  String get noPosts => 'لسه مفيش منشورات';

  @override
  String get noPostsHint => 'اسأل سؤال أو احكي عن حاجة نفعت معاك.';

  @override
  String get newPost => 'منشور جديد';

  @override
  String get postHint => 'إيه اللي ممكن يفيد غيرك؟';

  @override
  String get publish => 'نشر';

  @override
  String get postEmpty => 'اكتب حاجة الأول';

  @override
  String get comments => 'التعليقات';

  @override
  String get addComment => 'اكتب تعليق';

  @override
  String get send => 'إرسال';

  @override
  String get noComments => 'لسه مفيش تعليقات';

  @override
  String get likeAction => 'إعجاب';

  @override
  String get report => 'إبلاغ';

  @override
  String get reported => 'شكراً. المنشور اتخفى وهيتراجع.';

  @override
  String hidePerson(String name) {
    return 'إخفاء منشورات $name';
  }

  @override
  String personHidden(String name) {
    return 'مش هتشوف منشورات $name';
  }

  @override
  String get deletePostTitle => 'تحذف المنشور ده؟';

  @override
  String get deletePostBody => 'التعليقات والإعجابات هتتحذف كمان.';

  @override
  String get anonymous => 'مستخدم';

  @override
  String get moreActions => 'خيارات تانية';

  @override
  String minutesAgo(int count) {
    return 'من $count د';
  }

  @override
  String hoursAgo(int count) {
    return 'من $count س';
  }

  @override
  String get justNow => 'دلوقتي';

  @override
  String get advisor => 'مستشار سلطان';

  @override
  String get advisorHint => 'اسأل عن التحويش والميزانية والاختيارات الحلال';

  @override
  String get advisorShare => 'شارك إجماليات الشهر';

  @override
  String get advisorShareHint =>
      'بنبعت الإجماليات بس لـ Gemini من Google، من غير ملاحظاتك ولا اسمك.';

  @override
  String get advisorAsk => 'اكتب سؤالك';

  @override
  String get advisorError => 'ما وصلش رد. جرّب تاني.';

  @override
  String get advisorNote =>
      'الذكاء الاصطناعي ممكن يغلط. راجع الأحكام مع عالم والقرارات الكبيرة مع متخصص.';

  @override
  String get advisorQ1 => 'أوفّر منين الشهر ده؟';

  @override
  String get advisorQ2 => 'أعمل صندوق طوارئ إزاي؟';

  @override
  String get advisorQ3 => 'أعمل إيه بفلوس الجمعية لما أقبضها؟';

  @override
  String get investments => 'الذهب والاستثمارات';

  @override
  String get investmentsHint => 'تملك إيه وقيمته النهارده كام';

  @override
  String get totalWorth => 'القيمة النهارده';

  @override
  String paidFor(String amount) {
    return 'دفعت $amount';
  }

  @override
  String gain(String amount, String percent) {
    return 'كسبان $amount ($percent%)';
  }

  @override
  String loss(String amount, String percent) {
    return 'خسران $amount ($percent%)';
  }

  @override
  String get newHolding => 'إضافة استثمار';

  @override
  String get editHolding => 'تعديل الاستثمار';

  @override
  String get noHoldings => 'لسه مفيش استثمارات';

  @override
  String get noHoldingsHint =>
      'ضيف الذهب أو الأسهم أو الصكوك. الذهب بيتحدّث بالسعر الحالي.';

  @override
  String get kindGold => 'ذهب';

  @override
  String get kindSilver => 'فضة';

  @override
  String get kindShares => 'أسهم';

  @override
  String get kindSukuk => 'صكوك';

  @override
  String get kindRealEstate => 'عقار';

  @override
  String get kindOther => 'أخرى';

  @override
  String get weight => 'الوزن';

  @override
  String karatLabel(int karat) {
    return 'عيار $karat';
  }

  @override
  String get costPaid => 'دفعت كام';

  @override
  String get worthNow => 'قيمته دلوقتي';

  @override
  String get priceMissing => 'حدّث الأسعار عشان تشوف قيمته';

  @override
  String get city => 'مدينة مواقيت الصلاة';

  @override
  String get fajr => 'الفجر';

  @override
  String get dhuhr => 'الظهر';

  @override
  String get asr => 'العصر';

  @override
  String get maghrib => 'المغرب';

  @override
  String get isha => 'العشاء';

  @override
  String nextPrayer(String prayer, String time) {
    return '$prayer $time';
  }

  @override
  String get addExpense => 'سجّل مصروف';

  @override
  String get tools => 'الأدوات';

  @override
  String goalOutOf(String amount) {
    return 'من $amount';
  }

  @override
  String get welcomeTitle => 'كن سلطان مالك';

  @override
  String get welcomeBody =>
      'اعرف تقدر تصرف كام النهارده، وادفع جمعيتك في ميعادها، واحسب زكاتك.';

  @override
  String get yourName => 'تحب نناديك بإيه؟';

  @override
  String get start => 'ابدأ';

  @override
  String get startDemo => 'جرّب ببيانات تجريبية';

  @override
  String get catFood => 'أكل وشرب';

  @override
  String get catHome => 'البيت';

  @override
  String get catTransport => 'مواصلات';

  @override
  String get catBills => 'فواتير';

  @override
  String get catHealth => 'صحة';

  @override
  String get catEducation => 'تعليم';

  @override
  String get catFamily => 'الأهل';

  @override
  String get catShopping => 'تسوّق';

  @override
  String get catOutings => 'خروجات';

  @override
  String get catCharity => 'صدقات';

  @override
  String get catOther => 'حاجات تانية';

  @override
  String get catSalary => 'مرتب';

  @override
  String get catFreelance => 'شغل حر';

  @override
  String get catBusiness => 'تجارة';

  @override
  String get catGift => 'هدية';

  @override
  String get catGoal => 'هدف ادخار';

  @override
  String get catGamiya => 'جمعية';

  @override
  String get options => 'خيارات';

  @override
  String yourTurn(int turn) {
    return 'دورك رقم $turn';
  }

  @override
  String get repeatEntry => 'كرّر حاجة سجّلتها';

  @override
  String get goalIdeas => 'مواسم جاية';

  @override
  String get seasonRamadan => 'رمضان';

  @override
  String get seasonFitr => 'عيد الفطر';

  @override
  String get seasonAdha => 'أضحية العيد';

  @override
  String get addToWealth => 'عندك حاجة من دول؟';

  @override
  String get whatIf => 'لو اشتريت حاجة؟';

  @override
  String get whatIfPrice => 'سعرها كام؟';

  @override
  String get whatIfLeft => 'هيفضل لك النهارده';

  @override
  String get whatIfOver => 'هتعدّي حد النهارده بـ';

  @override
  String get whatIfStart => 'اكتب السعر وشوف هيأثر على يومك وشهرك إزاي.';

  @override
  String get whatIfFits => 'في حدود النهارده. باقي الشهر زي ما هو.';

  @override
  String whatIfDaily(String after, String before) {
    return 'من بكرة هيبقى لك $after في اليوم بدل $before.';
  }

  @override
  String whatIfLastDay(String amount) {
    return 'هيفضل لك $amount في آخر يوم في الشهر.';
  }

  @override
  String whatIfShort(String amount) {
    return 'فلوس الشهر مش هتكفي. هتنقص $amount.';
  }

  @override
  String whatIfGoal(String goal, int after, int before) {
    return 'لو حطيتها في «$goal» هتوصل $after% بدل $before%.';
  }

  @override
  String get whatIfRecord => 'اشتريتها، سجّلها';

  @override
  String get sadaqah => 'الصدقة';

  @override
  String get sadaqahHint => 'اللي طلّعته، ليك إنت بس';

  @override
  String get sadaqahMonth => 'صدقتك الشهر ده';

  @override
  String sadaqahYear(String amount) {
    return 'آخر 12 شهر: $amount';
  }

  @override
  String get sadaqahAdd => 'سجّل صدقة';

  @override
  String get sadaqahMonths => 'آخر 12 شهر';

  @override
  String get sadaqahNote =>
      'الزكاة وتطهير الدخل مش محسوبين هنا، لأنهم مش صدقة تطوّع.';

  @override
  String get sadaqahEmpty => 'لسه مفيش صدقات مسجّلة';

  @override
  String get recap => 'حصاد الشهر';

  @override
  String get recapHint => 'صورة تشاركها من غير أي مبالغ';

  @override
  String recapDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'من $count يوم في الحدود',
      few: 'من $count أيام في الحدود',
      two: 'من يومين في الحدود',
      one: 'من يوم واحد في الحدود',
    );
    return '$_temp0';
  }

  @override
  String get recapSaved => 'ادخار من الدخل';

  @override
  String recapTop(String category) {
    return 'أكتر صرف: $category';
  }

  @override
  String get recapGoal => 'أقرب هدف وصل';

  @override
  String get recapPrivate =>
      'الصورة فيها نسب وأيام بس. مفيش مبالغ ولا أسماء أهداف ولا صدقات.';

  @override
  String get recapNeedsIncome => 'سجّل دخل الشهر ده الأول عشان نحسب حصاده.';

  @override
  String get recapShare => 'مشاركة';

  @override
  String get shareFailed => 'تعذّرت المشاركة. جرّب تاني.';
}
