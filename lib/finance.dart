import 'dart:math' as math;

import 'package:intl/intl.dart';

import 'models.dart';
import 'stamp_duty.dart';

class GovernmentFees {
  const GovernmentFees({
    required this.mortgageRegistration,
    required this.mortgageDischargeRegistration,
    required this.transferRegistration,
  });

  final double mortgageRegistration;
  final double mortgageDischargeRegistration;
  final double transferRegistration;
}

const victoriaGovernmentFees = GovernmentFees(
  mortgageRegistration: 136,
  mortgageDischargeRegistration: 136,
  transferRegistration: 1715,
);

const nswGovernmentFees = GovernmentFees(
  mortgageRegistration: 171,
  mortgageDischargeRegistration: 171,
  transferRegistration: 1716,
);

const qldGovernmentFees = GovernmentFees(
  mortgageRegistration: 238,
  mortgageDischargeRegistration: 238,
  transferRegistration: 230,
);

const waGovernmentFees = GovernmentFees(
  mortgageRegistration: 210,
  mortgageDischargeRegistration: 210,
  transferRegistration: 210,
);

const saGovernmentFees = GovernmentFees(
  mortgageRegistration: 192,
  mortgageDischargeRegistration: 192,
  transferRegistration: 192,
);

const tasGovernmentFees = GovernmentFees(
  mortgageRegistration: 220,
  mortgageDischargeRegistration: 220,
  transferRegistration: 220,
);

const actGovernmentFees = GovernmentFees(
  mortgageRegistration: 224,
  mortgageDischargeRegistration: 224,
  transferRegistration: 224,
);

const ntGovernmentFees = GovernmentFees(
  mortgageRegistration: 200,
  mortgageDischargeRegistration: 200,
  transferRegistration: 200,
);

GovernmentFees getGovernmentFeesByState(StateTerritory state) {
  switch (state) {
    case StateTerritory.victoria:
      return victoriaGovernmentFees;
    case StateTerritory.newSouthWales:
      return nswGovernmentFees;
    case StateTerritory.queensland:
      return qldGovernmentFees;
    case StateTerritory.westernAustralia:
      return waGovernmentFees;
    case StateTerritory.southAustralia:
      return saGovernmentFees;
    case StateTerritory.tasmania:
      return tasGovernmentFees;
    case StateTerritory.australianCapitalTerritory:
      return actGovernmentFees;
    case StateTerritory.northernTerritory:
      return ntGovernmentFees;
  }
}

double toMonthlyRate(double annualRatePercent) {
  return annualRatePercent / 100 / 12;
}

double calculateMonthlyRepayment(
  double loanAmount,
  double annualRatePercent,
  double loanTermYears,
) {
  if (loanAmount <= 0 || loanTermYears <= 0) {
    return 0;
  }

  final monthlyRate = toMonthlyRate(annualRatePercent);
  final months = loanTermYears * 12;
  if (monthlyRate == 0) {
    return loanAmount / months;
  }

  final growthFactor = math.pow(1 + monthlyRate, months).toDouble();
  return (loanAmount * monthlyRate * growthFactor) / (growthFactor - 1);
}

({double upfrontCosts, double availableDeposit, double loanAmount})
calculateDepositAllocation(
  double housePrice,
  double totalSavings,
  double payableStampDuty,
  double extraUpfrontCosts,
  double governmentRegistrationFees,
) {
  final upfrontCosts =
      payableStampDuty + governmentRegistrationFees + extraUpfrontCosts;
  final availableDeposit = math.max(totalSavings - upfrontCosts, 0.0);
  final loanAmount = math.max(housePrice - availableDeposit, 0.0);

  return (
    upfrontCosts: upfrontCosts,
    availableDeposit: availableDeposit,
    loanAmount: loanAmount,
  );
}

