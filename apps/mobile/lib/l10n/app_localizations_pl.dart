// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Bida';

  @override
  String get envelopes => 'Koperty';

  @override
  String get spent => 'Wydano';

  @override
  String get saveChanges => 'Zapisz zmiany';

  @override
  String get noEnvelopesForExpense =>
      'Nie masz jeszcze żadnych kopert. Dodaj kopertę, zanim zapiszesz wydatek.';

  @override
  String get envelope => 'Koperta';

  @override
  String get amount => 'Kwota';

  @override
  String get enterAmount => 'Wpisz kwotę większą niż 0 zł.';

  @override
  String get date => 'Data';

  @override
  String get saveExpense => 'Zapisz wydatek';

  @override
  String get editExpense => 'Edytuj wydatek';

  @override
  String get name => 'Nazwa';

  @override
  String get save => 'Zapisz';

  @override
  String get delete => 'Usuń';

  @override
  String get deleteExpense => 'Usuń wydatek';

  @override
  String deleteExpenseConfirm(String amount) {
    return 'Usunąć ten wydatek na $amount?';
  }

  @override
  String get cancel => 'Anuluj';

  @override
  String get settings => 'Ustawienia';

  @override
  String get security => 'Bezpieczeństwo';

  @override
  String get appLock => 'Blokada aplikacji (PIN)';

  @override
  String get appLockSubtitle => 'Wymagaj PIN-u do otwarcia aplikacji';

  @override
  String get changePin => 'Zmień PIN';

  @override
  String get biometricUnlock => 'Odblokuj biometrią';

  @override
  String get setPin => 'Ustaw PIN';

  @override
  String get enterPin => 'Wprowadź PIN';

  @override
  String get confirmPin => 'Potwierdź PIN';

  @override
  String get pinTooShort => 'PIN ma 6 cyfr';

  @override
  String get pinsDontMatch => 'PIN-y nie są zgodne';

  @override
  String get wrongPin => 'Nieprawidłowy PIN.';

  @override
  String get unlock => 'Odblokuj';

  @override
  String get unlockTitle => 'Wpisz PIN';

  @override
  String get useBiometrics => 'Użyj biometrii';

  @override
  String get biometricReason => 'Odblokuj aplikację Bida';

  @override
  String get pinSaved => 'Zapisano PIN';

  @override
  String get lockDisabled => 'Blokada aplikacji wyłączona';

  @override
  String get general => 'Ogólne';

  @override
  String get appearance => 'Wygląd';

  @override
  String get theme => 'Motyw';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeAuto => 'Auto';

  @override
  String get about => 'O aplikacji';

  @override
  String get history => 'Historia';

  @override
  String get newExpense => 'Nowy wydatek';

  @override
  String get dashboard => 'Pulpit';

  @override
  String get errorUnreachable =>
      'Brak połączenia z serwerem. Sprawdź internet i spróbuj ponownie.';

  @override
  String get errorNotFound =>
      'Tych danych już nie ma. Mogły zostać zmienione na innym urządzeniu.';

  @override
  String get errorConflict =>
      'Ta operacja koliduje z danymi, które już istnieją.';

  @override
  String get errorInvalid =>
      'Serwer nie przyjął tych wartości. Sprawdź, co zostało wpisane.';

  @override
  String get errorServer =>
      'Coś poszło nie tak po stronie serwera. Spróbuj ponownie za chwilę.';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get loadFailed => 'Nie udało się wczytać danych';

  @override
  String get errorUnauthorized => 'Sesja wygasła. Zaloguj się ponownie.';

  @override
  String get errorRateLimited =>
      'Za dużo prób. Poczekaj chwilę i spróbuj ponownie.';

  @override
  String get emailAddress => 'Adres e-mail';

  @override
  String get enterValidEmail => 'Podaj poprawny adres e-mail';

  @override
  String get sendCode => 'Wyślij kod';

  @override
  String codeSentTo(String email) {
    return 'Wysłaliśmy kod na $email. Wpisz go poniżej.';
  }

  @override
  String get enterCode => 'Wpisz 6-cyfrowy kod';

  @override
  String get signInAction => 'Zaloguj się';

  @override
  String get useOtherEmail => 'Użyj innego adresu';

  @override
  String get invalidCode => 'Kod jest zły albo wygasł.';

  @override
  String get account => 'Konto';

  @override
  String signedInAs(String email) {
    return 'Zalogowano jako $email';
  }

  @override
  String get signOut => 'Wyloguj';

  @override
  String get signOutConfirm => 'Wylogować z tego urządzenia?';

  @override
  String get signInWithGoogle => 'Kontynuuj z Google';

  @override
  String get googleSignInFailed =>
      'Logowanie przez Google nie udało się. Spróbuj ponownie albo użyj kodu z e-maila.';

  @override
  String get googleSignInNoAccount =>
      'Google nie zwrócił konta, więc nie zalogowano. Spróbuj jeszcze raz albo użyj kodu z e-maila.';

  @override
  String get googleSignInGaveUp =>
      'Logowanie przez Google teraz nie działa. Zaloguj się kodem z e-maila.';

  @override
  String get orSeparator => 'albo';

  @override
  String get manageEnvelopes => 'Zarządzaj kopertami';

  @override
  String get loginHeadline => 'Budżet domowy,\nwspólnie albo solo';

  @override
  String get loginSubtitle =>
      'Wyślemy ci kod na e-mail. Bez hasła do zapamiętania.';

  @override
  String get codeFieldLabel => 'Kod z e-maila';

  @override
  String get codeValidity => 'Kod jest ważny 15 minut. Nie dotarł?';

  @override
  String get resendShort => 'Wyślij ponownie';

  @override
  String get consent =>
      'Bida zapisuje twój adres e-mail, imię i dane budżetu, żeby aplikacja mogła działać. Członkowie twoich gospodarstw widzą twoje imię albo adres i to, co robisz w gospodarstwie. Portfel widzisz tylko ty. Konto razem z danymi usuniesz w Ustawieniach.';

  @override
  String get consentRequired => 'Bez twojej zgody nie możemy cię zalogować.';

  @override
  String get recurringTab => 'Cykliczne';

  @override
  String get addExpenseShort => '+ Wydatek';

  @override
  String get wizardStartTitle => 'Ustawmy twój budżet';

  @override
  String get wizardStartBody =>
      'Kilka krótkich kroków: gospodarstwo, koperty, ile masz kasy i wpłata.';

  @override
  String get wizardStart => 'Zaczynamy';

  @override
  String get descriptionOptional => 'Opis (opcjonalnie)';

  @override
  String get descriptionHint => 'np. Biedronka';

  @override
  String get addRule => 'Dodaj regułę';

  @override
  String get allEnvelopes => 'Wszystkie koperty';

  @override
  String get allPeriods => 'Wszystkie okresy';

  @override
  String get anyAuthor => 'Każdy autor';

  @override
  String get appliedToTodo =>
      'Nie zmieściło się – trafiło do „Do załatwienia”.';

  @override
  String applyAllExpenses(String name) {
    return 'Zastosuj wszystkie w „$name”';
  }

  @override
  String get applyEstimateHint => 'Podaj rzeczywistą kwotę.';

  @override
  String get applyNow => 'Zastosuj teraz';

  @override
  String get archive => 'Archiwizuj';

  @override
  String get archived => 'w archiwum';

  @override
  String byAuthor(String name) {
    return 'Autor: $name';
  }

  @override
  String get carryIn => 'Niewydane z poprzedniego okresu';

  @override
  String get changeLog => 'Log zmian';

  @override
  String get chooseHousehold => 'Wybierz gospodarstwo';

  @override
  String get closedCarried => 'Przeszło do następnego okresu';

  @override
  String get closedCarriedHint =>
      'Te pieniądze są teraz w bieżącym okresie, wspólne dla wszystkich.';

  @override
  String get closedNothingCarried => 'Tym razem nic nie przeszło dalej.';

  @override
  String get closedOk => 'Dalej';

  @override
  String get closedPeriod => 'Zamknięty';

  @override
  String get closedPutIn => 'Wpłacono';

  @override
  String get closedSpent => 'Wydano';

  @override
  String closedTitle(String name) {
    return 'Okres zamknięty: $name';
  }

  @override
  String comparedToPrevious(String delta) {
    return 'vs poprzedni: $delta';
  }

  @override
  String get confirm => 'Potwierdź';

  @override
  String correctionBody(String amount) {
    return 'Po tej korekcie portfel zejdzie poniżej zera o $amount. Wycofać brakującą kwotę z gospodarstwa czy zostawić minus do następnego przychodu?';
  }

  @override
  String get correctionKeepMinus => 'Zostaw minus';

  @override
  String get correctionTitle => 'Portfel zejdzie poniżej zera';

  @override
  String correctionWithdrawFrom(String name) {
    return 'Wycofaj z: $name';
  }

  @override
  String get currentPeriod => 'Bieżący';

  @override
  String get currentPeriodEnd => 'Koniec bieżącego okresu';

  @override
  String get currentPeriodEndHint => 'Nie wcześniej niż dziś';

  @override
  String get cycle => 'Okresy';

  @override
  String get cycleHint =>
      'Okres to czas trwania twojego budżetu (np. miesiąc lub 2 tygodnie), w którym rozplanowujesz pieniądze w kopertach i kontrolujesz wydatki.';

  @override
  String cycleEveryWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'co $weeks tygodnia',
      many: 'co $weeks tygodni',
      few: 'co $weeks tygodnie',
      one: 'co tydzień',
    );
    return '$_temp0';
  }

  @override
  String get cycleManual => 'Ręcznie';

  @override
  String get cycleManualHint =>
      'Koniec ustawiasz sam; nowy okres trwa tyle, co poprzedni.';

  @override
  String get cycleMonthly => 'Co miesiąc';

  @override
  String cycleMonthlyFrom(int day) {
    return 'co miesiąc od $day.';
  }

  @override
  String get cycleWeeks => 'Co N tygodni';

  @override
  String dashboardRangeLabel(String from, String to) {
    return 'Gospodarstwa $from – $to';
  }

  @override
  String get dashboardShows => 'Pulpit pokazuje';

  @override
  String get dateAndTime => 'Data i godzina';

  @override
  String get deleteAccount => 'Usuń konto';

  @override
  String get deleteAccountBody =>
      'Portfel, przychody i reguły znikną. Twoje dodatnie udziały zostaną w gospodarstwach jako pieniądze niczyje. Wpisz swój adres e-mail, żeby potwierdzić.';

  @override
  String get deleteHousehold => 'Usuń gospodarstwo';

  @override
  String deleteHouseholdConfirm(String name) {
    return 'Usunąć „$name” razem z kopertami i wydatkami? Dodatnie udziały wrócą do portfeli.';
  }

  @override
  String get deleteHouseholdHint => 'Niemożliwe, dopóki ktoś ma ujemny udział.';

  @override
  String get deleteRule => 'Usuń regułę';

  @override
  String get deleteRuleConfirm => 'To, co reguła już dodała, zostanie.';

  @override
  String get email => 'Adres e-mail';

  @override
  String get envelopeHasExpensesTitle => 'Koperta ma wydatki';

  @override
  String get errAlreadyMember => 'Ta osoba już jest członkiem.';

  @override
  String get errCannotUndo => 'Tej zmiany nie da się już cofnąć.';

  @override
  String get errConfirmationMismatch => 'Adres się nie zgadza.';

  @override
  String get errDateOutsidePeriod =>
      'Data musi należeć do bieżącego okresu i nie być późniejsza niż teraz.';

  @override
  String get errDuplicateEnvelope => 'Koperta o tej nazwie już jest.';

  @override
  String get errEnvelopeHasExpenses =>
      'Koperty z wydatkami nie można usunąć – można ją zarchiwizować; wydatki zostaną w historii.';

  @override
  String get errInvalidPeriodEnd =>
      'Koniec nie może być wcześniejszy niż dziś ani nachodzić na następny okres.';

  @override
  String get errLastEnvelope =>
      'Gospodarstwo musi mieć co najmniej jedną aktywną kopertę.';

  @override
  String get errLastOwner =>
      'Gospodarstwo musi mieć co najmniej jednego właściciela. Najpierw nadaj tę rolę komuś innemu.';

  @override
  String get errMemberFrozen =>
      'Właściciel wstrzymał twoje wydatki w tym gospodarstwie. Odmrozić może cię tylko właściciel.';

  @override
  String errNegativeShare(String list) {
    return 'Najpierw trzeba wyrównać ujemny udział: $list';
  }

  @override
  String get errNextPeriodOpen => 'Następny okres jest już otwarty.';

  @override
  String errNotEnoughMoney(String amount) {
    return 'Za mało pieniędzy. Dostępne: $amount.';
  }

  @override
  String get errPeriodClosed =>
      'Okres jest zamknięty: można zmienić tylko tytuł wydatku.';

  @override
  String get errPeriodNotCurrent => 'Wydawać można tylko z bieżącego okresu.';

  @override
  String get errPlanBelowSpent =>
      'Plan nie może być niższy niż to, co już wydano.';

  @override
  String get errWalletNegative =>
      'Portfel jest na minusie – przelewy są zablokowane do następnego przychodu.';

  @override
  String get estimated => 'szacowany';

  @override
  String get estimatedExpenseRule => 'Kwota szacowana (do potwierdzenia)';

  @override
  String get estimatedIncome => 'Szacowany (do potwierdzenia)';

  @override
  String get estimatedIncomeRule =>
      'Szacowany: wejdzie z kwotą szacowaną w terminie';

  @override
  String get estimatedSpent => 'w tym szacowane';

  @override
  String everyWeeksFrom(int weeks, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'co $weeks tygodnia',
      many: 'co $weeks tygodni',
      few: 'co $weeks tygodnie',
      one: 'co tydzień',
    );
    return '$_temp0 od $day';
  }

  @override
  String get expense => 'Wydatek';

  @override
  String get firstPeriodEnd => 'Koniec pierwszego okresu';

  @override
  String get forAnybody => 'Dla kogokolwiek';

  @override
  String forMember(String name) {
    return 'dla: $name';
  }

  @override
  String get forWhom => 'Dla kogo';

  @override
  String get forWhomNobody => 'Nie podano';

  @override
  String get forWhomShared => 'Wspólne';

  @override
  String get forecast => 'Prognoza do końca okresu';

  @override
  String get forecastBalance => 'Przewidywane saldo';

  @override
  String get forecastRecurring => 'w tym cykliczne';

  @override
  String get forecastSpent => 'Przewidywane wydatki';

  @override
  String freeMoney(String amount) {
    return 'Wolne: $amount';
  }

  @override
  String get freeMoneyLabel => 'Wolne pieniądze';

  @override
  String get freeze => 'Zamroź';

  @override
  String get frequency => 'Jak często';

  @override
  String get frozen => 'zamrożony';

  @override
  String get household => 'Gospodarstwo';

  @override
  String get householdSettings => 'Ustawienia gospodarstwa';

  @override
  String householdSpentInRange(String amount) {
    return 'Wydano: $amount';
  }

  @override
  String get householdTab => 'Koperty';

  @override
  String get invitationPending => 'Czeka na odpowiedź';

  @override
  String invitationTo(String name) {
    return 'Zaproszenie do „$name”';
  }

  @override
  String invitedBy(String name) {
    return 'Zaprasza: $name';
  }

  @override
  String leaveBody(String name) {
    return 'Wychodzisz z „$name”. Wycofać swoje udziały do portfela? Jeśli nie, zostaną w gospodarstwie jako pieniądze niczyje.';
  }

  @override
  String get leaveHousehold => 'Wyjdź z gospodarstwa';

  @override
  String get leaveKeepShares => 'Zostaw w gospodarstwie';

  @override
  String get leaveWithdraw => 'Wycofaj do portfela';

  @override
  String leftAmount(String amount) {
    return 'Zostało $amount';
  }

  @override
  String leftInPlan(String name) {
    return 'Zostało w planie „$name”';
  }

  @override
  String get logEmpty => 'Brak zmian w otwartych okresach.';

  @override
  String get monthly => 'Co miesiąc';

  @override
  String monthlyOnDay(int day) {
    return 'co miesiąc, $day.';
  }

  @override
  String get negativeShareHint =>
      'Ujemny udział: ta osoba wydała więcej, niż włożyła.';

  @override
  String get newHousehold => 'Nowe gospodarstwo';

  @override
  String get nextPeriod => 'Następny';

  @override
  String get noExpensesForFilters => 'Brak wydatków dla wybranych filtrów';

  @override
  String get noExpensesInPeriod => 'Brak wydatków w tym okresie';

  @override
  String get nobodysMoney => 'Pieniądze niczyje';

  @override
  String get openNextPeriod => 'Otwórz następny okres';

  @override
  String get periods => 'Okresy';

  @override
  String get piggyBalance => 'Saldo skarbonki';

  @override
  String planOf(String name) {
    return 'Plan: $name';
  }

  @override
  String planRaised(String amount) {
    return 'Plan koperty podniósł się o $amount z wolnych pieniędzy.';
  }

  @override
  String planRecurringPart(String amount) {
    return 'W tym z wydatków cyklicznych: $amount';
  }

  @override
  String get plansExceedBalance => 'Plan przekracza saldo gospodarstwa';

  @override
  String get plansTotal => 'Suma planów';

  @override
  String get rangeCustom => 'Dowolny zakres dat';

  @override
  String get rangeMonth => 'Bieżący miesiąc';

  @override
  String get rangePeriod => 'Okres wybranego gospodarstwa';

  @override
  String recurringInPlan(String amount) {
    return 'cykliczne $amount';
  }

  @override
  String get recurringIntro =>
      'Wykonują się same przy otwarciu aplikacji: najpierw przychody, potem przelewy, potem wydatki.';

  @override
  String returnedFrom(String name) {
    return 'Zwrot udziału: $name';
  }

  @override
  String get revoke => 'Odwołaj';

  @override
  String roleConfirm(String name) {
    return 'Zmienić rolę osoby $name?';
  }

  @override
  String get ruleExpense => 'Wydatek';

  @override
  String get ruleIncome => 'Przychód';

  @override
  String get ruleTransfer => 'Przelew';

  @override
  String get rulesExpenses => 'Wydatki cykliczne';

  @override
  String get rulesIncomes => 'Przychody do portfela';

  @override
  String get rulesTransfers => 'Przelewy do gospodarstw';

  @override
  String shareOf(String amount) {
    return 'udział $amount';
  }

  @override
  String get shares => 'Udziały';

  @override
  String stepBring(String amount) {
    return 'Dołóż $amount z portfela';
  }

  @override
  String stepBringAndRaise(String amount) {
    return 'Dołóż $amount i podnieś plan';
  }

  @override
  String stepNotEnoughBody(String amount) {
    return 'W skarbonce jest tylko $amount.';
  }

  @override
  String get stepNotEnoughTitle => 'Za mało w skarbonce';

  @override
  String stepPlanTooSmallBody(String amount) {
    return 'Brakuje $amount w planie koperty, a w skarbonce nie ma wolnych pieniędzy.';
  }

  @override
  String get stepPlanTooSmallTitle => 'Trzeba podnieść plan';

  @override
  String get stepRaiseOnly => 'Tylko podnieś plan';

  @override
  String stepWalletNegativeBody(String amount) {
    return 'Portfel zejdzie poniżej zera: będzie $amount. Do następnego przychodu nie zrobisz przelewu.';
  }

  @override
  String get stepWalletNegativeConfirm => 'Zatwierdź minus';

  @override
  String get stepWalletNegativeTitle => 'W portfelu brakuje pieniędzy';

  @override
  String get takeOwner => 'Odbierz rolę właściciela';

  @override
  String get thisPeriod => 'Ten okres';

  @override
  String get titleOptional => 'Tytuł (opcjonalnie)';

  @override
  String get toNextPeriod => 'na następny okres';

  @override
  String get toNextPeriodHint =>
      'Do następnego okresu (np. wypłata 28. na kolejny miesiąc)';

  @override
  String get todoAddExpense => 'Dodaj wydatek';

  @override
  String get todoConfirmAmount => 'Potwierdź kwotę';

  @override
  String get todoDismiss => 'Zostaw';

  @override
  String get todoDo => 'Zrób';

  @override
  String todoExpenseEstimate(String what, String amount) {
    return 'Wydatek szacowany „$what”: $amount. Potwierdź rzeczywistą kwotę do końca okresu.';
  }

  @override
  String todoExpenseMissed(String what, String amount) {
    return '„$what” ($amount) wypadł w okresie, który już się zamknął.';
  }

  @override
  String todoExpenseNotFit(String what, String amount) {
    return 'Wydatek cykliczny „$what” ($amount) nie mieści się w planie albo w saldzie.';
  }

  @override
  String todoIncomeEstimate(String what, String amount) {
    return 'Przychód „$what” wszedł z kwotą szacowaną $amount. Skoryguj ją.';
  }

  @override
  String get todoTitle => 'Do załatwienia';

  @override
  String get todoTransfer => 'Przelej';

  @override
  String todoTransferNoMoney(String what, String amount) {
    return 'Przelew cykliczny „$what” ($amount) nie poszedł: w portfelu brakowało pieniędzy.';
  }

  @override
  String get transfer => 'Przelej';

  @override
  String get transferFromWallet => 'Przelew z portfela';

  @override
  String transferHint(String amount) {
    return 'W portfelu: $amount';
  }

  @override
  String transferTo(String name) {
    return 'Przelew: $name';
  }

  @override
  String get transfers => 'Przelewy';

  @override
  String get unarchive => 'Przywróć';

  @override
  String get undo => 'Cofnij';

  @override
  String get unfreeze => 'Odmroź';

  @override
  String get usedUnconfirmed =>
      'Przelew częściowo z niepotwierdzonych przychodów.';

  @override
  String get wallet => 'Portfel';

  @override
  String get walletBalance => 'Saldo portfela';

  @override
  String get walletEmpty => 'Nic tu jeszcze nie ma. Dodaj pierwszy przychód.';

  @override
  String get walletNegativeHint =>
      'Portfel jest na minusie: przelewy wrócą po następnym przychodzie.';

  @override
  String walletUnconfirmed(String amount) {
    return 'w tym niepotwierdzone: $amount';
  }

  @override
  String get walletUnconfirmedLabel => 'w tym niepotwierdzone';

  @override
  String get weekly => 'Co N tygodni';

  @override
  String get withdraw => 'Wycofaj';

  @override
  String withdrawHint(String amount) {
    return 'Możesz wycofać najwyżej $amount.';
  }

  @override
  String withdrawalFrom(String name) {
    return 'Wycofanie: $name';
  }

  @override
  String get withdrawals => 'Wycofania';

  @override
  String get wizardDoneBody =>
      'Wszystko gotowe. Innych osób zaprosisz później w „Członkach”.';

  @override
  String get wizardDoneTitle => 'Gotowe';

  @override
  String get wizardFinish => 'Do pulpitu';

  @override
  String get wizardHouseholdBody =>
      'Gospodarstwo to wspólne miejsce na koperty i okresy – dla ciebie albo kilku osób.';

  @override
  String get wizardHouseholdTitle => 'Twoje gospodarstwo';

  @override
  String wizardStep(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get wizardTitle => 'Na start';

  @override
  String get wizardTransferTitle => 'Wpłać na gospodarstwo:';

  @override
  String get wizardEnvelopesTitle => 'Koperty';

  @override
  String get wizardEnvelopesBody =>
      'Koperty to kategorie wydatków (np. jedzenie, rachunki). Każda ma swój plan na dany okres, pomagający kontrolować, ile pieniędzy możesz na nią przeznaczyć.';

  @override
  String get wizardIncomeTitle => 'Ile masz kasy?';

  @override
  String get wizardIncomeBody =>
      'Wpisz, ile pieniędzy masz teraz do rozdania. Trafią do twojego prywatnego portfela.';

  @override
  String get yourName => 'Twoje imię';

  @override
  String get yourNameHint => 'Widzą je inni członkowie gospodarstw.';

  @override
  String get addEnvelope => 'Dodaj kopertę';

  @override
  String get editEnvelope => 'Edytuj kopertę';

  @override
  String get editIncome => 'Korekta przychodu';

  @override
  String get deleteIncome => 'Usuń przychód';

  @override
  String deleteIncomeConfirm(String amount) {
    return 'Usunąć przychód $amount?';
  }

  @override
  String get editRule => 'Edytuj regułę';

  @override
  String get makeOwner => 'Nadaj rolę właściciela';

  @override
  String get removeMember => 'Usuń z gospodarstwa';

  @override
  String removeMemberConfirm(String name) {
    return 'Usunąć $name? Dodatni udział wróci do portfela tej osoby.';
  }

  @override
  String get roleOwner => 'właściciel';

  @override
  String get roleMember => 'członek';

  @override
  String get invite => 'Zaproś';

  @override
  String get send => 'Wyślij';

  @override
  String get accept => 'Przyjmij';

  @override
  String get decline => 'Odrzuć';

  @override
  String get members => 'Członkowie';

  @override
  String get formerMember => 'były członek';

  @override
  String get later => 'Później';

  @override
  String get next => 'Dalej';

  @override
  String get income => 'Przychód';

  @override
  String get addIncome => 'Dodaj przychód';

  @override
  String get addIncomeShort => '+ Przychód';

  @override
  String get recurringIncomeName => 'Przychód cykliczny';

  @override
  String get recurringIncome => 'Powtarzaj co miesiąc';

  @override
  String recurringIncomeOn(int day) {
    return 'Co miesiąc, $day. dnia';
  }

  @override
  String openNextConfirm(String date) {
    return 'Następny okres zacznie się $date. Plany kopert skopiują się z bieżącego, a przelewać na niego możesz już teraz.';
  }

  @override
  String get previousPeriodTooltip => 'Poprzedni okres';

  @override
  String get nextPeriodTooltip => 'Następny okres';

  @override
  String piggyBalanceShort(String amount) {
    return 'Saldo skarbonki: $amount (wolne + zostało w planach)';
  }

  @override
  String get changePlan => 'Zmień plan';

  @override
  String get appliedDone => 'Zastosowano.';

  @override
  String get appliedNothing =>
      'Nic do zastosowania w tym okresie – następne wystąpienie jest później.';

  @override
  String wholeIncomeOf(String name) {
    return 'Cały przychód „$name”';
  }

  @override
  String get transferHowMuch => 'Ile przelewać';

  @override
  String get fixedAmount => 'Stała kwota';

  @override
  String get wholeIncomeHint =>
      'Za każdym razem, gdy wpłynie ten przychód, cała jego kwota przeleje się do gospodarstwa tego samego dnia. Przychód szacowany przeleje się dopiero wtedy, gdy potwierdzisz prawdziwą kwotę.';

  @override
  String get deleteIncomeRuleConfirm =>
      'To, co reguła już dodała, zostanie. Przelewy, które idą za tym przychodem, też zostaną usunięte.';

  @override
  String get editPlan => 'Edytuj plan';

  @override
  String get savePlan => 'Zapisz plan';

  @override
  String get periodPlan => 'Plan okresu';

  @override
  String planBalanceOf(String amount) {
    return 'Saldo skarbonki: $amount';
  }

  @override
  String spentAmount(String amount) {
    return 'wydano $amount';
  }

  @override
  String freeToPlan(String amount) {
    return '$amount czeka na rozplanowanie.';
  }

  @override
  String get everythingPlanned => 'Wszystkie pieniądze są rozplanowane.';

  @override
  String get tapEnvelopeToSpend => 'Dotknij koperty, aby dodać z niej wydatek.';

  @override
  String wizardEnvelopesChosen(int count) {
    return 'Zaznaczone: $count · dotknij, aby zaznaczyć lub odznaczyć';
  }

  @override
  String expensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wydatku',
      many: '$count wydatków',
      few: '$count wydatki',
      one: '1 wydatek',
      zero: 'brak wydatków',
    );
    return '$_temp0';
  }

  @override
  String get filters => 'Filtry';

  @override
  String filtersActive(int count) {
    return 'Filtry ($count)';
  }

  @override
  String get clearFilters => 'Wyczyść';

  @override
  String get showResults => 'Pokaż';

  @override
  String get author => 'Kto dodał';

  @override
  String get today => 'Dziś';

  @override
  String get yesterday => 'Wczoraj';

  @override
  String get signedInLabel => 'Zalogowano';

  @override
  String get amountInvalid => 'To nie jest kwota. Wpisz np. 1300 albo 1300,50.';

  @override
  String get chooseEnvelope => 'Wybierz kopertę';

  @override
  String get enterName => 'Podaj nazwę';

  @override
  String get back => 'Wstecz';

  @override
  String get add => 'Dodaj';

  @override
  String get customEnvelope => 'Własna koperta';

  @override
  String get customEnvelopeHint => 'np. Oszczędności';

  @override
  String get householdNameTaken => 'Masz już gospodarstwo o tej nazwie';

  @override
  String get wizardStopTitle => 'Przerwać?';

  @override
  String get wizardStopBody =>
      'Nic jeszcze nie zostało zapisane. Gospodarstwo powstanie dopiero po ostatnim kroku.';

  @override
  String get wizardStop => 'Przerwij';

  @override
  String get consentTitle => 'Twoje dane w Bidzie';

  @override
  String get consentAccept => 'Akceptuję';

  @override
  String get codeResent => 'Wysłaliśmy nowy kod. Poprzedni już nie działa.';

  @override
  String get tooManyCodes =>
      'Za dużo kodów w ciągu godziny. Użyj ostatniego albo spróbuj ponownie później.';

  @override
  String get loginLinkUsed =>
      'Ten link został już użyty albo wygasł. Wyślij sobie nowy kod.';

  @override
  String get currentPin => 'Obecny PIN';

  @override
  String get forgotPin => 'Nie pamiętam PIN-u';

  @override
  String get forgotPinBody =>
      'Wylogujemy cię i usuniemy PIN z tego urządzenia. Zalogujesz się ponownie kodem z e-maila.';

  @override
  String get forgotPinAction => 'Wyloguj i usuń PIN';

  @override
  String ruleNext(String day) {
    return 'następny raz: $day';
  }

  @override
  String applyEarly(String name, String day, String amount) {
    return '„$name” przypada $day. Dodać $amount już dziś?';
  }

  @override
  String applyEstimateOn(String day) {
    return 'Termin: $day. Podaj rzeczywistą kwotę.';
  }

  @override
  String appliedCount(int applied) {
    return 'Dodano: $applied.';
  }

  @override
  String appliedCountTodo(int applied, int todo) {
    return 'Dodano: $applied, czeka w „Do załatwienia”: $todo.';
  }

  @override
  String get plannedIncome => 'zaplanowany';

  @override
  String get noExpensesYet => 'W tym gospodarstwie nie ma jeszcze wydatków.';

  @override
  String get closedOnlyTitle =>
      'Ten okres jest zamknięty – możesz zmienić tylko tytuł.';

  @override
  String shareWarning(String amount) {
    return 'Wydasz więcej, niż masz w tej skarbonce: twój udział wyniesie $amount.';
  }

  @override
  String get forWhomHint =>
      'Tylko opis do filtrowania. Nie dzieli kosztu między osoby.';

  @override
  String stepPlanPartlyBody(String short, String free) {
    return 'W planie koperty brakuje $short, a wolnych pieniędzy jest $free.';
  }

  @override
  String broughtAndRaised(String transfer, String raised) {
    return 'Z portfela dołożono $transfer, plan koperty wzrósł o $raised.';
  }

  @override
  String brought(String amount) {
    return 'Z portfela dołożono $amount.';
  }

  @override
  String get remainingPlans => 'Zostało w planach';

  @override
  String get planNoMoney =>
      'Nie ma tu jeszcze pieniędzy. Przelej je z portfela, żeby zacząć planować.';

  @override
  String leftoverHint(String date) {
    return 'To, co zostanie po $date, przejdzie na następny okres jako wspólne pieniądze. Nie wrócą już do portfeli.';
  }

  @override
  String withdrawNobodys(String amount) {
    return 'Pieniędzy niczyich ($amount) nie da się wycofać.';
  }

  @override
  String deleteHouseholdLost(String amount) {
    return 'Pieniądze niczyje ($amount) przepadną.';
  }

  @override
  String get evenOutTitle => 'Najpierw wyrównaj udział';

  @override
  String evenOutBody(String amount) {
    return 'Masz $amount wydane ponad to, co zostało wpłacone. Wpłać tę kwotę z portfela, a potem wyjdziesz z gospodarstwa.';
  }

  @override
  String evenOutAction(String amount) {
    return 'Wpłać $amount';
  }

  @override
  String freezeConfirm(String name) {
    return 'Zamrozić: $name? Ta osoba nie będzie mogła dodawać wydatków. Jeśli jej udział nie jest ujemny, opuści gospodarstwo po swojej najbliższej wpłacie albo z końcem okresu. Wcześniej możesz ją odmrozić.';
  }

  @override
  String get errForbidden => 'Nie masz uprawnień do tej zmiany.';

  @override
  String cycleMovesNext(String from, String to) {
    return 'Następny okres ($from – $to) jest już otwarty. Jego koniec przesunie się do nowego cyklu.';
  }

  @override
  String cycleMovedNext(String from, String to) {
    return 'Następny okres trwa teraz $from – $to.';
  }

  @override
  String get change => 'Zmień';

  @override
  String get deleteEnvelope => 'Usuń kopertę';

  @override
  String deleteEnvelopeConfirm(String name) {
    return 'Usunąć kopertę „$name” razem z planem?';
  }

  @override
  String inviteSent(String email) {
    return 'Zaproszenie wysłane na $email.';
  }

  @override
  String get closedCarriedAlone =>
      'Te pieniądze czekają w bieżącym okresie i nadal są twoje.';

  @override
  String get cycleStart => 'Początek okresu';

  @override
  String get wizardTransferHowMuch => 'Ile?';

  @override
  String topUpTitle(String amount) {
    return 'Dodać brakujące $amount do portfela?';
  }

  @override
  String get topUpBody =>
      'W portfelu jest za mało na tę wpłatę. Dodaj brakującą kwotę, a cała wpłata od razu trafi na gospodarstwo.';

  @override
  String get topUpDeposit => 'Wpłata na gospodarstwo';

  @override
  String topUpAction(String amount) {
    return 'Dodaj $amount i wpłać';
  }

  @override
  String get recurringEmptyIntro =>
      'Ustaw raz to, co się powtarza, a aplikacja sama doda to w swoim dniu. Wybierz, od czego zacząć.';

  @override
  String get rulesIncomesHint =>
      'Np. wypłata 10. dnia miesiąca. Sama wpadnie do portfela.';

  @override
  String get rulesTransfersHint =>
      'Np. co miesiąc stała kwota z portfela na wspólne wydatki.';

  @override
  String get rulesExpensesHint =>
      'Np. czynsz albo abonament. Sam odejmie się od swojej koperty.';

  @override
  String get ruleStart => 'Początek';

  @override
  String get loading => 'Ładowanie…';

  @override
  String get moreActions => 'Więcej akcji';

  @override
  String get offlineTitle => 'Brak połączenia';

  @override
  String get offlineBody => 'Sprawdź internet i spróbuj ponownie.';

  @override
  String overBy(String amount) {
    return 'Ponad o $amount';
  }

  @override
  String get planUsedUp => 'Wykorzystano';

  @override
  String get noPlanYet => 'Bez planu';

  @override
  String spentOfPlan(String spent, String plan) {
    return '$spent z $plan';
  }

  @override
  String get amountTooMuch => 'Maksymalna kwota to 9 999 999,99 zł.';

  @override
  String get amountUnreadable => 'Nie rozpoznano kwoty.';

  @override
  String get keyComma => 'przecinek';

  @override
  String get keyBackspace => 'usuń';

  @override
  String get addHint => 'Przytrzymaj, aby wybrać typ';

  @override
  String get addWhat => 'Co dodać';

  @override
  String get leftToSpend => 'Zostało do wydania';

  @override
  String get overPlansBy => 'Przekroczono plany o';

  @override
  String perDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '≈ $amount dziennie przez $days dnia',
      many: '≈ $amount dziennie przez $days dni',
      few: '≈ $amount dziennie przez $days dni',
      one: '≈ $amount na ostatni dzień',
    );
    return '$_temp0';
  }

  @override
  String daysToEnd(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '1 dzień',
    );
    return 'Do końca okresu: $_temp0';
  }

  @override
  String get details => 'Szczegóły';

  @override
  String get hideAmounts => 'Ukryj kwoty';

  @override
  String get showAmounts => 'Pokaż kwoty';

  @override
  String expenseAdded(String amount) {
    return 'Dodano wydatek · $amount';
  }

  @override
  String get expenseDeleted => 'Usunięto wydatek';

  @override
  String get expenseRestored => 'Przywrócono wydatek';

  @override
  String get changesSaved => 'Zapisano zmiany';

  @override
  String get discardTitle => 'Odrzucić zmiany?';

  @override
  String get discardBody => 'Wprowadzone dane zostaną utracone.';

  @override
  String get discard => 'Odrzuć';

  @override
  String get keepEditing => 'Wróć do edycji';

  @override
  String get addDescription => 'Dodaj opis';

  @override
  String get description => 'Opis';

  @override
  String get time => 'Godzina';

  @override
  String get moreEnvelopes => 'Więcej';

  @override
  String get vibrations => 'Wibracje';

  @override
  String get reduceMotion => 'Ogranicz animacje';

  @override
  String get welcome => 'Witaj w';

  @override
  String get welcomeName => 'Bidzie';

  @override
  String get signUp => 'Zarejestruj się';

  @override
  String get loginTitle => 'Zaloguj się';

  @override
  String get emailHint => 'np. anna@example.com';

  @override
  String get noAccountHint =>
      'Nie masz konta? Założy się samo przy pierwszym logowaniu.';

  @override
  String get codeTitle => 'Wpisz kod';

  @override
  String resendIn(String time) {
    return 'Wyślij ponownie ($time)';
  }

  @override
  String get signingIn => 'Logowanie…';

  @override
  String pinDigits(int count) {
    return 'Wpisano cyfr: $count';
  }

  @override
  String get historyEmptyTitle => 'Brak wydatków';

  @override
  String get historyEmptyBody =>
      'Dodaj pierwszy wydatek, a zobaczysz, na co idą twoje pieniądze.';

  @override
  String get historyNoMatchTitle => 'Brak wyników';

  @override
  String get historyNoMatchBody => 'Zmień albo wyczyść filtry.';

  @override
  String get addExpense => 'Dodaj wydatek';

  @override
  String get walletEmptyTitle => 'Brak przychodów';

  @override
  String get chooseColor => 'Kolor';

  @override
  String get chooseIcon => 'Ikona';

  @override
  String get setByYou => 'Ustal plan';

  @override
  String get pinExactly => 'PIN ma 6 cyfr';

  @override
  String get signOutTitle => 'Wylogować z tego urządzenia?';

  @override
  String get deleteAccountTitle => 'Usunąć konto?';

  @override
  String get deleteHouseholdTitle => 'Usunąć gospodarstwo?';

  @override
  String get deleteRuleTitle => 'Usunąć regułę?';

  @override
  String get deleteIncomeTitle => 'Usunąć przychód?';

  @override
  String get deleteEnvelopeTitle => 'Usunąć kopertę?';

  @override
  String get removeMemberTitle => 'Usunąć z gospodarstwa?';

  @override
  String get leaveTitle => 'Wyjść z gospodarstwa?';

  @override
  String get freezeTitle => 'Zamrozić osobę?';

  @override
  String get changeRoleTitle => 'Zmienić rolę?';

  @override
  String get forgotPinTitle => 'Nie pamiętasz PIN-u?';

  @override
  String get applyEarlyTitle => 'Dodać wcześniej?';

  @override
  String get emptyEnvelope => 'Wybierz';

  @override
  String get actionFailed => 'Nie udało się';

  @override
  String get householdsTitle => 'Gospodarstwa';

  @override
  String get manageShort => 'Zarządzaj';

  @override
  String get deposit => 'Wpłać';

  @override
  String get piggyDetails => 'Szczegóły skarbonki';

  @override
  String get whatNext => 'Więcej';

  @override
  String get noFilters => 'Wyczyść filtry';

  @override
  String ofPlan(String amount) {
    return 'z $amount';
  }

  @override
  String shareOfSpending(String percent) {
    return '$percent% wszystkich wydatków';
  }

  @override
  String get forgotSignOutBody => 'Zalogujesz się ponownie kodem z e-maila.';

  @override
  String get ruleDay => 'Dzień';
}
