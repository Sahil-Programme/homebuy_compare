enum HouseKey {
  a,
  b;

  String get label => this == HouseKey.a ? 'A' : 'B';
  String get title => 'House $label';
}

enum PlannerMode { single, compare }

enum StateTerritory {
  victoria,
  newSouthWales,
  queensland,
  westernAustralia,
  southAustralia,
  tasmania,
  australianCapitalTerritory,
  northernTerritory;

  String get label {
    switch (this) {
      case StateTerritory.victoria:
        return 'Victoria';
      case StateTerritory.newSouthWales:
        return 'New South Wales';
      case StateTerritory.queensland:
        return 'Queensland';
      case StateTerritory.westernAustralia:
        return 'Western Australia';
      case StateTerritory.southAustralia:
        return 'South Australia';
      case StateTerritory.tasmania:
        return 'Tasmania';
      case StateTerritory.australianCapitalTerritory:
        return 'Australian Capital Territory';
      case StateTerritory.northernTerritory:
        return 'Northern Territory';
    }
  }
}

enum PropertyType {
  establishedDwelling,
  newDwelling,
  vacantLand;

  String get label {
    switch (this) {
      case PropertyType.establishedDwelling:
        return 'Established dwelling';
      case PropertyType.newDwelling:
        return 'New dwelling';
      case PropertyType.vacantLand:
        return 'Vacant land';
    }
  }
}

class AppInputs {
  const AppInputs({
    this.stateTerritory = StateTerritory.victoria,
    this.propertyType = PropertyType.establishedDwelling,
    this.housePriceA = 630000,
    this.housePriceB = 685000,
    this.rentPerRoomA = 200,
    this.rentedRoomsA = 2,
    this.rentPerRoomB = 200,
    this.rentedRoomsB = 3,
    this.monthlyOffsetContributionA = 1000,
    this.monthlyOffsetContributionB = 1000,
    this.monthlyExpensesA = 0,
    this.monthlyExpensesB = 0,
    this.annualInterestRatePercent = 4.5,
    this.totalSavings = 80000,
    this.loanTermYears = 30,
    this.isFirstHomeBuyer = true,
    this.isPrincipalPlaceOfResidence = true,
    this.annualPropertyGrowthPercent = 2.5,
    this.extraUpfrontCosts = 2000,
  });

  final StateTerritory stateTerritory;
  final PropertyType propertyType;
  final double? housePriceA;
  final double? housePriceB;
  final double? rentPerRoomA;
  final double? rentedRoomsA;
  final double? rentPerRoomB;
  final double? rentedRoomsB;
  final double? monthlyOffsetContributionA;
  final double? monthlyOffsetContributionB;
  final double? monthlyExpensesA;
  final double? monthlyExpensesB;
  final double? annualInterestRatePercent;
  final double? totalSavings;
  final double? loanTermYears;
  final bool isFirstHomeBuyer;
  final bool isPrincipalPlaceOfResidence;
  final double? annualPropertyGrowthPercent;
  final double? extraUpfrontCosts;

  AppInputs copyWith({
    StateTerritory? stateTerritory,
    PropertyType? propertyType,
    double? housePriceA,
    bool clearHousePriceA = false,
    double? housePriceB,
    bool clearHousePriceB = false,
    double? rentPerRoomA,
    bool clearRentPerRoomA = false,
    double? rentedRoomsA,
    bool clearRentedRoomsA = false,
    double? rentPerRoomB,
    bool clearRentPerRoomB = false,
    double? rentedRoomsB,
    bool clearRentedRoomsB = false,
    double? monthlyOffsetContributionA,
    bool clearMonthlyOffsetContributionA = false,
    double? monthlyOffsetContributionB,
    bool clearMonthlyOffsetContributionB = false,
    double? monthlyExpensesA,
    bool clearMonthlyExpensesA = false,
    double? monthlyExpensesB,
    bool clearMonthlyExpensesB = false,
    double? annualInterestRatePercent,
    bool clearAnnualInterestRatePercent = false,
    double? totalSavings,
    bool clearTotalSavings = false,
    double? loanTermYears,
    bool clearLoanTermYears = false,
    bool? isFirstHomeBuyer,
    bool? isPrincipalPlaceOfResidence,
    double? annualPropertyGrowthPercent,
    bool clearAnnualPropertyGrowthPercent = false,
    double? extraUpfrontCosts,
    bool clearExtraUpfrontCosts = false,
  }) {
    return AppInputs(
      stateTerritory: stateTerritory ?? this.stateTerritory,
      propertyType: propertyType ?? this.propertyType,
      housePriceA: clearHousePriceA ? null : housePriceA ?? this.housePriceA,
      housePriceB: clearHousePriceB ? null : housePriceB ?? this.housePriceB,
      rentPerRoomA: clearRentPerRoomA
          ? null
          : rentPerRoomA ?? this.rentPerRoomA,
      rentedRoomsA: clearRentedRoomsA
          ? null
          : rentedRoomsA ?? this.rentedRoomsA,
      rentPerRoomB: clearRentPerRoomB
          ? null
          : rentPerRoomB ?? this.rentPerRoomB,
      rentedRoomsB: clearRentedRoomsB
          ? null
          : rentedRoomsB ?? this.rentedRoomsB,
      monthlyOffsetContributionA: clearMonthlyOffsetContributionA
          ? null
          : monthlyOffsetContributionA ?? this.monthlyOffsetContributionA,
      monthlyOffsetContributionB: clearMonthlyOffsetContributionB
          ? null
          : monthlyOffsetContributionB ?? this.monthlyOffsetContributionB,
      monthlyExpensesA: clearMonthlyExpensesA
          ? null
          : monthlyExpensesA ?? this.monthlyExpensesA,
      monthlyExpensesB: clearMonthlyExpensesB
          ? null
          : monthlyExpensesB ?? this.monthlyExpensesB,
      annualInterestRatePercent: clearAnnualInterestRatePercent
          ? null
          : annualInterestRatePercent ?? this.annualInterestRatePercent,
      totalSavings: clearTotalSavings
          ? null
          : totalSavings ?? this.totalSavings,
      loanTermYears: clearLoanTermYears
          ? null
          : loanTermYears ?? this.loanTermYears,
      isFirstHomeBuyer: isFirstHomeBuyer ?? this.isFirstHomeBuyer,
      isPrincipalPlaceOfResidence:
          isPrincipalPlaceOfResidence ?? this.isPrincipalPlaceOfResidence,
      annualPropertyGrowthPercent: clearAnnualPropertyGrowthPercent
          ? null
          : annualPropertyGrowthPercent ?? this.annualPropertyGrowthPercent,
      extraUpfrontCosts: clearExtraUpfrontCosts
          ? null
          : extraUpfrontCosts ?? this.extraUpfrontCosts,
    );
  }
}