({double weekly, double monthly, double annual}) calculateRentalIncome(
  double rentPerRoom,
  double rentedRooms,
) {
  final weeklyRentalIncome =
      math.max(rentPerRoom, 0) * math.max(rentedRooms, 0);
  return (
    weekly: weeklyRentalIncome.toDouble(),
    monthly: (weeklyRentalIncome * 52) / 12,
    annual: weeklyRentalIncome * 52,
  );
}

List<AmortisationMonth> buildAmortisationSchedule({
  required double housePrice,
  required double loanAmount,
  required double annualInterestRatePercent,
  required double loanTermYears,
  required double annualPropertyGrowthPercent,
  required double monthlyRepayment,
  required double monthlyOffsetContribution,
}) {
  final months = math.max((loanTermYears * 12).round(), 0);
  final monthlyRate = toMonthlyRate(annualInterestRatePercent);
  final monthlyGrowthRate = toMonthlyRate(annualPropertyGrowthPercent);
  final schedule = <AmortisationMonth>[];
  var balance = loanAmount;
  var offsetBalance = 0.0;
  var totalPrincipalPaid = 0.0;
  var totalInterestPaid = 0.0;
  var totalInterestSavedByOffset = 0.0;
  var totalOffsetContributions = 0.0;

  for (var month = 0; month <= months; month += 1) {
    if (month == 0) {
      schedule.add(
        _createScheduleRow(
          month: month,
          openingBalance: loanAmount,
          interestPaid: 0,
          interestSavedByOffset: 0,
          principalPaid: 0,
          closingBalance: loanAmount,
          offsetBalance: offsetBalance,
          effectiveInterestBalance: loanAmount,
          totalPrincipalPaid: totalPrincipalPaid,
          totalInterestPaid: totalInterestPaid,
          totalInterestSavedByOffset: totalInterestSavedByOffset,
          totalOffsetContributions: totalOffsetContributions,
          propertyValue: housePrice,
        ),
      );
      continue;
    }

    final openingBalance = balance;
    final offsetContribution = openingBalance > 0
        ? math.max(monthlyOffsetContribution, 0.0)
        : 0.0;
    offsetBalance += offsetContribution;
    totalOffsetContributions += offsetContribution;

    final effectiveInterestBalance = math.max(
      openingBalance - offsetBalance,
      0.0,
    );
    final interestWithoutOffset = openingBalance * monthlyRate;
    final interestPaid = effectiveInterestBalance * monthlyRate;
    final interestSavedByOffset = interestWithoutOffset - interestPaid;
    final principalPaid = math.min(
      math.max(monthlyRepayment - interestPaid, 0.0),
      openingBalance,
    );
    balance = math.max(openingBalance - principalPaid, 0.0);
    totalPrincipalPaid += principalPaid;
    totalInterestPaid += interestPaid;
    totalInterestSavedByOffset += interestSavedByOffset;

    final propertyValue =
        housePrice * math.pow(1 + monthlyGrowthRate, month).toDouble();

    schedule.add(
      _createScheduleRow(
        month: month,
        openingBalance: openingBalance,
        interestPaid: interestPaid,
        interestSavedByOffset: interestSavedByOffset,
        principalPaid: principalPaid,
        closingBalance: balance,
        offsetBalance: offsetBalance,
        effectiveInterestBalance: effectiveInterestBalance,
        totalPrincipalPaid: totalPrincipalPaid,
        totalInterestPaid: totalInterestPaid,
        totalInterestSavedByOffset: totalInterestSavedByOffset,
        totalOffsetContributions: totalOffsetContributions,
        propertyValue: propertyValue,
      ),
    );
  }

  return schedule;
}

