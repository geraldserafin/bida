import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/models/models.dart';

EnvelopeFigures figures({required int plan, required int spent}) =>
    EnvelopeFigures(
      envelopeId: 'e1',
      name: 'Jedzenie',
      color: '#F9927B',
      icon: null,
      archived: false,
      planMinor: plan,
      manualMinor: plan,
      recurringMinor: 0,
      spentMinor: spent,
      leftMinor: plan - spent,
      sharePercent: 0,
      previousSpentMinor: null,
    );

Period period(PeriodStatus status) => Period(
  id: 'p1',
  householdId: 'h1',
  startsOn: DateTime(2027, 1, 1),
  endsOn: DateTime(2027, 1, 31),
  status: status,
);

Household household(Role role) => Household(
  id: 'h1',
  name: 'Dom',
  timeZone: 'Europe/Warsaw',
  cycle: const Cycle.monthly(),
  role: role,
  frozen: false,
  memberCount: 2,
  current: period(PeriodStatus.current),
  next: null,
  balanceMinor: 0,
);

Member member({String? name}) => Member(
  userId: 'u1',
  email: 'ania@example.com',
  name: name,
  role: Role.member,
  frozen: false,
  shareMinor: 0,
);

WalletEntry walletEntry(WalletEntryKind kind) => WalletEntry(
  id: 'w1',
  kind: kind,
  amountMinor: 1000,
  onDate: DateTime(2027, 1, 2),
  note: null,
  estimated: false,
  householdName: null,
  ruleId: null,
);

TodoItem todo(TodoKind kind) => TodoItem(
  id: 't1',
  kind: kind,
  householdId: null,
  householdName: null,
  periodId: null,
  refId: null,
  envelopeId: null,
  occurrenceOn: null,
  amountMinor: 0,
  title: null,
);

void main() {
  group('EnvelopeFigures.fraction', () {
    test('is the part of the plan already spent', () {
      expect(figures(plan: 1000, spent: 250).fraction, 0.25);
      expect(figures(plan: 1000, spent: 1000).fraction, 1);
    });

    test('goes above 1 when the envelope is overspent', () {
      expect(figures(plan: 1000, spent: 1500).fraction, 1.5);
    });

    test('without a plan is empty until something is spent', () {
      expect(figures(plan: 0, spent: 0).fraction, 0);
      expect(figures(plan: 0, spent: 500).fraction, 1);
    });

    test('gives back the envelope it describes', () {
      final envelope = figures(plan: 1000, spent: 0).envelope;
      expect(envelope.id, 'e1');
      expect(envelope.name, 'Jedzenie');
      expect(envelope.archived, false);
    });
  });

  group('Member.displayName', () {
    test('is the name when the member has one', () {
      expect(member(name: 'Ania').displayName, 'Ania');
    });

    test('falls back to the e-mail without a name', () {
      expect(member().displayName, 'ania@example.com');
    });
  });

  group('Wallet.negative', () {
    test('only below zero', () {
      expect(
        const Wallet(balanceMinor: -1, unconfirmedMinor: 0).negative,
        true,
      );
      expect(
        const Wallet(balanceMinor: 0, unconfirmedMinor: 0).negative,
        false,
      );
      expect(
        const Wallet(balanceMinor: 100, unconfirmedMinor: 0).negative,
        false,
      );
    });
  });

  group('WalletEntry.isIn', () {
    test('a transfer to a household takes money out of the wallet', () {
      expect(walletEntry(WalletEntryKind.transfer).isIn, false);
    });

    test('everything else brings money in', () {
      for (final kind in [
        WalletEntryKind.income,
        WalletEntryKind.withdrawal,
        WalletEntryKind.giveBack,
      ]) {
        expect(walletEntry(kind).isIn, true, reason: kind.name);
      }
    });
  });

  group('Household and Period', () {
    test('only the owner role owns the household', () {
      expect(household(Role.owner).isOwner, true);
      expect(household(Role.member).isOwner, false);
    });

    test('a period is open until it is closed', () {
      expect(period(PeriodStatus.current).isOpen, true);
      expect(period(PeriodStatus.next).isOpen, true);
      expect(period(PeriodStatus.closed).isOpen, false);
    });

    test('a monthly cycle starts on the 1st by default', () {
      const cycle = Cycle.monthly();
      expect(cycle.kind, CycleKind.monthly);
      expect(cycle.day, 1);
      expect(cycle.weeks, isNull);
    });
  });

  group('Decision.copyWith', () {
    const decision = Decision(raisePlan: true, transferMinor: 5000);

    test('changes only whether the wallet may go below zero', () {
      final changed = decision.copyWith(allowNegativeWallet: true);
      expect(changed.allowNegativeWallet, true);
      expect(changed.raisePlan, true);
      expect(changed.transferMinor, 5000);
    });

    test('keeps everything when nothing is given', () {
      final same = decision.copyWith();
      expect(same.allowNegativeWallet, false);
      expect(same.raisePlan, true);
      expect(same.transferMinor, 5000);
    });
  });

  group('TodoItem.isExpense', () {
    test('is true for the three kinds of waiting expenses', () {
      for (final kind in [
        TodoKind.expenseNotFit,
        TodoKind.expenseMissed,
        TodoKind.expenseEstimate,
      ]) {
        expect(todo(kind).isExpense, true, reason: kind.name);
      }
    });

    test('is false for incomes and transfers', () {
      expect(todo(TodoKind.incomeEstimate).isExpense, false);
      expect(todo(TodoKind.transferNoMoney).isExpense, false);
    });
  });
}
