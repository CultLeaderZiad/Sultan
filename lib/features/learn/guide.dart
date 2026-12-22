enum Verdict { ok, conditions, disputed, avoid }

/// A bilingual entry in the halal guide.
///
/// Rulings are summaries of published resolutions and standards, named in
/// [sourceAr]. Where recognised bodies disagree, the entry says so.
class GuideItem {
  const GuideItem({
    required this.verdict,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    this.sourceAr,
    this.sourceEn,
  });

  final Verdict verdict;
  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final String bodyEn;
  final String? sourceAr;
  final String? sourceEn;
}

const _academyAr = 'مجمع الفقه الإسلامي الدولي';
const _academyEn = 'International Islamic Fiqh Academy';

const moneyGuide = [
  GuideItem(
    verdict: Verdict.ok,
    titleAr: 'الذهب والفضة',
    titleEn: 'Gold and silver',
    bodyAr: 'اشترِ واستلم في نفس المجلس. الشراء بالتقسيط أو الحجز من غير استلام محل منع عند أغلب العلماء.',
    bodyEn: 'Pay and take delivery in the same sitting. Most scholars do not allow buying it on instalments or without taking possession.',
  ),
  GuideItem(
    verdict: Verdict.conditions,
    titleAr: 'الأسهم',
    titleEn: 'Shares',
    bodyAr: 'نشاط الشركة لازم يكون مباح. معيار أيوفي يشترط كمان إن القروض الربوية والودائع الربوية كل واحدة أقل من 30% من القيمة السوقية، والدخل المحرم ما يزيدش عن 5%، وتخرج نصيبك منه.',
    bodyEn: 'The company\'s business must be lawful. AAOIFI also caps interest-bearing debt and deposits at 30% of market value each, and unlawful income at 5%, which you give away.',
    sourceAr: 'أيوفي، المعيار الشرعي 21',
    sourceEn: 'AAOIFI Shariah Standard 21',
  ),
  GuideItem(
    verdict: Verdict.conditions,
    titleAr: 'الصكوك',
    titleEn: 'Sukuk',
    bodyAr: 'حصة في أصل أو مشروع حقيقي، والعائد من ربحه. اتأكد إن عليها هيئة شرعية وإن رأس المال مش مضمون من المدير.',
    bodyEn: 'A share in a real asset or project, paid from its profit. Check that a Shariah board has approved it and that the manager does not guarantee your capital.',
    sourceAr: 'أيوفي، المعيار الشرعي 17',
    sourceEn: 'AAOIFI Shariah Standard 17',
  ),
  GuideItem(
    verdict: Verdict.conditions,
    titleAr: 'الشراء بالتقسيط',
    titleEn: 'Buying on instalments',
    bodyAr: 'السعر الأعلى للتقسيط جائز لو اتفقتوا على سعر واحد نهائي قبل الشراء. غرامة التأخير اللي بتزود الدين ربا.',
    bodyEn: 'A higher price for instalments is allowed if you settle on one final price first. A late fee that increases the debt is riba.',
    sourceAr: _academyAr,
    sourceEn: _academyEn,
  ),
  GuideItem(
    verdict: Verdict.disputed,
    titleAr: 'شهادات وودائع البنوك التقليدية',
    titleEn: 'Conventional bank deposits and certificates',
    bodyAr: 'مجمع الفقه الإسلامي الدولي اعتبر فوايدها ربا، ودار الإفتاء المصرية أجازتها باعتبارها عقد تمويل. لو عايز تبعد عن الخلاف، شوف حساب مضاربة في بنك إسلامي.',
    bodyEn: 'The International Islamic Fiqh Academy ruled that the interest is riba. Egypt\'s Dar al-Ifta permits it as a financing contract. To stay clear of the dispute, look at a mudarabah account in an Islamic bank.',
  ),
  GuideItem(
    verdict: Verdict.disputed,
    titleAr: 'العملات الرقمية',
    titleEn: 'Cryptocurrency',
    bodyAr: 'دار الإفتاء المصرية منعتها للغرر والمخاطرة، وعلماء تانيين أجازوا بعضها بشروط. والسعر ممكن يقع في يوم.',
    bodyEn: 'Egypt\'s Dar al-Ifta prohibits trading it because of its uncertainty and risk. Other scholars permit some coins with conditions. Prices can collapse in a day.',
  ),
  GuideItem(
    verdict: Verdict.avoid,
    titleAr: 'السندات بفائدة',
    titleEn: 'Interest-bearing bonds',
    bodyAr: 'قرض بفائدة مضمونة. البديل صكوك عليها رقابة شرعية.',
    bodyEn: 'A loan with guaranteed interest. Sukuk under Shariah supervision are the alternative.',
    sourceAr: _academyAr,
    sourceEn: _academyEn,
  ),
  GuideItem(
    verdict: Verdict.avoid,
    titleAr: '«استثمار» بربح ثابت مضمون',
    titleEn: '"Investments" with a fixed guaranteed return',
    bodyAr: 'حد بياخد فلوسك ويوعدك بنسبة ثابتة كل شهر. شرعاً ده قرض بفائدة، وعملياً ده شكل أغلب عمليات النصب.',
    bodyEn: 'Someone takes your money and promises a fixed percentage every month. In fiqh that is a loan with interest. In practice it is what most scams look like.',
  ),
];

