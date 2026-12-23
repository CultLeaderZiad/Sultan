// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sultan';

  @override
  String get navHome => 'Home';

  @override
  String get navEntries => 'Entries';

  @override
  String get navPlan => 'Plan';

  @override
  String get navZakat => 'Zakat';

  @override
  String get navMore => 'More';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get edit => 'Edit';

  @override
  String get amount => 'Amount';

  @override
  String get invalidAmount => 'Enter an amount above zero';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get nameField => 'Name';

  @override
  String get nameRequired => 'Enter a name';

  @override
  String get loadFailed =>
      'Your data could not be opened. Close the app and open it again.';

  @override
  String hello(String name) {
    return 'Hello $name';
  }

  @override
  String get safeToday => 'You can spend today';

  @override
  String get overToday => 'Over today\'s limit by';

  @override
  String get monthShort => 'This month is short by';

  @override
  String get noIncomeYet =>
      'Add this month\'s income to see what you can spend each day.';

  @override
  String get addIncome => 'Add income';

  @override
  String daysLeftInMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left in the month',
      one: 'Last day of the month',
    );
    return '$_temp0';
  }

  @override
  String spentTodayLine(String amount) {
    return '$amount spent today';
  }

  @override
  String get friezeWithin => 'Within limit';

  @override
  String get friezeOver => 'Over limit';

  @override
  String get friezeAhead => 'Still ahead';

  @override
  String friezeDay(String amount, int day) {
    return 'Day $day: $amount';
  }

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get spending => 'Spending';

  @override
  String get setAside => 'Set aside';

  @override
  String get comingUp => 'Needs attention';

  @override
  String get recentEntries => 'Latest entries';

  @override
  String get seeAll => 'See all';

  @override
  String get noEntries => 'No entries yet';

  @override
  String get noEntriesHint =>
      'Record your first expense or income. It takes a few seconds.';

  @override
  String get noMatches => 'No entries match your search';

  @override
  String get addEntry => 'Add entry';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get entrySaved => 'Entry saved';

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get note => 'Note (optional)';

  @override
  String get date => 'Date';

  @override
  String get category => 'Category';

  @override
  String get doubtfulIncome => 'From a doubtful source';

  @override
  String get doubtfulHint =>
      'Such as interest. Sultan keeps it aside until you give it away.';

  @override
  String get search => 'Search notes and categories';

  @override
  String get filterAll => 'All';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String budgetOver(String amount, String category) {
    return '$category is over budget by $amount';
  }

  @override
  String budgetNear(String amount, String category) {
    return '$category: $amount left in the budget';
  }

  @override
  String gamiyaDue(String amount, String name) {
    return '$name: pay $amount';
  }

  @override
  String gamiyaCollect(String amount, String name) {
    return '$name: collect $amount';
  }

  @override
  String purifyTitle(String amount) {
    return 'Give away $amount of doubtful income';
  }

  @override
  String purifyBody(String amount) {
    return 'This marks the income as purified and records $amount under charity.';
  }

  @override
  String get purifyAction => 'I gave it away';

  @override
  String get purifyNote => 'Purifying doubtful income';

  @override
  String get purifyDone => 'Recorded as given away';

  @override
  String zakatSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zakat is due in $count days',
      one: 'Zakat is due tomorrow',
      zero: 'Zakat is due today',
    );
    return '$_temp0';
  }

  @override
  String get budgets => 'Budgets';

  @override
  String get goals => 'Goals';

  @override
  String get gamiyat => 'Gam\'iyas';

  @override
  String get budgetsHint => 'Tap a category to set its monthly limit.';

  @override
  String get noLimit => 'No limit';

  @override
  String budgetFor(String category) {
    return 'Monthly limit for $category';
  }

  @override
  String get budgetZeroHint => 'Enter 0 to remove the limit';

  @override
  String ofAmount(String part, String whole) {
    return '$part of $whole';
  }

  @override
  String leftAmount(String amount) {
    return '$amount left';
  }

  @override
  String overAmount(String amount) {
    return '$amount over';
  }

  @override
  String get newGoal => 'New goal';

  @override
  String get noGoals => 'What are you saving for?';

  @override
  String get noGoalsHint =>
      'A wedding, a car, Umrah. Set the amount and Sultan works out the monthly share.';

  @override
  String get goalTarget => 'Target amount';

  @override
  String get goalDeadline => 'Target date (optional)';

  @override
  String goalPerMonth(String amount) {
    return '$amount a month to arrive on time';
  }

  @override
  String get goalReached => 'Goal reached';

  @override
  String get deposit => 'Add money';

  @override
  String get withdraw => 'Take out';

  @override
  String withdrawTooMuch(String amount) {
    return 'You only have $amount in this goal';
  }

  @override
  String get deleteGoalBody =>
      'Its deposits are deleted too, and the money counts as available again.';

  @override
  String get deleteGamiyaBody => 'All its recorded payments are deleted too.';

  @override
  String get newGamiya => 'New gam\'iya';

  @override
  String get noGamiyat => 'Track your gam\'iya';

  @override
  String get noGamiyatHint =>
      'Add your share, the number of members and your turn. Sultan reminds you when to pay and when to collect.';

  @override
  String get share => 'Monthly share';

  @override
  String get members => 'Members';

  @override
  String get myTurn => 'My turn';

  @override
  String get startDate => 'First payment';

  @override
  String get turnRange => 'Between 1 and the number of members';

  @override
  String get membersRange => 'Between 2 and 60';

  @override
  String get pot => 'You collect';

  @override
  String potOn(String amount, String date) {
    return '$amount on $date';
  }

  @override
  String paidRounds(int paid, int total) {
    return '$paid of $total paid';
  }

  @override
  String nextPayment(String date) {
    return 'Next payment $date';
  }

  @override
  String overduePayment(String date) {
    return 'Payment was due $date';
  }

  @override
  String get payShare => 'Record payment';

  @override
  String get collectPot => 'Record payout';

  @override
  String get collected => 'Collected';

  @override
  String get finished => 'Finished';

  @override
  String savedToGoal(String name) {
    return 'Added to $name';
  }

  @override
  String get zakatDue => 'Zakat due';

  @override
  String zakatDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get belowNisab => 'Below nisab, no zakat due';

  @override
  String belowNisabBy(String amount) {
    return '$amount short of the nisab';
  }

  @override
  String get zakatableWealth => 'Zakatable wealth';

  @override
  String get nisab => 'Nisab';

  @override
  String get nisabGold => '85 g gold';

  @override
  String get nisabSilver => '595 g silver';

  @override
  String get nisabBasis => 'Nisab measured by';

  @override
  String get hawl => 'Lunar year (hawl)';

  @override
  String get hawlStart => 'When did your wealth first reach the nisab?';

  @override
  String get hawlPick => 'Choose the date';

  @override
  String hawlLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left in your lunar year',
      one: '1 day left in your lunar year',
      zero: 'Your lunar year is complete today',
    );
    return '$_temp0';
  }

  @override
  String get yourWealth => 'What you own';

  @override
  String get cash => 'Cash and bank balance';

  @override
  String goldKarat(int karat) {
    return 'Gold ${karat}k';
  }

  @override
  String get silver => 'Silver';

  @override
  String get grams => 'g';

  @override
  String get tradeGoods => 'Goods for sale';

  @override
  String get owedToMe => 'Money owed to you';

  @override
  String get owedHint => 'Only what you expect to get back';

  @override
  String get debtsDue => 'Debts due now';

  @override
  String get fillFromRecords => 'Fill from my records';

  @override
  String get filledFromRecords =>
      'Cash, gold and gam\'iya money filled from your records';

  @override
  String get metalPrices => 'Metal prices';

  @override
  String get goldPrice24 => 'Gold 24k, per gram';

  @override
  String get silverPrice => 'Silver, per gram';

  @override
  String get updatePrices => 'Update prices';

  @override
  String pricesUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get pricesManual => 'Entered by you';

  @override
  String get pricesFailed =>
      'Could not get prices. Check your connection, or type them in.';

  @override
  String get pricesNeeded => 'Add metal prices to work out the nisab';

  @override
  String get pricesNote =>
      'World spot price, without local markup or workmanship.';

  @override
  String get recordZakat => 'Record as paid';

  @override
  String get zakatRecorded => 'Zakat recorded under charity';

  @override
  String get zakatNote => 'Zakat';

  @override
  String get zakatDisclaimer =>
      'Schools of law differ on worn jewellery, on deducting debts, and on gold or silver nisab. Ask a scholar you trust about your case.';

  @override
  String get reports => 'Reports';

  @override
  String get reportsHint => 'Where your money went, month by month';

  @override
  String get whereItWent => 'Where it went';

  @override
  String get sixMonths => 'Last six months';

  @override
  String get noSpending => 'No spending recorded this month';

  @override
  String get kept => 'Left over';

  @override
  String get learn => 'Halal guide';

  @override
  String get learnHint => 'What to avoid, and ways to earn';

  @override
  String get learnMoney => 'Where to put it';

  @override
  String get learnEarn => 'Ways to earn';

  @override
  String get verdictOk => 'Permitted';

  @override
  String get verdictConditions => 'With conditions';

  @override
  String get verdictDisputed => 'Scholars differ';

  @override
  String get verdictAvoid => 'Avoid';

  @override
  String get learnDisclaimer =>
      'A general introduction, not a fatwa or investment advice.';

  @override
  String source(String name) {
    return 'Source: $name';
  }

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get currency => 'Currency';

  @override
  String get currencyNote =>
      'Changes the symbol only. Amounts are not converted.';

  @override
  String get exportCsv => 'Export to CSV';

  @override
  String get exportHint => 'All your entries, for Excel or Google Sheets';

  @override
  String get exportFailed => 'The file could not be shared';

  @override
  String get eraseAll => 'Erase all data';

  @override
  String get eraseBody =>
      'Every entry, budget, goal and gam\'iya on this device is deleted. This cannot be undone.';

  @override
  String get erase => 'Erase';

  @override
  String get privacyNote =>
      'Without an account, your data stays on this device.';

  @override
  String get account => 'Account';

  @override
  String get accountHint =>
      'Sign in to back up your data and use it on any device';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordRule => 'At least 8 characters';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get needAccount => 'I need an account';

  @override
  String get continueGoogle => 'Continue with Google';

  @override
  String get forgot => 'Forgot your password?';

  @override
  String resetSent(String email) {
    return 'If $email has an account, a reset link is on its way.';
  }

  @override
  String get authWrong => 'Wrong email or password';

  @override
  String get authInUse => 'This email already has an account. Sign in instead.';

  @override
  String get authWeak => 'Choose a stronger password';

  @override
  String get authOffline => 'No connection. Check your internet and try again.';

  @override
  String get authMany => 'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authFailed => 'That did not work. Try again.';

  @override
  String syncedAs(String email) {
    return 'Backed up to $email';
  }

  @override
  String get demoNotUploaded =>
      'The sample data will not be added to your account.';

  @override
  String get guestUploaded =>
      'What you have recorded so far is added to your account.';

  @override
  String get unsyncedTitle => 'Some changes are not backed up yet';

  @override
  String get unsyncedBody =>
      'You are offline. If you sign out now, those changes are lost.';

  @override
  String get signOutAnyway => 'Sign out anyway';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'Your records, posts and comments are deleted for good.';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get syncFailed => 'A change could not be backed up and was undone';

  @override
  String get cloudOff => 'Not switched on yet';

  @override
  String get cloudOffHint =>
      'This part needs a Sultan account and will work once accounts open. Everything else runs on your device.';

  @override
  String get signInFirst => 'Sign in first';

  @override
  String get verifyFirst => 'Confirm your email to post';

  @override
  String verifyHint(String email) {
    return 'Open the link we sent to $email, then come back here.';
  }

  @override
  String get verifyDone => 'I confirmed it';

  @override
  String get verifyResend => 'Send again';

  @override
  String get verifySent => 'Link sent';

  @override
  String get verifyNotYet => 'Not confirmed yet';

  @override
  String get community => 'Community';

  @override
  String get communityHint => 'Tips and questions from people saving like you';

  @override
  String get topicTip => 'Tip';

  @override
  String get topicQuestion => 'Question';

  @override
  String get topicSuccess => 'Success';

  @override
  String get noPosts => 'No posts here yet';

  @override
  String get noPostsHint => 'Ask a question or share what worked for you.';

  @override
  String get newPost => 'New post';

  @override
  String get postHint => 'What would help someone else?';

  @override
  String get publish => 'Publish';

  @override
  String get postEmpty => 'Write something first';

  @override
  String get comments => 'Comments';

  @override
  String get addComment => 'Write a comment';

  @override
  String get send => 'Send';

  @override
  String get noComments => 'No comments yet';

  @override
  String get likeAction => 'Like';

  @override
  String get report => 'Report';

  @override
  String get reported => 'Thanks. The post is hidden and will be reviewed.';

  @override
  String hidePerson(String name) {
    return 'Hide $name\'s posts';
  }

  @override
  String personHidden(String name) {
    return 'You will not see posts from $name';
  }

  @override
  String get deletePostTitle => 'Delete this post?';

  @override
  String get deletePostBody => 'Its comments and likes are deleted too.';

  @override
  String get anonymous => 'Someone';

  @override
  String get moreActions => 'More options';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String hoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get justNow => 'Just now';

  @override
  String get advisor => 'Sultan\'s advisor';

  @override
  String get advisorHint => 'Ask about saving, budgeting and halal choices';

  @override
  String get advisorShare => 'Share this month\'s totals';

  @override
  String get advisorShareHint =>
      'Only totals by category are sent to Google\'s Gemini, never your notes or name.';

  @override
  String get advisorAsk => 'Ask a question';

  @override
  String get advisorError => 'No answer arrived. Try again.';

  @override
  String get advisorNote =>
      'AI can be wrong. Check rulings with a scholar and big decisions with a professional.';

  @override
  String get advisorQ1 => 'Where can I cut spending this month?';

  @override
  String get advisorQ2 => 'How do I build an emergency fund?';

  @override
  String get advisorQ3 => 'What should I do with a gam\'iya payout?';

  @override
  String get investments => 'Gold and investments';

  @override
  String get investmentsHint => 'What you own and what it is worth today';

  @override
  String get totalWorth => 'Worth today';

  @override
  String paidFor(String amount) {
    return 'Paid $amount';
  }

  @override
  String gain(String amount, String percent) {
    return 'Up $amount ($percent%)';
  }

  @override
  String loss(String amount, String percent) {
    return 'Down $amount ($percent%)';
  }

  @override
  String get newHolding => 'Add investment';

  @override
  String get editHolding => 'Edit investment';

  @override
  String get noHoldings => 'Nothing here yet';

  @override
  String get noHoldingsHint =>
      'Add your gold, shares or sukuk. Gold follows the live price.';

  @override
  String get kindGold => 'Gold';

  @override
  String get kindSilver => 'Silver';

  @override
  String get kindShares => 'Shares';

  @override
  String get kindSukuk => 'Sukuk';

  @override
  String get kindRealEstate => 'Property';

  @override
  String get kindOther => 'Other';

  @override
  String get weight => 'Weight';

  @override
  String karatLabel(int karat) {
    return 'Karat $karat';
  }

  @override
  String get costPaid => 'What you paid';

  @override
  String get worthNow => 'Worth now';

  @override
  String get priceMissing => 'Update prices to see its value';

  @override
  String get city => 'City for prayer times';

  @override
  String get fajr => 'Fajr';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String nextPrayer(String prayer, String time) {
    return '$prayer $time';
  }

  @override
  String get addExpense => 'Add expense';

  @override
  String get tools => 'Tools';

  @override
  String goalOutOf(String amount) {
    return 'of $amount';
  }

  @override
  String get welcomeTitle => 'Be the sultan of your money';

  @override
  String get welcomeBody =>
      'Know what you can spend today, pay your gam\'iya on time, and work out your zakat.';

  @override
  String get yourName => 'What should we call you?';

  @override
  String get start => 'Start';

  @override
  String get startDemo => 'Look around with sample data';

  @override
  String get catFood => 'Food';

  @override
  String get catHome => 'Home';

  @override
  String get catTransport => 'Transport';

  @override
  String get catBills => 'Bills';

  @override
  String get catHealth => 'Health';

  @override
  String get catEducation => 'Education';

  @override
  String get catFamily => 'Family';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catOutings => 'Outings';

  @override
  String get catCharity => 'Charity';

  @override
  String get catOther => 'Other';

  @override
  String get catSalary => 'Salary';

  @override
  String get catFreelance => 'Freelance';

  @override
  String get catBusiness => 'Business';

  @override
  String get catGift => 'Gift';

  @override
  String get catGoal => 'Savings goal';

  @override
  String get catGamiya => 'Gam\'iya';

  @override
  String get options => 'Options';

  @override
  String yourTurn(int turn) {
    return 'Your turn: no. $turn';
  }

  @override
  String get repeatEntry => 'Repeat a recent one';

  @override
  String get goalIdeas => 'Coming seasons';

  @override
  String get seasonRamadan => 'Ramadan';

  @override
  String get seasonFitr => 'Eid al-Fitr';

  @override
  String get seasonAdha => 'Eid al-Adha sacrifice';

  @override
  String get addToWealth => 'Do you own any of these?';

  @override
  String get whatIf => 'What if I buy something?';

  @override
  String get whatIfPrice => 'What does it cost?';

  @override
  String get whatIfLeft => 'Left for today';

  @override
  String get whatIfOver => 'Over today\'s limit by';

  @override
  String get whatIfStart =>
      'Enter a price to see what it does to your day and month.';

  @override
  String get whatIfFits =>
      'It fits today. The rest of the month stays the same.';

  @override
  String whatIfDaily(String after, String before) {
    return 'From tomorrow you would have $after a day instead of $before.';
  }

  @override
  String whatIfLastDay(String amount) {
    return 'You would have $amount left on the last day of the month.';
  }

  @override
  String whatIfShort(String amount) {
    return 'This month\'s money won\'t cover it. You would be $amount short.';
  }

  @override
  String whatIfGoal(String goal, int after, int before) {
    return 'Put it in “$goal” and you reach $after% instead of $before%.';
  }

  @override
  String get whatIfRecord => 'I bought it, record it';

  @override
  String get sadaqah => 'Sadaqah';

  @override
  String get sadaqahHint => 'What you gave, for your eyes only';

  @override
  String get sadaqahMonth => 'Given this month';

  @override
  String sadaqahYear(String amount) {
    return 'Last 12 months: $amount';
  }

  @override
  String get sadaqahAdd => 'Record sadaqah';

  @override
  String get sadaqahMonths => 'Last 12 months';

  @override
  String get sadaqahNote =>
      'Zakat and purified income are not counted here, because they are not voluntary.';

  @override
  String get sadaqahEmpty => 'No sadaqah recorded yet';

  @override
  String get recap => 'Month recap';

  @override
  String get recapHint => 'A picture to share, with no amounts';

  @override
  String recapDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'of $count days within limit',
      one: 'of 1 day within limit',
    );
    return '$_temp0';
  }

  @override
  String get recapSaved => 'Income set aside';

  @override
  String recapTop(String category) {
    return 'Top spending: $category';
  }

  @override
  String get recapGoal => 'Closest goal is at';

  @override
  String get recapPrivate =>
      'The picture holds only percentages and days. No amounts, goal names or sadaqah.';

  @override
  String get recapNeedsIncome =>
      'Record this month\'s income first to see its recap.';

  @override
  String get recapShare => 'Share';

  @override
  String get shareFailed => 'Sharing failed. Try again.';
}