class StampDutyResult {
  const StampDutyResult({
    required this.grossDuty,
    required this.concessionAmount,
    required this.payableDuty,
  });

  final double grossDuty;
  final double concessionAmount;
  final double payableDuty;
}

class ScenarioCalculation {
  const ScenarioCalculation({
    required this.houseKey,
    required this.housePrice,
    required this.stampDuty,
    required this.mortgageRegistrationFee,
    required this.mortgageDischargeRegistrationFee,
    required this.transferRegistrationFee,
    required this.governmentFeesTotal,
    required this.upfrontCosts,
    required this.availableDeposit,
    required this.loanAmount,
    required this.loanToValueRatio,
    required this.weeklyRentalIncome,
    required this.monthlyRentalIncome,
    required this.annualRentalIncome,
    required this.totalRentalIncome,
    required this.monthlyOffsetContribution,
    required this.monthlyExpenses,
    required this.totalOffsetContributions,
    required this.totalExpenses,
    required this.finalOffsetBalance,
    required this.totalInterestSavedByOffset,
    required this.monthlyRepayment,
    required this.monthlyRepaymentAfterRent,
    required this.monthlyCashFlowAfterRentAndOffset,
    required this.totalRepayments,
    required this.totalInterestPaid,
    required this.totalCashInvested,
    required this.projectedNetProfit,
    required this.projectedReturnOnInvestment,
    required this.initialEquityPercentage,
    required this.finalEquityPercentage,
    required this.warnings,
    required this.schedule,
  });

  final HouseKey houseKey;
  final double housePrice;
  final StampDutyResult stampDuty;
  final double mortgageRegistrationFee;
  final double mortgageDischargeRegistrationFee;
  final double transferRegistrationFee;
  final double governmentFeesTotal;
  final double upfrontCosts;
  final double availableDeposit;
  final double loanAmount;
  final double loanToValueRatio;
  final double weeklyRentalIncome;
  final double monthlyRentalIncome;
  final double annualRentalIncome;
  final double totalRentalIncome;
  final double monthlyOffsetContribution;
  final double monthlyExpenses;
  final double totalOffsetContributions;
  final double totalExpenses;
  final double finalOffsetBalance;
  final double totalInterestSavedByOffset;
  final double monthlyRepayment;
  final double monthlyRepaymentAfterRent;
  final double monthlyCashFlowAfterRentAndOffset;
  final double totalRepayments;
  final double totalInterestPaid;
  final double totalCashInvested;
  final double projectedNetProfit;
  final double projectedReturnOnInvestment;
  final double initialEquityPercentage;
  final double finalEquityPercentage;
  final List<String> warnings;
  final List<AmortisationMonth> schedule;
}

class AmortisationMonth {
  const AmortisationMonth({
    required this.month,
    required this.year,
    required this.openingBalance,
    required this.interestPaid,
    required this.interestSavedByOffset,
    required this.principalPaid,
    required this.closingBalance,
    required this.offsetBalance,
    required this.effectiveInterestBalance,
    required this.totalPrincipalPaid,
    required this.totalInterestPaid,
    required this.totalInterestSavedByOffset,
    required this.totalOffsetContributions,
    required this.propertyValue,
    required this.equityAmount,
    required this.equityPercentage,
  });

  final int month;
  final double year;
  final double openingBalance;
  final double interestPaid;
  final double interestSavedByOffset;
  final double principalPaid;
  final double closingBalance;
  final double offsetBalance;
  final double effectiveInterestBalance;
  final double totalPrincipalPaid;
  final double totalInterestPaid;
  final double totalInterestSavedByOffset;
  final double totalOffsetContributions;
  final double propertyValue;
  final double equityAmount;
  final double equityPercentage;
}