const earnGuide = [
  GuideItem(
    verdict: Verdict.ok,
    titleAr: 'شغل حر بمهارة',
    titleEn: 'Freelance a skill',
    bodyAr: 'تصميم، برمجة، ترجمة، مونتاج. ابدأ بمهارة واحدة و3 نماذج شغل على خمسات أو مستقل أو Upwork.',
    bodyEn: 'Design, code, translation, video editing. Start with one skill and three samples on Khamsat, Mostaql or Upwork.',
  ),
  GuideItem(
    verdict: Verdict.ok,
    titleAr: 'دروس أونلاين',
    titleEn: 'Teach online',
    bodyAr: 'مادة إنت شاطر فيها، أو قرآن، أو لغة. ابدأ بطالبين من معارفك وخد رأيهم.',
    bodyEn: 'A subject you are good at, Quran, or a language. Start with two students you know and ask what they think.',
  ),
  GuideItem(
    verdict: Verdict.ok,
    titleAr: 'توصيل ومشاوير',
    titleEn: 'Driving and delivery',
    bodyAr: 'احسب البنزين والصيانة وعمولة التطبيق قبل ما تقول كسبت كام، وسجلهم هنا تحت المواصلات.',
    bodyEn: 'Work out fuel, maintenance and the app\'s commission before you count your profit, and record them here under Transport.',
  ),
  GuideItem(
    verdict: Verdict.conditions,
    titleAr: 'بيع من غير مخزون (دروبشيبينج)',
    titleEn: 'Dropshipping',
    bodyAr: 'ما تبعش سلعة معينة لسه مش ملكك. الحل إنك تكون وكيل بعمولة عن المورد، أو تشتري وتستلم الأول، أو تبيع بعقد سَلَم بشروطه.',
    bodyEn: 'Do not sell a specific item you do not own yet. Act as the supplier\'s agent for a commission, buy and take delivery first, or use a valid salam contract.',
  ),
  GuideItem(
    verdict: Verdict.conditions,
    titleAr: 'محتوى وإعلانات',
    titleEn: 'Content and ads',
    bodyAr: 'المكسب من جنس المحتوى والإعلان. اقفل تصنيفات القمار والقروض والمواعدة من إعدادات الإعلانات.',
    bodyEn: 'The income is as clean as the content and the ads. Block gambling, loan and dating categories in your ad settings.',
  ),
  GuideItem(
    verdict: Verdict.conditions,
    titleAr: 'التسويق بالعمولة',
    titleEn: 'Affiliate marketing',
    bodyAr: 'منتج مباح، وعمولة معلومة، ووصف صادق. ابعد عن التسويق الشبكي اللي بيكسب من الاشتراكات مش من البيع.',
    bodyEn: 'A lawful product, a known commission and an honest description. Avoid network marketing that earns from sign-ups, not sales.',
  ),
];
