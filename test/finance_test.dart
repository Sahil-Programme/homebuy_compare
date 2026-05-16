import 'package:flutter_app/finance.dart';
import 'package:flutter_app/models.dart';
import 'package:flutter_app/stamp_duty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('zero interest repayment splits principal evenly across term', () {
    expect(calculateMonthlyRepayment(360000, 0, 30), 1000);
  });

  test('victorian first-home buyer concession tapers between limits', () {
    final result = calculateVictoriaStampDuty(630000, const AppInputs());

    expect(result.grossDuty, 32870);
    expect(result.payableDuty, 6574);
    expect(result.concessionAmount, 26296);
  });

  test('default House A scenario allocates settlement costs and deposit', () {
    final scenario = calculateScenario(HouseKey.a, 630000, const AppInputs());

    expect(scenario.upfrontCosts, 10561);
    expect(scenario.governmentFeesTotal, 8561);
    expect(scenario.availableDeposit, 69439);
    expect(scenario.loanAmount, 560561);
    expect(scenario.schedule.length, 361);
  });

  test('monthly expenses increase holding cost and cash invested', () {
    final base = calculateScenario(HouseKey.a, 630000, const AppInputs());
    final withExpenses = calculateScenario(
      HouseKey.a,
      630000,
      const AppInputs(monthlyExpensesA: 500),
    );

    expect(withExpenses.monthlyExpenses, 500);
    expect(withExpenses.totalExpenses, 180000);
    expect(
      withExpenses.monthlyCashFlowAfterRentAndOffset,
      closeTo(base.monthlyCashFlowAfterRentAndOffset + 500, 0.01),
    );
    expect(
      withExpenses.totalCashInvested,
      closeTo(base.totalCashInvested + 180000, 0.01),
    );
    expect(
      withExpenses.projectedReturnOnInvestment,
      lessThan(base.projectedReturnOnInvestment),
    );
  });
}
