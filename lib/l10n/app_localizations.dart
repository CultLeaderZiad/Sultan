import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sultan'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get navEntries;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navZakat.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get navZakat;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero'**
  String get invalidAmount;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumber;

  /// No description provided for @nameField.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameField;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get nameRequired;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your data could not be opened. Close the app and open it again.'**
  String get loadFailed;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}'**
  String hello(String name);

  /// No description provided for @safeToday.
  ///
  /// In en, this message translates to:
  /// **'You can spend today'**
  String get safeToday;

  /// No description provided for @overToday.
  ///
  /// In en, this message translates to:
  /// **'Over today\'s limit by'**
  String get overToday;

  /// No description provided for @monthShort.
  ///
  /// In en, this message translates to:
  /// **'This month is short by'**
  String get monthShort;

  /// No description provided for @noIncomeYet.
  ///
  /// In en, this message translates to:
  /// **'Add this month\'s income to see what you can spend each day.'**
  String get noIncomeYet;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get addIncome;

  /// No description provided for @daysLeftInMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last day of the month} other{{count} days left in the month}}'**
  String daysLeftInMonth(int count);

  /// No description provided for @spentTodayLine.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent today'**
  String spentTodayLine(String amount);

  /// No description provided for @friezeWithin.
  ///
  /// In en, this message translates to:
  /// **'Within limit'**
  String get friezeWithin;

  /// No description provided for @friezeOver.
  ///
  /// In en, this message translates to:
  /// **'Over limit'**
  String get friezeOver;

  /// No description provided for @friezeAhead.
  ///
  /// In en, this message translates to:
  /// **'Still ahead'**
  String get friezeAhead;

  /// No description provided for @friezeDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}: {amount}'**
  String friezeDay(String amount, int day);

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @spending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spending;

  /// No description provided for @setAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get setAside;

  /// No description provided for @comingUp.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get comingUp;

  /// No description provided for @recentEntries.
  ///
  /// In en, this message translates to:
  /// **'Latest entries'**
  String get recentEntries;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get noEntries;

  /// No description provided for @noEntriesHint.
  ///
  /// In en, this message translates to:
  /// **'Record your first expense or income. It takes a few seconds.'**
  String get noEntriesHint;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No entries match your search'**
  String get noMatches;

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @entrySaved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved'**
  String get entrySaved;

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get note;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @doubtfulIncome.
  ///
  /// In en, this message translates to:
  /// **'From a doubtful source'**
  String get doubtfulIncome;

  /// No description provided for @doubtfulHint.
  ///
  /// In en, this message translates to:
  /// **'Such as interest. Sultan keeps it aside until you give it away.'**
  String get doubtfulHint;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search notes and categories'**
  String get search;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'{category} is over budget by {amount}'**
  String budgetOver(String amount, String category);

  /// No description provided for @budgetNear.
  ///
  /// In en, this message translates to:
  /// **'{category}: {amount} left in the budget'**
  String budgetNear(String amount, String category);

  /// No description provided for @gamiyaDue.
  ///
  /// In en, this message translates to:
  /// **'{name}: pay {amount}'**
  String gamiyaDue(String amount, String name);

  /// No description provided for @gamiyaCollect.
  ///
  /// In en, this message translates to:
  /// **'{name}: collect {amount}'**
  String gamiyaCollect(String amount, String name);

  /// No description provided for @purifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Give away {amount} of doubtful income'**
  String purifyTitle(String amount);

  /// No description provided for @purifyBody.
  ///
  /// In en, this message translates to:
  /// **'This marks the income as purified and records {amount} under charity.'**
  String purifyBody(String amount);

  /// No description provided for @purifyAction.
  ///
  /// In en, this message translates to:
  /// **'I gave it away'**
  String get purifyAction;

  /// No description provided for @purifyNote.
  ///
  /// In en, this message translates to:
  /// **'Purifying doubtful income'**
  String get purifyNote;

  /// No description provided for @purifyDone.
  ///
  /// In en, this message translates to:
  /// **'Recorded as given away'**
  String get purifyDone;

  /// No description provided for @zakatSoon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Zakat is due today} one{Zakat is due tomorrow} other{Zakat is due in {count} days}}'**
  String zakatSoon(int count);

  /// No description provided for @budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgets;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @gamiyat.
  ///
  /// In en, this message translates to:
  /// **'Gam\'iyas'**
  String get gamiyat;

  /// No description provided for @budgetsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a category to set its monthly limit.'**
  String get budgetsHint;

  /// No description provided for @noLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get noLimit;

  /// No description provided for @budgetFor.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit for {category}'**
  String budgetFor(String category);

  /// No description provided for @budgetZeroHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to remove the limit'**
  String get budgetZeroHint;

  /// No description provided for @ofAmount.
  ///
  /// In en, this message translates to:
  /// **'{part} of {whole}'**
  String ofAmount(String part, String whole);

  /// No description provided for @leftAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String leftAmount(String amount);

  /// No description provided for @overAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String overAmount(String amount);

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @noGoals.
  ///
  /// In en, this message translates to:
  /// **'What are you saving for?'**
  String get noGoals;

  /// No description provided for @noGoalsHint.
  ///
  /// In en, this message translates to:
  /// **'A wedding, a car, Umrah. Set the amount and Sultan works out the monthly share.'**
  String get noGoalsHint;

  /// No description provided for @goalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get goalTarget;

  /// No description provided for @goalDeadline.
  ///
  /// In en, this message translates to:
  /// **'Target date (optional)'**
  String get goalDeadline;

  /// No description provided for @goalPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month to arrive on time'**
  String goalPerMonth(String amount);

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get deposit;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get withdraw;

  /// No description provided for @withdrawTooMuch.
  ///
  /// In en, this message translates to:
  /// **'You only have {amount} in this goal'**
  String withdrawTooMuch(String amount);

  /// No description provided for @deleteGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Its deposits are deleted too, and the money counts as available again.'**
  String get deleteGoalBody;

  /// No description provided for @deleteGamiyaBody.
  ///
  /// In en, this message translates to:
  /// **'All its recorded payments are deleted too.'**
  String get deleteGamiyaBody;

  /// No description provided for @newGamiya.
  ///
  /// In en, this message translates to:
  /// **'New gam\'iya'**
  String get newGamiya;

  /// No description provided for @noGamiyat.
  ///
  /// In en, this message translates to:
  /// **'Track your gam\'iya'**
  String get noGamiyat;

  /// No description provided for @noGamiyatHint.
  ///
  /// In en, this message translates to:
  /// **'Add your share, the number of members and your turn. Sultan reminds you when to pay and when to collect.'**
  String get noGamiyatHint;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Monthly share'**
  String get share;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @myTurn.
  ///
  /// In en, this message translates to:
  /// **'My turn'**
  String get myTurn;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'First payment'**
  String get startDate;

  /// No description provided for @turnRange.
  ///
  /// In en, this message translates to:
  /// **'Between 1 and the number of members'**
  String get turnRange;

  /// No description provided for @membersRange.
  ///
  /// In en, this message translates to:
  /// **'Between 2 and 60'**
  String get membersRange;

  /// No description provided for @pot.
  ///
  /// In en, this message translates to:
  /// **'You collect'**
  String get pot;

  /// No description provided for @potOn.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date}'**
  String potOn(String amount, String date);

  /// No description provided for @paidRounds.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} paid'**
  String paidRounds(int paid, int total);

  /// No description provided for @nextPayment.
  ///
  /// In en, this message translates to:
  /// **'Next payment {date}'**
  String nextPayment(String date);

  /// No description provided for @overduePayment.
  ///
  /// In en, this message translates to:
  /// **'Payment was due {date}'**
  String overduePayment(String date);

  /// No description provided for @payShare.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get payShare;

  /// No description provided for @collectPot.
  ///
  /// In en, this message translates to:
  /// **'Record payout'**
  String get collectPot;

  /// No description provided for @collected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @savedToGoal.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}'**
  String savedToGoal(String name);

  /// No description provided for @zakatDue.
  ///
  /// In en, this message translates to:
  /// **'Zakat due'**
  String get zakatDue;

  /// No description provided for @zakatDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String zakatDueOn(String date);

  /// No description provided for @belowNisab.
  ///
  /// In en, this message translates to:
  /// **'Below nisab, no zakat due'**
  String get belowNisab;

  /// No description provided for @belowNisabBy.
  ///
  /// In en, this message translates to:
  /// **'{amount} short of the nisab'**
  String belowNisabBy(String amount);

  /// No description provided for @zakatableWealth.
  ///
  /// In en, this message translates to:
  /// **'Zakatable wealth'**
  String get zakatableWealth;

  /// No description provided for @nisab.
  ///
  /// In en, this message translates to:
  /// **'Nisab'**
  String get nisab;

  /// No description provided for @nisabGold.
  ///
  /// In en, this message translates to:
  /// **'85 g gold'**
  String get nisabGold;

  /// No description provided for @nisabSilver.
  ///
  /// In en, this message translates to:
  /// **'595 g silver'**
  String get nisabSilver;

  /// No description provided for @nisabBasis.
  ///
  /// In en, this message translates to:
  /// **'Nisab measured by'**
  String get nisabBasis;

  /// No description provided for @hawl.
  ///
  /// In en, this message translates to:
  /// **'Lunar year (hawl)'**
  String get hawl;

  /// No description provided for @hawlStart.
  ///
  /// In en, this message translates to:
  /// **'When did your wealth first reach the nisab?'**
  String get hawlStart;

  /// No description provided for @hawlPick.
  ///
  /// In en, this message translates to:
  /// **'Choose the date'**
  String get hawlPick;

  /// No description provided for @hawlLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Your lunar year is complete today} one{1 day left in your lunar year} other{{count} days left in your lunar year}}'**
  String hawlLeft(int count);

  /// No description provided for @yourWealth.
  ///
  /// In en, this message translates to:
  /// **'What you own'**
  String get yourWealth;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank balance'**
  String get cash;

  /// No description provided for @goldKarat.
  ///
  /// In en, this message translates to:
  /// **'Gold {karat}k'**
  String goldKarat(int karat);

  /// No description provided for @silver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get silver;

  /// No description provided for @grams.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get grams;

  /// No description provided for @tradeGoods.
  ///
  /// In en, this message translates to:
  /// **'Goods for sale'**
  String get tradeGoods;

  /// No description provided for @owedToMe.
  ///
  /// In en, this message translates to:
  /// **'Money owed to you'**
  String get owedToMe;

  /// No description provided for @owedHint.
  ///
  /// In en, this message translates to:
  /// **'Only what you expect to get back'**
  String get owedHint;

  /// No description provided for @debtsDue.
  ///
  /// In en, this message translates to:
  /// **'Debts due now'**
  String get debtsDue;

  /// No description provided for @fillFromRecords.
  ///
  /// In en, this message translates to:
  /// **'Fill from my records'**
  String get fillFromRecords;

  /// No description provided for @filledFromRecords.
  ///
  /// In en, this message translates to:
  /// **'Cash, gold and gam\'iya money filled from your records'**
  String get filledFromRecords;

  /// No description provided for @metalPrices.
  ///
  /// In en, this message translates to:
  /// **'Metal prices'**
  String get metalPrices;

  /// No description provided for @goldPrice24.
  ///
  /// In en, this message translates to:
  /// **'Gold 24k, per gram'**
  String get goldPrice24;

  /// No description provided for @silverPrice.
  ///
  /// In en, this message translates to:
  /// **'Silver, per gram'**
  String get silverPrice;

  /// No description provided for @updatePrices.
  ///
  /// In en, this message translates to:
  /// **'Update prices'**
  String get updatePrices;

  /// No description provided for @pricesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String pricesUpdated(String date);

  /// No description provided for @pricesManual.
  ///
  /// In en, this message translates to:
  /// **'Entered by you'**
  String get pricesManual;

  /// No description provided for @pricesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get prices. Check your connection, or type them in.'**
  String get pricesFailed;

  /// No description provided for @pricesNeeded.
  ///
  /// In en, this message translates to:
  /// **'Add metal prices to work out the nisab'**
  String get pricesNeeded;

  /// No description provided for @pricesNote.
  ///
  /// In en, this message translates to:
  /// **'World spot price, without local markup or workmanship.'**
  String get pricesNote;

  /// No description provided for @recordZakat.
  ///
  /// In en, this message translates to:
  /// **'Record as paid'**
  String get recordZakat;

  /// No description provided for @zakatRecorded.
  ///
  /// In en, this message translates to:
  /// **'Zakat recorded under charity'**
  String get zakatRecorded;

  /// No description provided for @zakatNote.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get zakatNote;

  /// No description provided for @zakatDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Schools of law differ on worn jewellery, on deducting debts, and on gold or silver nisab. Ask a scholar you trust about your case.'**
  String get zakatDisclaimer;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @reportsHint.
  ///
  /// In en, this message translates to:
  /// **'Where your money went, month by month'**
  String get reportsHint;

  /// No description provided for @whereItWent.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get whereItWent;

  /// No description provided for @sixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last six months'**
  String get sixMonths;

  /// No description provided for @noSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending recorded this month'**
  String get noSpending;

  /// No description provided for @kept.
  ///
  /// In en, this message translates to:
  /// **'Left over'**
  String get kept;

  /// No description provided for @learn.
  ///
  /// In en, this message translates to:
  /// **'Halal guide'**
  String get learn;

  /// No description provided for @learnHint.
  ///
  /// In en, this message translates to:
  /// **'What to avoid, and ways to earn'**
  String get learnHint;

  /// No description provided for @learnMoney.
  ///
  /// In en, this message translates to:
  /// **'Where to put it'**
  String get learnMoney;

  /// No description provided for @learnEarn.
  ///
  /// In en, this message translates to:
  /// **'Ways to earn'**
  String get learnEarn;

  /// No description provided for @verdictOk.
  ///
  /// In en, this message translates to:
  /// **'Permitted'**
  String get verdictOk;

  /// No description provided for @verdictConditions.
  ///
  /// In en, this message translates to:
  /// **'With conditions'**
  String get verdictConditions;

  /// No description provided for @verdictDisputed.
  ///
  /// In en, this message translates to:
  /// **'Scholars differ'**
  String get verdictDisputed;

  /// No description provided for @verdictAvoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get verdictAvoid;

  /// No description provided for @learnDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'A general introduction, not a fatwa or investment advice.'**
  String get learnDisclaimer;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source: {name}'**
  String source(String name);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyNote.
  ///
  /// In en, this message translates to:
  /// **'Changes the symbol only. Amounts are not converted.'**
  String get currencyNote;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export to CSV'**
  String get exportCsv;

  /// No description provided for @exportHint.
  ///
  /// In en, this message translates to:
  /// **'All your entries, for Excel or Google Sheets'**
  String get exportHint;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be shared'**
  String get exportFailed;

  /// No description provided for @eraseAll.
  ///
  /// In en, this message translates to:
  /// **'Erase all data'**
  String get eraseAll;

  /// No description provided for @eraseBody.
  ///
  /// In en, this message translates to:
  /// **'Every entry, budget, goal and gam\'iya on this device is deleted. This cannot be undone.'**
  String get eraseBody;

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get erase;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Without an account, your data stays on this device.'**
  String get privacyNote;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up your data and use it on any device'**
  String get accountHint;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordRule;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @needAccount.
  ///
  /// In en, this message translates to:
  /// **'I need an account'**
  String get needAccount;

  /// No description provided for @continueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueGoogle;

  /// No description provided for @forgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgot;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account, a reset link is on its way.'**
  String resetSent(String email);

  /// No description provided for @authWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get authWrong;

  /// No description provided for @authInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in instead.'**
  String get authInUse;

  /// No description provided for @authWeak.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password'**
  String get authWeak;

  /// No description provided for @authOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get authOffline;

  /// No description provided for @authMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get authMany;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again.'**
  String get authFailed;

  /// No description provided for @syncedAs.
  ///
  /// In en, this message translates to:
  /// **'Backed up to {email}'**
  String syncedAs(String email);

  /// No description provided for @demoNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'The sample data will not be added to your account.'**
  String get demoNotUploaded;

  /// No description provided for @guestUploaded.
  ///
  /// In en, this message translates to:
  /// **'What you have recorded so far is added to your account.'**
  String get guestUploaded;

  /// No description provided for @unsyncedTitle.
  ///
  /// In en, this message translates to:
  /// **'Some changes are not backed up yet'**
  String get unsyncedTitle;

  /// No description provided for @unsyncedBody.
  ///
  /// In en, this message translates to:
  /// **'You are offline. If you sign out now, those changes are lost.'**
  String get unsyncedBody;

  /// No description provided for @signOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway'**
  String get signOutAnyway;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your records, posts and comments are deleted for good.'**
  String get deleteAccountBody;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'A change could not be backed up and was undone'**
  String get syncFailed;

  /// No description provided for @cloudOff.
  ///
  /// In en, this message translates to:
  /// **'Not switched on yet'**
  String get cloudOff;

  /// No description provided for @cloudOffHint.
  ///
  /// In en, this message translates to:
  /// **'This part needs a Sultan account and will work once accounts open. Everything else runs on your device.'**
  String get cloudOffHint;

  /// No description provided for @signInFirst.
  ///
  /// In en, this message translates to:
  /// **'Sign in first'**
  String get signInFirst;

  /// No description provided for @verifyFirst.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email to post'**
  String get verifyFirst;

  /// No description provided for @verifyHint.
  ///
  /// In en, this message translates to:
  /// **'Open the link we sent to {email}, then come back here.'**
  String verifyHint(String email);

  /// No description provided for @verifyDone.
  ///
  /// In en, this message translates to:
  /// **'I confirmed it'**
  String get verifyDone;

  /// No description provided for @verifyResend.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get verifyResend;

  /// No description provided for @verifySent.
  ///
  /// In en, this message translates to:
  /// **'Link sent'**
  String get verifySent;

  /// No description provided for @verifyNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed yet'**
  String get verifyNotYet;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @communityHint.
  ///
  /// In en, this message translates to:
  /// **'Tips and questions from people saving like you'**
  String get communityHint;

  /// No description provided for @topicTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get topicTip;

  /// No description provided for @topicQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get topicQuestion;

  /// No description provided for @topicSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get topicSuccess;

  /// No description provided for @noPosts.
  ///
  /// In en, this message translates to:
  /// **'No posts here yet'**
  String get noPosts;

  /// No description provided for @noPostsHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question or share what worked for you.'**
  String get noPostsHint;

  /// No description provided for @newPost.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get newPost;

  /// No description provided for @postHint.
  ///
  /// In en, this message translates to:
  /// **'What would help someone else?'**
  String get postHint;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @postEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write something first'**
  String get postEmpty;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get addComment;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @noComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get noComments;

  /// No description provided for @likeAction.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get likeAction;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reported.
  ///
  /// In en, this message translates to:
  /// **'Thanks. The post is hidden and will be reviewed.'**
  String get reported;

  /// No description provided for @hidePerson.
  ///
  /// In en, this message translates to:
  /// **'Hide {name}\'s posts'**
  String hidePerson(String name);

  /// No description provided for @personHidden.
  ///
  /// In en, this message translates to:
  /// **'You will not see posts from {name}'**
  String personHidden(String name);

  /// No description provided for @deletePostTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get deletePostTitle;

  /// No description provided for @deletePostBody.
  ///
  /// In en, this message translates to:
  /// **'Its comments and likes are deleted too.'**
  String get deletePostBody;

  /// No description provided for @anonymous.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get anonymous;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreActions;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String hoursAgo(int count);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @advisor.
  ///
  /// In en, this message translates to:
  /// **'Sultan\'s advisor'**
  String get advisor;

  /// No description provided for @advisorHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about saving, budgeting and halal choices'**
  String get advisorHint;

  /// No description provided for @advisorShare.
  ///
  /// In en, this message translates to:
  /// **'Share this month\'s totals'**
  String get advisorShare;

  /// No description provided for @advisorShareHint.
  ///
  /// In en, this message translates to:
  /// **'Only totals by category are sent to Google\'s Gemini, never your notes or name.'**
  String get advisorShareHint;

  /// No description provided for @advisorAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get advisorAsk;

  /// No description provided for @advisorError.
  ///
  /// In en, this message translates to:
  /// **'No answer arrived. Try again.'**
  String get advisorError;

  /// No description provided for @advisorNote.
  ///
  /// In en, this message translates to:
  /// **'AI can be wrong. Check rulings with a scholar and big decisions with a professional.'**
  String get advisorNote;

  /// No description provided for @advisorQ1.
  ///
  /// In en, this message translates to:
  /// **'Where can I cut spending this month?'**
  String get advisorQ1;

  /// No description provided for @advisorQ2.
  ///
  /// In en, this message translates to:
  /// **'How do I build an emergency fund?'**
  String get advisorQ2;

  /// No description provided for @advisorQ3.
  ///
  /// In en, this message translates to:
  /// **'What should I do with a gam\'iya payout?'**
  String get advisorQ3;

  /// No description provided for @investments.
  ///
  /// In en, this message translates to:
  /// **'Gold and investments'**
  String get investments;

  /// No description provided for @investmentsHint.
  ///
  /// In en, this message translates to:
  /// **'What you own and what it is worth today'**
  String get investmentsHint;

  /// No description provided for @totalWorth.
  ///
  /// In en, this message translates to:
  /// **'Worth today'**
  String get totalWorth;

  /// No description provided for @paidFor.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String paidFor(String amount);

  /// No description provided for @gain.
  ///
  /// In en, this message translates to:
  /// **'Up {amount} ({percent}%)'**
  String gain(String amount, String percent);

  /// No description provided for @loss.
  ///
  /// In en, this message translates to:
  /// **'Down {amount} ({percent}%)'**
  String loss(String amount, String percent);

  /// No description provided for @newHolding.
  ///
  /// In en, this message translates to:
  /// **'Add investment'**
  String get newHolding;

  /// No description provided for @editHolding.
  ///
  /// In en, this message translates to:
  /// **'Edit investment'**
  String get editHolding;

  /// No description provided for @noHoldings.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get noHoldings;

  /// No description provided for @noHoldingsHint.
  ///
  /// In en, this message translates to:
  /// **'Add your gold, shares or sukuk. Gold follows the live price.'**
  String get noHoldingsHint;

  /// No description provided for @kindGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get kindGold;

  /// No description provided for @kindSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get kindSilver;

  /// No description provided for @kindShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get kindShares;

  /// No description provided for @kindSukuk.
  ///
  /// In en, this message translates to:
  /// **'Sukuk'**
  String get kindSukuk;

  /// No description provided for @kindRealEstate.
  ///
  /// In en, this message translates to:
  /// **'Property'**
  String get kindRealEstate;

  /// No description provided for @kindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get kindOther;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @karatLabel.
  ///
  /// In en, this message translates to:
  /// **'Karat {karat}'**
  String karatLabel(int karat);

  /// No description provided for @costPaid.
  ///
  /// In en, this message translates to:
  /// **'What you paid'**
  String get costPaid;

  /// No description provided for @worthNow.
  ///
  /// In en, this message translates to:
  /// **'Worth now'**
  String get worthNow;

  /// No description provided for @priceMissing.
  ///
  /// In en, this message translates to:
  /// **'Update prices to see its value'**
  String get priceMissing;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City for prayer times'**
  String get city;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'{prayer} {time}'**
  String nextPrayer(String prayer, String time);

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @goalOutOf.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String goalOutOf(String amount);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Be the sultan of your money'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Know what you can spend today, pay your gam\'iya on time, and work out your zakat.'**
  String get welcomeBody;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get yourName;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @startDemo.
  ///
  /// In en, this message translates to:
  /// **'Look around with sample data'**
  String get startDemo;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catFood;

  /// No description provided for @catHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catHome;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get catBills;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get catEducation;

  /// No description provided for @catFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get catFamily;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catOutings.
  ///
  /// In en, this message translates to:
  /// **'Outings'**
  String get catOutings;

  /// No description provided for @catCharity.
  ///
  /// In en, this message translates to:
  /// **'Charity'**
  String get catCharity;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// No description provided for @catFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get catFreelance;

  /// No description provided for @catBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get catBusiness;

  /// No description provided for @catGift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get catGift;

  /// No description provided for @catGoal.
  ///
  /// In en, this message translates to:
  /// **'Savings goal'**
  String get catGoal;

  /// No description provided for @catGamiya.
  ///
  /// In en, this message translates to:
  /// **'Gam\'iya'**
  String get catGamiya;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn: no. {turn}'**
  String yourTurn(int turn);

  /// No description provided for @repeatEntry.
  ///
  /// In en, this message translates to:
  /// **'Repeat a recent one'**
  String get repeatEntry;

  /// No description provided for @goalIdeas.
  ///
  /// In en, this message translates to:
  /// **'Coming seasons'**
  String get goalIdeas;

  /// No description provided for @seasonRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get seasonRamadan;

  /// No description provided for @seasonFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get seasonFitr;

  /// No description provided for @seasonAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha sacrifice'**
  String get seasonAdha;

  /// No description provided for @addToWealth.
  ///
  /// In en, this message translates to:
  /// **'Do you own any of these?'**
  String get addToWealth;

  /// No description provided for @whatIf.
  ///
  /// In en, this message translates to:
  /// **'What if I buy something?'**
  String get whatIf;

  /// No description provided for @whatIfPrice.
  ///
  /// In en, this message translates to:
  /// **'What does it cost?'**
  String get whatIfPrice;

  /// No description provided for @whatIfLeft.
  ///
  /// In en, this message translates to:
  /// **'Left for today'**
  String get whatIfLeft;

  /// No description provided for @whatIfOver.
  ///
  /// In en, this message translates to:
  /// **'Over today\'s limit by'**
  String get whatIfOver;

  /// No description provided for @whatIfStart.
  ///
  /// In en, this message translates to:
  /// **'Enter a price to see what it does to your day and month.'**
  String get whatIfStart;

  /// No description provided for @whatIfFits.
  ///
  /// In en, this message translates to:
  /// **'It fits today. The rest of the month stays the same.'**
  String get whatIfFits;

  /// No description provided for @whatIfDaily.
  ///
  /// In en, this message translates to:
  /// **'From tomorrow you would have {after} a day instead of {before}.'**
  String whatIfDaily(String after, String before);

  /// No description provided for @whatIfLastDay.
  ///
  /// In en, this message translates to:
  /// **'You would have {amount} left on the last day of the month.'**
  String whatIfLastDay(String amount);

  /// No description provided for @whatIfShort.
  ///
  /// In en, this message translates to:
  /// **'This month\'s money won\'t cover it. You would be {amount} short.'**
  String whatIfShort(String amount);

  /// No description provided for @whatIfGoal.
  ///
  /// In en, this message translates to:
  /// **'Put it in “{goal}” and you reach {after}% instead of {before}%.'**
  String whatIfGoal(String goal, int after, int before);

  /// No description provided for @whatIfRecord.
  ///
  /// In en, this message translates to:
  /// **'I bought it, record it'**
  String get whatIfRecord;

  /// No description provided for @sadaqah.
  ///
  /// In en, this message translates to:
  /// **'Sadaqah'**
  String get sadaqah;

  /// No description provided for @sadaqahHint.
  ///
  /// In en, this message translates to:
  /// **'What you gave, for your eyes only'**
  String get sadaqahHint;

  /// No description provided for @sadaqahMonth.
  ///
  /// In en, this message translates to:
  /// **'Given this month'**
  String get sadaqahMonth;

  /// No description provided for @sadaqahYear.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months: {amount}'**
  String sadaqahYear(String amount);

  /// No description provided for @sadaqahAdd.
  ///
  /// In en, this message translates to:
  /// **'Record sadaqah'**
  String get sadaqahAdd;

  /// No description provided for @sadaqahMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get sadaqahMonths;

  /// No description provided for @sadaqahNote.
  ///
  /// In en, this message translates to:
  /// **'Zakat and purified income are not counted here, because they are not voluntary.'**
  String get sadaqahNote;

  /// No description provided for @sadaqahEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sadaqah recorded yet'**
  String get sadaqahEmpty;

  /// No description provided for @recap.
  ///
  /// In en, this message translates to:
  /// **'Month recap'**
  String get recap;

  /// No description provided for @recapHint.
  ///
  /// In en, this message translates to:
  /// **'A picture to share, with no amounts'**
  String get recapHint;

  /// No description provided for @recapDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{of 1 day within limit} other{of {count} days within limit}}'**
  String recapDays(int count);

  /// No description provided for @recapSaved.
  ///
  /// In en, this message translates to:
  /// **'Income set aside'**
  String get recapSaved;

  /// No description provided for @recapTop.
  ///
  /// In en, this message translates to:
  /// **'Top spending: {category}'**
  String recapTop(String category);

  /// No description provided for @recapGoal.
  ///
  /// In en, this message translates to:
  /// **'Closest goal is at'**
  String get recapGoal;

  /// No description provided for @recapPrivate.
  ///
  /// In en, this message translates to:
  /// **'The picture holds only percentages and days. No amounts, goal names or sadaqah.'**
  String get recapPrivate;

  /// No description provided for @recapNeedsIncome.
  ///
  /// In en, this message translates to:
  /// **'Record this month\'s income first to see its recap.'**
  String get recapNeedsIncome;

  /// No description provided for @recapShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get recapShare;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Sharing failed. Try again.'**
  String get shareFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