AmortisationMonth _createScheduleRow({
  required int month,
  required double openingBalance,
  required double interestPaid,
  required double interestSavedByOffset,
  required double principalPaid,
  required double closingBalance,
  required double offsetBalance,
  required double effectiveInterestBalance,
  required double totalPrincipalPaid,
  required double totalInterestPaid,
  required double totalInterestSavedByOffset,
  required double totalOffsetContributions,
  required double propertyValue,
}) {
  final equityAmount = propertyValue - closingBalance;
  final equityPercentage = propertyValue > 0
      ? (equityAmount / propertyValue) * 100
      : 0.0;
  return AmortisationMonth(
    month: month,
    year: month / 12,
    openingBalance: openingBalance,
    interestPaid: interestPaid,
    interestSavedByOffset: interestSavedByOffset,
    principalPaid: principalPaid,
    closingBalance: closingBalance,
    offsetBalance: offsetBalance,
    effectiveInterestBalance: effectiveInterestBalance,
    totalPrincipalPaid: totalPrincipalPaid,
    totalInterestPaid: totalInterestPaid,
    totalInterestSavedByOffset: totalInterestSavedByOffset,
    totalOffsetContributions: totalOffsetContributions,
    propertyValue: propertyValue,
    equityAmount: equityAmount,
    equityPercentage: equityPercentage,
  );
}

ScenarioCalculation calculateScenario(
  HouseKey houseKey,
  double housePrice,
  AppInputs inputs,
) {
  final stampDuty = calculateStampDutyByState(housePrice, inputs);
  final registrationFees = getGovernmentFeesByState(inputs.stateTerritory);
  final governmentRegistrationFees =
      registrationFees.mortgageRegistration +
      registrationFees.mortgageDischargeRegistration +
      registrationFees.transferRegistration;
  final allocation = calculateDepositAllocation(
    housePrice,
    inputs.totalSavings ?? 0,
    stampDuty.payableDuty,
    inputs.extraUpfrontCosts ?? 0,
    governmentRegistrationFees,
  );
  final annualRate = inputs.annualInterestRatePercent ?? 0;
  final loanTermYears = inputs.loanTermYears ?? 30;
  final monthlyRepayment = calculateMonthlyRepayment(
    allocation.loanAmount,
    annualRate,
    loanTermYears,
  );
  final rentalIncome = calculateRentalIncome(
    houseKey == HouseKey.a
        ? inputs.rentPerRoomA ?? 0
        : inputs.rentPerRoomB ?? 0,
    houseKey == HouseKey.a
        ? inputs.rentedRoomsA ?? 0
        : inputs.rentedRoomsB ?? 0,
  );
  final monthlyOffsetContribution = houseKey == HouseKey.a
      ? inputs.monthlyOffsetContributionA ?? 0
      : inputs.monthlyOffsetContributionB ?? 0;
  final monthlyExpenses = math.max(
    houseKey == HouseKey.a
        ? inputs.monthlyExpensesA ?? 0
        : inputs.monthlyExpensesB ?? 0,
    0.0,
  );
  final schedule = buildAmortisationSchedule(
    housePrice: housePrice,
    loanAmount: allocation.loanAmount,
    annualInterestRatePercent: annualRate,
    loanTermYears: loanTermYears,
    annualPropertyGrowthPercent: inputs.annualPropertyGrowthPercent ?? 0,
    monthlyRepayment: monthlyRepayment,
    monthlyOffsetContribution: monthlyOffsetContribution,
  );
  final lastRow = schedule.last;
  final totalRepayments =
      lastRow.totalPrincipalPaid + lastRow.totalInterestPaid;
  final totalRentalIncome = rentalIncome.annual * loanTermYears;
  final totalOffsetContributions = lastRow.totalOffsetContributions;
  final totalExpenses = monthlyExpenses * loanTermYears * 12;
  final finalOffsetBalance = lastRow.offsetBalance;
  final totalCashInvested =
      allocation.availableDeposit +
      allocation.upfrontCosts +
      totalRepayments +
      totalOffsetContributions +
      totalExpenses;
  final finalEquity = lastRow.equityAmount;
  final projectedNetProfit =
      finalEquity + totalRentalIncome + finalOffsetBalance - totalCashInvested;
  final projectedReturnOnInvestment = totalCashInvested > 0
      ? (projectedNetProfit / totalCashInvested) * 100
      : 0.0;

  return ScenarioCalculation(
    houseKey: houseKey,
    housePrice: housePrice,
    stampDuty: stampDuty,
    mortgageRegistrationFee: registrationFees.mortgageRegistration,
    mortgageDischargeRegistrationFee:
        registrationFees.mortgageDischargeRegistration,
    transferRegistrationFee: registrationFees.transferRegistration,
    governmentFeesTotal: stampDuty.payableDuty + governmentRegistrationFees,
    upfrontCosts: allocation.upfrontCosts,
    availableDeposit: allocation.availableDeposit,
    loanAmount: allocation.loanAmount,
    loanToValueRatio: housePrice > 0
        ? (allocation.loanAmount / housePrice) * 100
        : 0,
    weeklyRentalIncome: rentalIncome.weekly,
    monthlyRentalIncome: rentalIncome.monthly,
    annualRentalIncome: rentalIncome.annual,
    totalRentalIncome: totalRentalIncome,
    monthlyOffsetContribution: monthlyOffsetContribution,
    monthlyExpenses: monthlyExpenses,
    totalOffsetContributions: totalOffsetContributions,
    totalExpenses: totalExpenses,
    finalOffsetBalance: finalOffsetBalance,
    totalInterestSavedByOffset: lastRow.totalInterestSavedByOffset,
    monthlyRepayment: monthlyRepayment,
    monthlyRepaymentAfterRent: monthlyRepayment - rentalIncome.monthly,
    monthlyCashFlowAfterRentAndOffset:
        monthlyRepayment +
        monthlyOffsetContribution +
        monthlyExpenses -
        rentalIncome.monthly,
    totalRepayments: totalRepayments,
    totalInterestPaid: lastRow.totalInterestPaid,
    totalCashInvested: totalCashInvested,
    projectedNetProfit: projectedNetProfit,
    projectedReturnOnInvestment: projectedReturnOnInvestment,
    initialEquityPercentage: schedule.first.equityPercentage,
    finalEquityPercentage: lastRow.equityPercentage,
    warnings: buildScenarioWarnings(
      inputs,
      allocation.upfrontCosts,
      allocation.availableDeposit,
      allocation.loanAmount,
      housePrice,
    ),
    schedule: schedule,
  );
}

