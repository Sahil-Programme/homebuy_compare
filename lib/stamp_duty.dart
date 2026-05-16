import 'models.dart';

class StampDutyBracket {
  const StampDutyBracket({
    required this.min,
    required this.max,
    required this.baseDuty,
    required this.marginalBase,
    required this.marginalRate,
  });

  final double min;
  final double? max;
  final double baseDuty;
  final double marginalBase;
  final double marginalRate;
}

const victoriaStampDutyBrackets = [
  StampDutyBracket(
    min: 0,
    max: 25000,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.014,
  ),
  StampDutyBracket(
    min: 25000,
    max: 130000,
    baseDuty: 350,
    marginalBase: 25000,
    marginalRate: 0.024,
  ),
  StampDutyBracket(
    min: 130000,
    max: 960000,
    baseDuty: 2870,
    marginalBase: 130000,
    marginalRate: 0.06,
  ),
  StampDutyBracket(
    min: 960000,
    max: 2000000,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.055,
  ),
  StampDutyBracket(
    min: 2000000,
    max: null,
    baseDuty: 110000,
    marginalBase: 2000000,
    marginalRate: 0.065,
  ),
];

const victoriaPprStampDutyBrackets = [
  StampDutyBracket(
    min: 0,
    max: 25000,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.014,
  ),
  StampDutyBracket(
    min: 25000,
    max: 130000,
    baseDuty: 350,
    marginalBase: 25000,
    marginalRate: 0.024,
  ),
  StampDutyBracket(
    min: 130000,
    max: 440000,
    baseDuty: 2870,
    marginalBase: 130000,
    marginalRate: 0.05,
  ),
  StampDutyBracket(
    min: 440000,
    max: 550000,
    baseDuty: 18370,
    marginalBase: 440000,
    marginalRate: 0.06,
  ),
];

const nswStampDutyBrackets = [
  StampDutyBracket(
    min: 0,
    max: 17000,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.0125,
  ),
  StampDutyBracket(
    min: 17000,
    max: 37000,
    baseDuty: 212,
    marginalBase: 17000,
    marginalRate: 0.015,
  ),
  StampDutyBracket(
    min: 37000,
    max: 99000,
    baseDuty: 512,
    marginalBase: 37000,
    marginalRate: 0.0175,
  ),
  StampDutyBracket(
    min: 99000,
    max: 372000,
    baseDuty: 1597,
    marginalBase: 99000,
    marginalRate: 0.035,
  ),
  StampDutyBracket(
    min: 372000,
    max: 1240000,
    baseDuty: 11152,
    marginalBase: 372000,
    marginalRate: 0.045,
  ),
  StampDutyBracket(
    min: 1240000,
    max: null,
    baseDuty: 50212,
    marginalBase: 1240000,
    marginalRate: 0.055,
  ),
];

const qldStampDutyBrackets = [
  StampDutyBracket(
    min: 0,
    max: 5000,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0,
  ),
  StampDutyBracket(
    min: 5000,
    max: 75000,
    baseDuty: 0,
    marginalBase: 5000,
    marginalRate: 0.015,
  ),
  StampDutyBracket(
    min: 75000,
    max: 540000,
    baseDuty: 1050,
    marginalBase: 75000,
    marginalRate: 0.035,
  ),
  StampDutyBracket(
    min: 540000,
    max: 1000000,
    baseDuty: 17325,
    marginalBase: 540000,
    marginalRate: 0.045,
  ),
  StampDutyBracket(
    min: 1000000,
    max: null,
    baseDuty: 38025,
    marginalBase: 1000000,
    marginalRate: 0.0575,
  ),
];

const waStampDutyBrackets = [
  StampDutyBracket(
    min: 0,
    max: 120000,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.019,
  ),
  StampDutyBracket(
    min: 120000,
    max: 150000,
    baseDuty: 2280,
    marginalBase: 120000,
    marginalRate: 0.0285,
  ),
  StampDutyBracket(
    min: 150000,
    max: 360000,
    baseDuty: 3135,
    marginalBase: 150000,
    marginalRate: 0.038,
  ),
  StampDutyBracket(
    min: 360000,
    max: 725000,
    baseDuty: 11115,
    marginalBase: 360000,
    marginalRate: 0.0475,
  ),
  StampDutyBracket(
    min: 725000,
    max: null,
    baseDuty: 28453,
    marginalBase: 725000,
    marginalRate: 0.0515,
  ),
];