(ScenarioCalculation, ScenarioCalculation) calculateComparison(
  AppInputs inputs,
) {
  return (
    calculateScenario(HouseKey.a, inputs.housePriceA ?? 0, inputs),
    calculateScenario(HouseKey.b, inputs.housePriceB ?? 0, inputs),
  );
}

List<String> buildScenarioWarnings(
  AppInputs inputs,
  double upfrontCosts,
  double availableDeposit,
  double loanAmount,
  double housePrice,
) {
  final warnings = <String>[];
  final coverageNote = getStampDutyDataCoverageNote(inputs.stateTerritory);

  if ((inputs.totalSavings ?? 0) < upfrontCosts) {
    warnings.add(
      'Savings are not enough to cover stamp duty and upfront costs.',
    );
  }
  if (availableDeposit <= 0) {
    warnings.add('Deposit after stamp duty is zero.');
  }
  if (loanAmount > housePrice) {
    warnings.add('Loan amount is greater than purchase price.');
  }
  if (inputs.annualInterestRatePercent == null ||
      inputs.annualInterestRatePercent!.isNaN) {
    warnings.add('Interest rate is missing.');
  }
  if (coverageNote != null) {
    warnings.add(coverageNote);
  }

  return warnings;
}

final _audFormatter = NumberFormat.currency(
  locale: 'en_AU',
  symbol: r'$',
  decimalDigits: 0,
);

String aud(double value) => _audFormatter.format(value);

String percent(double value) => '${value.toStringAsFixed(1)}%';

String compactNumber(double value) {
  final abs = value.abs();
  if (abs >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)}m';
  }
  if (abs >= 1000) {
    return '${(value / 1000).round()}k';
  }
  return value.round().toString();
}