const saStampDutyBrackets = [
  StampDutyBracket(
    min: 0,
    max: 12000,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.01,
  ),
  StampDutyBracket(
    min: 12000,
    max: 30000,
    baseDuty: 120,
    marginalBase: 12000,
    marginalRate: 0.02,
  ),
  StampDutyBracket(
    min: 30000,
    max: 50000,
    baseDuty: 480,
    marginalBase: 30000,
    marginalRate: 0.03,
  ),
  StampDutyBracket(
    min: 50000,
    max: 100000,
    baseDuty: 1080,
    marginalBase: 50000,
    marginalRate: 0.035,
  ),
  StampDutyBracket(
    min: 100000,
    max: 200000,
    baseDuty: 2830,
    marginalBase: 100000,
    marginalRate: 0.04,
  ),
  StampDutyBracket(
    min: 200000,
    max: 250000,
    baseDuty: 6830,
    marginalBase: 200000,
    marginalRate: 0.0425,
  ),
  StampDutyBracket(
    min: 250000,
    max: 300000,
    baseDuty: 8955,
    marginalBase: 250000,
    marginalRate: 0.0475,
  ),
  StampDutyBracket(
    min: 300000,
    max: 500000,
    baseDuty: 11330,
    marginalBase: 300000,
    marginalRate: 0.05,
  ),
  StampDutyBracket(
    min: 500000,
    max: null,
    baseDuty: 21330,
    marginalBase: 500000,
    marginalRate: 0.055,
  ),
];

const tasStampDutyBrackets = [
  StampDutyBracket(
    min: 0,
    max: 3000,
    baseDuty: 50,
    marginalBase: 0,
    marginalRate: 0,
  ),
  StampDutyBracket(
    min: 3000,
    max: 25000,
    baseDuty: 50,
    marginalBase: 3000,
    marginalRate: 0.0175,
  ),
  StampDutyBracket(
    min: 25000,
    max: 75000,
    baseDuty: 435,
    marginalBase: 25000,
    marginalRate: 0.0225,
  ),
  StampDutyBracket(
    min: 75000,
    max: 200000,
    baseDuty: 1560,
    marginalBase: 75000,
    marginalRate: 0.035,
  ),
  StampDutyBracket(
    min: 200000,
    max: 375000,
    baseDuty: 5935,
    marginalBase: 200000,
    marginalRate: 0.04,
  ),
  StampDutyBracket(
    min: 375000,
    max: 725000,
    baseDuty: 12935,
    marginalBase: 375000,
    marginalRate: 0.0425,
  ),
  StampDutyBracket(
    min: 725000,
    max: null,
    baseDuty: 27810,
    marginalBase: 725000,
    marginalRate: 0.045,
  ),
];

const actNonOwnerBrackets = [
  StampDutyBracket(
    min: 0,
    max: 200000,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.012,
  ),
  StampDutyBracket(
    min: 200000,
    max: 300000,
    baseDuty: 2400,
    marginalBase: 200000,
    marginalRate: 0.022,
  ),
  StampDutyBracket(
    min: 300000,
    max: 500000,
    baseDuty: 4600,
    marginalBase: 300000,
    marginalRate: 0.034,
  ),
  StampDutyBracket(
    min: 500000,
    max: 750000,
    baseDuty: 11400,
    marginalBase: 500000,
    marginalRate: 0.0432,
  ),
  StampDutyBracket(
    min: 750000,
    max: 1000000,
    baseDuty: 22200,
    marginalBase: 750000,
    marginalRate: 0.059,
  ),
  StampDutyBracket(
    min: 1000000,
    max: 1455000,
    baseDuty: 36950,
    marginalBase: 1000000,
    marginalRate: 0.064,
  ),
  StampDutyBracket(
    min: 1455000,
    max: null,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.0454,
  ),
];

const actOwnerBrackets = [
  StampDutyBracket(
    min: 0,
    max: 260000,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.0028,
  ),
  StampDutyBracket(
    min: 260000,
    max: 300000,
    baseDuty: 728,
    marginalBase: 260000,
    marginalRate: 0.022,
  ),
  StampDutyBracket(
    min: 300000,
    max: 500000,
    baseDuty: 1608,
    marginalBase: 300000,
    marginalRate: 0.034,
  ),
  StampDutyBracket(
    min: 500000,
    max: 750000,
    baseDuty: 8408,
    marginalBase: 500000,
    marginalRate: 0.0432,
  ),
  StampDutyBracket(
    min: 750000,
    max: 1000000,
    baseDuty: 19208,
    marginalBase: 750000,
    marginalRate: 0.059,
  ),
  StampDutyBracket(
    min: 1000000,
    max: 1455000,
    baseDuty: 33958,
    marginalBase: 1000000,
    marginalRate: 0.064,
  ),
  StampDutyBracket(
    min: 1455000,
    max: null,
    baseDuty: 0,
    marginalBase: 0,
    marginalRate: 0.0454,
  ),
];

const firstHomeBuyerExemptionLimit = 600000.0;
const firstHomeBuyerConcessionCeiling = 750000.0;

double calculateVictoriaGrossStampDuty(double propertyPrice, AppInputs inputs) {
  final brackets = inputs.isPrincipalPlaceOfResidence && propertyPrice <= 550000
      ? victoriaPprStampDutyBrackets
      : victoriaStampDutyBrackets;
  return calculateByBrackets(propertyPrice, brackets);
}

double calculateFirstHomeBuyerPayableDuty(
  double propertyPrice,
  double grossDuty,
  AppInputs inputs,
) {
  if (!inputs.isFirstHomeBuyer ||
      !inputs.isPrincipalPlaceOfResidence ||
      propertyPrice <= 0) {
    return grossDuty;
  }
  if (propertyPrice <= firstHomeBuyerExemptionLimit) {
    return 0;
  }
  if (propertyPrice > firstHomeBuyerConcessionCeiling) {
    return grossDuty;
  }

  final taperRange =
      firstHomeBuyerConcessionCeiling - firstHomeBuyerExemptionLimit;
  final payableRatio =
      (propertyPrice - firstHomeBuyerExemptionLimit) / taperRange;
  return grossDuty * payableRatio;
}

StampDutyResult calculateVictoriaStampDuty(
  double propertyPrice,
  AppInputs inputs,
) {
  final grossDuty = calculateVictoriaGrossStampDuty(propertyPrice, inputs);
  final rawPayableDuty = calculateFirstHomeBuyerPayableDuty(
    propertyPrice,
    grossDuty,
    inputs,
  );
  final payableDuty = rawPayableDuty.clamp(0, double.infinity).floorToDouble();
  final concessionAmount = rawPayableDuty >= grossDuty
      ? 0.0
      : (grossDuty - payableDuty).clamp(0, double.infinity);
  return StampDutyResult(
    grossDuty: grossDuty,
    concessionAmount: concessionAmount.toDouble(),
    payableDuty: payableDuty,
  );
}

StampDutyResult calculateStampDutyByState(
  double propertyPrice,
  AppInputs inputs,
) {
  if (inputs.stateTerritory == StateTerritory.victoria) {
    return calculateVictoriaStampDuty(propertyPrice, inputs);
  }

  final grossDuty = switch (inputs.stateTerritory) {
    StateTerritory.newSouthWales => calculateByBrackets(
      propertyPrice,
      nswStampDutyBrackets,
    ),
    StateTerritory.queensland => calculateByBrackets(
      propertyPrice,
      qldStampDutyBrackets,
    ),
    StateTerritory.westernAustralia => calculateByBrackets(
      propertyPrice,
      waStampDutyBrackets,
    ),
    StateTerritory.southAustralia => calculateByBrackets(
      propertyPrice,
      saStampDutyBrackets,
    ),
    StateTerritory.tasmania => calculateByBrackets(
      propertyPrice,
      tasStampDutyBrackets,
    ),
    StateTerritory.australianCapitalTerritory => calculateByBrackets(
      propertyPrice,
      inputs.isPrincipalPlaceOfResidence
          ? actOwnerBrackets
          : actNonOwnerBrackets,
    ),
    StateTerritory.northernTerritory => calculateNorthernTerritoryDuty(
      propertyPrice,
    ),
    StateTerritory.victoria => 0.0,
  };

  return StampDutyResult(
    grossDuty: grossDuty,
    concessionAmount: 0,
    payableDuty: grossDuty.clamp(0, double.infinity).floorToDouble(),
  );
}

String? getStampDutyDataCoverageNote(StateTerritory state) {
  if (state == StateTerritory.victoria) {
    return null;
  }
  return 'This state currently uses the published base transfer duty schedule in-app. State-specific first-home concessions and targeted rebates may vary.';
}

double calculateByBrackets(
  double propertyPrice,
  List<StampDutyBracket> brackets,
) {
  if (propertyPrice <= 0) {
    return 0;
  }
  StampDutyBracket? bracket;
  for (final item in brackets) {
    if (propertyPrice > item.min &&
        (item.max == null || propertyPrice <= item.max!)) {
      bracket = item;
      break;
    }
  }
  if (bracket == null) {
    return 0;
  }
  if (bracket.marginalBase == 0 && bracket.min > 0) {
    return propertyPrice * bracket.marginalRate;
  }
  return bracket.baseDuty +
      (propertyPrice - bracket.marginalBase) * bracket.marginalRate;
}

double calculateNorthernTerritoryDuty(double propertyPrice) {
  if (propertyPrice <= 0) {
    return 0;
  }
  if (propertyPrice <= 525000) {
    final valueInThousands = propertyPrice / 1000;
    return 0.06571441 * valueInThousands * valueInThousands +
        15 * valueInThousands;
  }
  if (propertyPrice <= 2999999) {
    return propertyPrice * 0.0495;
  }
  if (propertyPrice <= 4999999) {
    return propertyPrice * 0.0575;
  }
  return propertyPrice * 0.0595;
}
