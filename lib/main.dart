import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'finance.dart';
import 'models.dart';

void main() {
  runApp(const PropertyPlannerApp());
}

class PropertyPlannerApp extends StatefulWidget {
  const PropertyPlannerApp({super.key});

  @override
  State<PropertyPlannerApp> createState() => _PropertyPlannerAppState();
}

class _PropertyPlannerAppState extends State<PropertyPlannerApp> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    final seed = _dark ? const Color(0xFF57D2C7) : const Color(0xFF087267);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HomeBuy Compare',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: _dark ? Brightness.dark : Brightness.light,
        ),
        scaffoldBackgroundColor: _Palette.fromDark(_dark).background,
        fontFamily: 'Inter',
      ),
      home: PlannerScreen(
        isDark: _dark,
        onToggleTheme: () => setState(() => _dark = !_dark),
      ),
    );
  }
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  AppInputs _inputs = const AppInputs();
  PlannerMode _mode = PlannerMode.compare;

  bool get _requiredMissing {
    final missingA = _inputs.housePriceA == null || _inputs.housePriceA! <= 0;
    final missingB =
        _mode == PlannerMode.compare &&
        (_inputs.housePriceB == null || _inputs.housePriceB! <= 0);
    final missingRate =
        _inputs.annualInterestRatePercent == null ||
        _inputs.annualInterestRatePercent! < 0;
    final missingSavings =
        _inputs.totalSavings == null || _inputs.totalSavings! < 0;
    final missingTerm =
        _inputs.loanTermYears == null || _inputs.loanTermYears! <= 0;
    return missingA || missingB || missingRate || missingSavings || missingTerm;
  }

  (ScenarioCalculation, ScenarioCalculation)? get _comparison {
    if (_requiredMissing || _mode != PlannerMode.compare) {
      return null;
    }
    return calculateComparison(_inputs);
  }

  ScenarioCalculation? get _singleScenario {
    if (_requiredMissing || _mode != PlannerMode.single) {
      return null;
    }
    return calculateScenario(HouseKey.a, _inputs.housePriceA ?? 0, _inputs);
  }

  @override
  Widget build(BuildContext context) {
    final t = _Palette.fromDark(widget.isDark);
    final comparison = _comparison;
    final single = _singleScenario;
    final a = comparison?.$1;
    final b = comparison?.$2;
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width < 720 ? 18.0 : 40.0;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [t.background, t.backgroundAlt, t.background],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              24,
              horizontalPadding,
              18,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _hero(t),
                    const SizedBox(height: 24),
                    _calculatorAndReadout(t, single, a, b),
                    if (a != null && b != null) ...[
                      const SizedBox(height: 22),
                      _insightStrip(t, a, b),
                      const SizedBox(height: 22),
                      _comparisonPanel(t, a, b),
                      const SizedBox(height: 22),
                      _longTermView(t, a, b),
                    ],
                    if (single != null) ...[
                      const SizedBox(height: 22),
                      _singleStrip(t, single),
                      const SizedBox(height: 22),
                      _singlePanel(t, single),
                      const SizedBox(height: 22),
                      _singleLongTermView(t, single),
                    ],
                    const SizedBox(height: 22),
                    _calculationNotes(t),
                    const SizedBox(height: 18),
                    _footer(t),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _hero(_Palette t) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 720;
        final titleSize = compact ? 42.0 : 58.0;
        final titleGap = compact ? 48.0 : 76.0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (!t.isDark)
              Positioned(
                right: 0,
                top: 36,
                width: compact ? 320 : 520,
                height: compact ? 180 : 230,
                child: Opacity(
                  opacity: 0.34,
                  child: CustomPaint(painter: _HouseSketchPainter(t)),
                ),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'HomeBuy Compare',
                      style: TextStyle(
                        color: t.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: widget.onToggleTheme,
                      icon: Icon(
                        t.isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                      label: Text(t.isDark ? 'Light mode' : 'Dark mode'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: t.text,
                        side: BorderSide(color: t.borderStrong),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: t.buttonSurface,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: titleGap),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: t.text,
                        fontSize: titleSize,
                        height: 0.98,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                      ),
                      children: [
                        const TextSpan(text: 'Make a smarter\nproperty '),
                        TextSpan(
                          text: 'buy decision.',
                          style: TextStyle(color: t.isDark ? t.accent : t.text),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Text(
                    'Switch between a single-property deep dive or a side-by-side comparison to see settlement costs, monthly holding cost, government charges, loan shape and projected return.',
                    style: TextStyle(
                      color: t.muted,
                      fontSize: 15,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _calculatorAndReadout(
    _Palette t,
    ScenarioCalculation? single,
    ScenarioCalculation? a,
    ScenarioCalculation? b,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1060;
        final readoutWidth = wide ? 400.0 : constraints.maxWidth;
        final inputWidth = wide
            ? constraints.maxWidth - readoutWidth - 22
            : constraints.maxWidth;
        return Wrap(
          spacing: 22,
          runSpacing: 22,
          crossAxisAlignment: WrapCrossAlignment.start,
          children: [
            SizedBox(width: inputWidth, child: _inputPanel(t)),
            SizedBox(
              width: readoutWidth,
              child: _decisionReadout(t, single, a, b),
            ),
          ],
        );
      },
    );
  }

  Widget _inputPanel(_Palette t) {
    return _panel(
      t,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionKicker(t, 'Calculator inputs'),
                      const SizedBox(height: 8),
                      Text(
                        _mode == PlannerMode.compare
                            ? 'Set up the two purchase scenarios'
                            : 'Set up your purchase scenario',
                        style: TextStyle(
                          color: t.text,
                          fontSize: 17,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: t.softSurface,
                    border: Border.all(color: t.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _inputs.stateTerritory.label,
                        style: TextStyle(
                          color: t.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _inputs.isFirstHomeBuyer
                            ? 'First-home buyer'
                            : 'Standard buyer',
                        style: TextStyle(
                          color: t.accentStrong,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _modeSwitch(t),
            const SizedBox(height: 16),
            _setupStrip(t),
            const SizedBox(height: 16),
            _houseInputs(t),
            const SizedBox(height: 16),
            _assumptions(t),
          ],
        ),
      ),
    );
  }

  Widget _modeSwitch(_Palette t) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = constraints.maxWidth < 340;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.controlSurface,
            border: Border.all(color: t.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: stack
              ? Column(
                  children: [
                    _modeButton(
                      t,
                      'Single property',
                      _mode == PlannerMode.single,
                      () => setState(() => _mode = PlannerMode.single),
                    ),
                    const SizedBox(height: 4),
                    _modeButton(
                      t,
                      'Compare two properties',
                      _mode == PlannerMode.compare,
                      () => setState(() => _mode = PlannerMode.compare),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: _modeButton(
                        t,
                        'Single property',
                        _mode == PlannerMode.single,
                        () => setState(() => _mode = PlannerMode.single),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _modeButton(
                        t,
                        'Compare two properties',
                        _mode == PlannerMode.compare,
                        () => setState(() => _mode = PlannerMode.compare),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _modeButton(
    _Palette t,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(7),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: active ? t.segmentActive : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: active ? t.borderStrong : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.fade,
          softWrap: true,
          style: TextStyle(
            color: active ? t.accentStrong : t.muted,
            fontSize: 13,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _setupStrip(_Palette t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.controlSurface,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final medium = constraints.maxWidth >= 620;
          final toggleWidth = wide
              ? 154.0
              : medium
              ? (constraints.maxWidth - 12) / 2
              : constraints.maxWidth;
          final fieldWidth = wide
              ? (constraints.maxWidth - (toggleWidth * 2) - 36) / 2
              : medium
              ? (constraints.maxWidth - 12) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: 12,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              _dropdownField<StateTerritory>(
                t,
                'State or territory',
                _inputs.stateTerritory,
                StateTerritory.values,
                (value) => value.label,
                wide || medium ? math.max(220, fieldWidth) : fieldWidth,
                (value) => setState(() {
                  _inputs = _inputs.copyWith(stateTerritory: value);
                }),
              ),
              _dropdownField<PropertyType>(
                t,
                'Property type',
                _inputs.propertyType,
                PropertyType.values,
                (value) => value.label,
                wide || medium ? math.max(220, fieldWidth) : fieldWidth,
                (value) => setState(() {
                  _inputs = _inputs.copyWith(propertyType: value);
                }),
              ),
              _toggleChip(
                t,
                'First home buyer',
                _inputs.isFirstHomeBuyer,
                toggleWidth,
                (value) => setState(() {
                  _inputs = _inputs.copyWith(isFirstHomeBuyer: value);
                }),
              ),
              _toggleChip(
                t,
                'Principal residence',
                _inputs.isPrincipalPlaceOfResidence,
                toggleWidth,
                (value) => setState(() {
                  _inputs = _inputs.copyWith(
                    isPrincipalPlaceOfResidence: value,
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _houseInputs(_Palette t) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns =
            _mode == PlannerMode.compare && constraints.maxWidth >= 760;
        final cardWidth = twoColumns
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(width: cardWidth, child: _houseCard(t, HouseKey.a)),
            if (_mode == PlannerMode.compare)
              SizedBox(width: cardWidth, child: _houseCard(t, HouseKey.b)),
          ],
        );
      },
    );
  }

  Widget _houseCard(_Palette t, HouseKey key) {
    final isA = key == HouseKey.a;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.controlSurface,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                key.title,
                style: TextStyle(
                  color: t.accentStrong,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                'Purchase scenario',
                style: TextStyle(
                  color: t.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _numberField(
            t,
            'Purchase price',
            isA ? _inputs.housePriceA : _inputs.housePriceB,
            double.infinity,
            (value) => setState(() {
              _inputs = isA
                  ? _inputs.copyWith(
                      housePriceA: value,
                      clearHousePriceA: value == null,
                    )
                  : _inputs.copyWith(
                      housePriceB: value,
                      clearHousePriceB: value == null,
                    );
            }),
            prefix: r'$',
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth >= 640
                  ? (constraints.maxWidth - 24) / 4
                  : constraints.maxWidth >= 430
                  ? (constraints.maxWidth - 8) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  _numberField(
                    t,
                    'Weekly rent per room',
                    isA ? _inputs.rentPerRoomA : _inputs.rentPerRoomB,
                    width,
                    (value) => setState(() {
                      _inputs = isA
                          ? _inputs.copyWith(
                              rentPerRoomA: value,
                              clearRentPerRoomA: value == null,
                            )
                          : _inputs.copyWith(
                              rentPerRoomB: value,
                              clearRentPerRoomB: value == null,
                            );
                    }),
                    prefix: r'$',
                  ),
                  _numberField(
                    t,
                    'Rented rooms',
                    isA ? _inputs.rentedRoomsA : _inputs.rentedRoomsB,
                    width,
                    (value) => setState(() {
                      _inputs = isA
                          ? _inputs.copyWith(
                              rentedRoomsA: value,
                              clearRentedRoomsA: value == null,
                            )
                          : _inputs.copyWith(
                              rentedRoomsB: value,
                              clearRentedRoomsB: value == null,
                            );
                    }),
                  ),
                  _numberField(
                    t,
                    'Monthly offset payment',
                    isA
                        ? _inputs.monthlyOffsetContributionA
                        : _inputs.monthlyOffsetContributionB,
                    width,
                    (value) => setState(() {
                      _inputs = isA
                          ? _inputs.copyWith(
                              monthlyOffsetContributionA: value,
                              clearMonthlyOffsetContributionA: value == null,
                            )
                          : _inputs.copyWith(
                              monthlyOffsetContributionB: value,
                              clearMonthlyOffsetContributionB: value == null,
                            );
                    }),
                    prefix: r'$',
                  ),
                  _numberField(
                    t,
                    'Monthly expenses',
                    isA ? _inputs.monthlyExpensesA : _inputs.monthlyExpensesB,
                    width,
                    (value) => setState(() {
                      _inputs = isA
                          ? _inputs.copyWith(
                              monthlyExpensesA: value,
                              clearMonthlyExpensesA: value == null,
                            )
                          : _inputs.copyWith(
                              monthlyExpensesB: value,
                              clearMonthlyExpensesB: value == null,
                            );
                    }),
                    prefix: r'$',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _assumptions(_Palette t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.controlSurface,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 860
              ? 3
              : constraints.maxWidth >= 580
              ? 2
              : 1;
          final fieldWidth =
              (constraints.maxWidth - ((columns - 1) * 12)) / columns;
          final fields = Wrap(
            spacing: 12,
            runSpacing: 14,
            children: [
              _numberField(
                t,
                'Total savings available',
                _inputs.totalSavings,
                fieldWidth,
                (value) => setState(() {
                  _inputs = _inputs.copyWith(
                    totalSavings: value,
                    clearTotalSavings: value == null,
                  );
                }),
                prefix: r'$',
              ),
              _numberField(
                t,
                'Loan interest rate',
                _inputs.annualInterestRatePercent,
                fieldWidth,
                (value) => setState(() {
                  _inputs = _inputs.copyWith(
                    annualInterestRatePercent: value,
                    clearAnnualInterestRatePercent: value == null,
                  );
                }),
                suffix: '%',
              ),
              _numberField(
                t,
                'Loan term',
                _inputs.loanTermYears,
                fieldWidth,
                (value) => setState(() {
                  _inputs = _inputs.copyWith(
                    loanTermYears: value,
                    clearLoanTermYears: value == null,
                  );
                }),
                suffix: 'years',
              ),
              _numberField(
                t,
                'Annual property growth',
                _inputs.annualPropertyGrowthPercent,
                fieldWidth,
                (value) => setState(() {
                  _inputs = _inputs.copyWith(
                    annualPropertyGrowthPercent: value,
                    clearAnnualPropertyGrowthPercent: value == null,
                  );
                }),
                suffix: '%',
              ),
              _numberField(
                t,
                'Extra upfront costs',
                _inputs.extraUpfrontCosts,
                fieldWidth,
                (value) => setState(() {
                  _inputs = _inputs.copyWith(
                    extraUpfrontCosts: value,
                    clearExtraUpfrontCosts: value == null,
                  );
                }),
                prefix: r'$',
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionKicker(t, 'Shared assumptions'),
              const SizedBox(height: 8),
              Text(
                'Loan, savings and growth settings',
                style: TextStyle(
                  color: t.text,
                  fontSize: 17,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 16),
              fields,
            ],
          );
        },
      ),
    );
  }

  Widget _decisionReadout(
    _Palette t,
    ScenarioCalculation? single,
    ScenarioCalculation? a,
    ScenarioCalculation? b,
  ) {
    return _panel(
      t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _decisionHero(t, single, a, b),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _requiredMissing
                ? _emptyReadout(t)
                : single != null
                ? _singleReadoutRows(t, single)
                : _compareReadoutRows(t, a!, b!),
          ),
        ],
      ),
    );
  }

  Widget _decisionHero(
    _Palette t,
    ScenarioCalculation? single,
    ScenarioCalculation? a,
    ScenarioCalculation? b,
  ) {
    final affordability = a != null && b != null
        ? _winner(
            a,
            b,
            (scenario) => scenario.monthlyCashFlowAfterRentAndOffset,
            lower: true,
          )
        : null;
    final roi = a != null && b != null
        ? _winner(a, b, (scenario) => scenario.projectedReturnOnInvestment)
        : null;
    final title = _requiredMissing
        ? 'Ready when inputs are complete'
        : single != null
        ? single.houseKey.title
        : affordability?.houseKey.title ?? 'Tie';
    final subtitle = _requiredMissing
        ? 'Add purchase prices, savings, interest rate and loan term to view the decision readout.'
        : single != null
        ? 'Full purchase profile for the selected property scenario.'
        : affordability != null &&
              roi != null &&
              affordability.houseKey == roi.houseKey
        ? '${affordability.houseKey.title} currently leads on cash flow and projected ROI.'
        : '${affordability?.houseKey.title ?? 'Neither house'} is easier to hold monthly; ${roi?.houseKey.title ?? 'neither house'} has higher projected ROI.';

    return Container(
      height: 174,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.readoutStart, t.readoutEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _mode == PlannerMode.single
                ? 'Property readout'
                : 'Decision readout',
            style: TextStyle(
              color: t.readoutText.withValues(alpha: 0.85),
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: t.readoutText,
              fontSize: 40,
              height: 0.95,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: t.readoutText.withValues(alpha: 0.86),
              height: 1.35,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyReadout(_Palette t) {
    return Column(
      children: [
        _plainReadoutRow(
          t,
          'Required fields',
          'House A price, shared savings, interest rate and loan term are required.',
          'Pending',
        ),
        _plainReadoutRow(
          t,
          'Comparison mode',
          _mode == PlannerMode.compare
              ? 'House B price is also required.'
              : 'Single property only.',
          'Inputs',
        ),
      ],
    );
  }

  Widget _singleReadoutRows(_Palette t, ScenarioCalculation scenario) {
    return Column(
      children: [
        _plainReadoutRow(
          t,
          'Settlement costs',
          'Deposit after costs ${aud(scenario.availableDeposit)}',
          aud(scenario.upfrontCosts),
        ),
        _plainReadoutRow(
          t,
          'Monthly holding position',
          'Rent ${aud(scenario.monthlyRentalIncome)} / mo, expenses ${aud(scenario.monthlyExpenses)} / mo',
          aud(scenario.monthlyCashFlowAfterRentAndOffset),
        ),
        _plainReadoutRow(
          t,
          'Projected ROI (${(_inputs.loanTermYears ?? 30).round()}yrs)',
          'Final equity ${percent(scenario.finalEquityPercentage)}',
          percent(scenario.projectedReturnOnInvestment),
        ),
        _plainReadoutRow(
          t,
          'Government fees total',
          'Stamp duty and registrations',
          aud(scenario.governmentFeesTotal),
        ),
      ],
    );
  }

  Widget _compareReadoutRows(
    _Palette t,
    ScenarioCalculation a,
    ScenarioCalculation b,
  ) {
    return Column(
      children: [
        _decisionCompareRow(
          t,
          'Settlement costs',
          'Lower is better',
          aud(a.upfrontCosts),
          aud(b.upfrontCosts),
          _gapText(a.upfrontCosts, b.upfrontCosts, lower: true, money: true),
        ),
        _decisionCompareRow(
          t,
          'Monthly out-of-pocket',
          'Lower is better',
          aud(a.monthlyCashFlowAfterRentAndOffset),
          aud(b.monthlyCashFlowAfterRentAndOffset),
          '${_gapText(a.monthlyCashFlowAfterRentAndOffset, b.monthlyCashFlowAfterRentAndOffset, lower: true, money: true)} / mo',
        ),
        _decisionCompareRow(
          t,
          'Projected ROI (${(_inputs.loanTermYears ?? 30).round()} years)',
          'Higher is better',
          percent(a.projectedReturnOnInvestment),
          percent(b.projectedReturnOnInvestment),
          _gapText(
            a.projectedReturnOnInvestment,
            b.projectedReturnOnInvestment,
            money: false,
          ),
        ),
        _decisionCompareRow(
          t,
          'Government fees total',
          'Lower is better',
          aud(a.governmentFeesTotal),
          aud(b.governmentFeesTotal),
          _gapText(
            a.governmentFeesTotal,
            b.governmentFeesTotal,
            lower: true,
            money: true,
          ),
        ),
      ],
    );
  }

  Widget _decisionCompareRow(
    _Palette t,
    String title,
    String hint,
    String valueA,
    String valueB,
    String gap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.readoutRow,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: t.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              _badge(t, hint),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _readoutValue(t, 'House A', valueA)),
              const SizedBox(width: 12),
              Expanded(child: _readoutValue(t, 'House B', valueB)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            gap,
            style: TextStyle(
              color: t.accentStrong,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _plainReadoutRow(
    _Palette t,
    String title,
    String detail,
    String value,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.readoutRow,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: t.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  detail,
                  style: TextStyle(
                    color: t.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: t.text,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _readoutValue(_Palette t, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: t.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: t.text,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _insightStrip(
    _Palette t,
    ScenarioCalculation a,
    ScenarioCalculation b,
  ) {
    final affordability = _winner(
      a,
      b,
      (scenario) => scenario.monthlyCashFlowAfterRentAndOffset,
      lower: true,
    );
    final settlement = _winner(
      a,
      b,
      (scenario) => scenario.upfrontCosts,
      lower: true,
    );
    final roi = _winner(
      a,
      b,
      (scenario) => scenario.projectedReturnOnInvestment,
    );
    final repaymentAverage = (a.monthlyRepayment + b.monthlyRepayment) / 2;
    final lvr = _winner(
      a,
      b,
      (scenario) => scenario.loanToValueRatio,
      lower: true,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth >= 1120
            ? (constraints.maxWidth - 56) / 5
            : constraints.maxWidth >= 720
            ? (constraints.maxWidth - 28) / 3
            : constraints.maxWidth;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            _metricCard(
              t,
              Icons.account_balance_wallet_outlined,
              'Best monthly affordability',
              affordability?.houseKey.title ?? 'Tie',
              aud(affordability?.monthlyCashFlowAfterRentAndOffset ?? 0),
              'Out-of-pocket / month',
              cardWidth,
            ),
            _metricCard(
              t,
              Icons.savings_outlined,
              'Lower settlement costs',
              settlement?.houseKey.title ?? 'Tie',
              aud(settlement?.upfrontCosts ?? 0),
              'Costs due',
              cardWidth,
            ),
            _metricCard(
              t,
              Icons.trending_up,
              'Best projected ROI',
              roi?.houseKey.title ?? 'Tie',
              percent(roi?.projectedReturnOnInvestment ?? 0),
              'Over ${(_inputs.loanTermYears ?? 30).round()} years',
              cardWidth,
            ),
            _metricCard(
              t,
              Icons.attach_money,
              'Monthly repayment (avg)',
              'Portfolio',
              aud(repaymentAverage),
              'Principal and interest',
              cardWidth,
            ),
            _metricCard(
              t,
              Icons.percent,
              'Loan to value (max)',
              lvr?.houseKey.title ?? 'Tie',
              percent(lvr?.loanToValueRatio ?? 0),
              'At settlement',
              cardWidth,
            ),
          ],
        );
      },
    );
  }

  Widget _singleStrip(_Palette t, ScenarioCalculation scenario) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth >= 1000
            ? (constraints.maxWidth - 56) / 5
            : constraints.maxWidth >= 680
            ? (constraints.maxWidth - 14) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            _metricCard(
              t,
              Icons.receipt_long,
              'Stamp duty payable',
              scenario.houseKey.title,
              aud(scenario.stampDuty.payableDuty),
              'After concessions',
              cardWidth,
            ),
            _metricCard(
              t,
              Icons.account_balance,
              'Government fees total',
              scenario.houseKey.title,
              aud(scenario.governmentFeesTotal),
              'Duty and registration',
              cardWidth,
            ),
            _metricCard(
              t,
              Icons.payments_outlined,
              'Monthly repayment',
              scenario.houseKey.title,
              aud(scenario.monthlyRepayment),
              'Principal and interest',
              cardWidth,
            ),
            _metricCard(
              t,
              Icons.wallet_outlined,
              'Monthly out-of-pocket',
              scenario.houseKey.title,
              aud(scenario.monthlyCashFlowAfterRentAndOffset),
              'After rent, offset and expenses',
              cardWidth,
            ),
            _metricCard(
              t,
              Icons.trending_up,
              'Projected ROI',
              scenario.houseKey.title,
              percent(scenario.projectedReturnOnInvestment),
              'Over term',
              cardWidth,
            ),
          ],
        );
      },
    );
  }

  Widget _metricCard(
    _Palette t,
    IconData icon,
    String label,
    String title,
    String value,
    String caption,
    double width,
  ) {
    return SizedBox(
      width: width,
      child: Container(
        height: 134,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.panel,
          border: Border.all(color: t.border),
          borderRadius: BorderRadius.circular(8),
          boxShadow: _shadow(t),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: t.iconTile,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: t.accentStrong, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.text,
                      fontSize: 23,
                      height: 1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _comparisonPanel(
    _Palette t,
    ScenarioCalculation a,
    ScenarioCalculation b,
  ) {
    return _panel(
      t,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeading(
              t,
              'Decision comparison',
              'Side-by-side breakdown across key measures',
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final twoColumns = constraints.maxWidth >= 820;
                final width = twoColumns
                    ? (constraints.maxWidth - 14) / 2
                    : constraints.maxWidth;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    SizedBox(
                      width: width,
                      child: _scenarioCard(
                        t,
                        a,
                        _winner(a, b, (s) => s.projectedReturnOnInvestment) ==
                            a,
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _scenarioCard(
                        t,
                        b,
                        _winner(a, b, (s) => s.projectedReturnOnInvestment) ==
                            b,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            _decisionRows(t, a, b),
          ],
        ),
      ),
    );
  }

  Widget _scenarioCard(_Palette t, ScenarioCalculation scenario, bool winner) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.controlSurface,
        border: Border.all(color: winner ? t.borderStrong : t.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _badge(t, scenario.houseKey.title, strong: true),
              const Spacer(),
              if (winner)
                Row(
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 16,
                      color: t.accentStrong,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'WINNER',
                      style: TextStyle(
                        color: t.accentStrong,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth >= 520
                  ? (constraints.maxWidth - 24) / 4
                  : (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 8,
                runSpacing: 14,
                children: [
                  _miniStat(
                    t,
                    'Purchase price',
                    aud(scenario.housePrice),
                    width,
                  ),
                  _miniStat(
                    t,
                    'Settlement costs',
                    aud(scenario.upfrontCosts),
                    width,
                  ),
                  _miniStat(
                    t,
                    'Monthly out-of-pocket',
                    aud(scenario.monthlyCashFlowAfterRentAndOffset),
                    width,
                  ),
                  _miniStat(
                    t,
                    'Projected ROI',
                    percent(scenario.projectedReturnOnInvestment),
                    width,
                  ),
                  _miniStat(
                    t,
                    'Monthly rent',
                    aud(scenario.monthlyRentalIncome),
                    width,
                  ),
                  _miniStat(
                    t,
                    'Monthly expenses',
                    aud(scenario.monthlyExpenses),
                    width,
                  ),
                  _miniStat(
                    t,
                    'Total interest paid',
                    aud(scenario.totalInterestPaid),
                    width,
                  ),
                  _miniStat(
                    t,
                    'Final equity',
                    aud(scenario.schedule.last.equityAmount),
                    width,
                  ),
                  _miniStat(t, 'Loan amount', aud(scenario.loanAmount), width),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _decisionRows(
    _Palette t,
    ScenarioCalculation a,
    ScenarioCalculation b,
  ) {
    final rows = [
      _DecisionMetric(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Settlement costs',
        description:
            'Stamp duty, government registration fees and extra upfront costs',
        a: aud(a.upfrontCosts),
        b: aud(b.upfrontCosts),
        diff: _diff(a.upfrontCosts, b.upfrontCosts, money: true),
        better:
            _winner(a, b, (s) => s.upfrontCosts, lower: true)?.houseKey.title ??
            'Tie',
      ),
      _DecisionMetric(
        icon: Icons.payments_outlined,
        title: 'Monthly out-of-pocket',
        description:
            'Repayment minus rent plus offset contribution and expenses',
        a: aud(a.monthlyCashFlowAfterRentAndOffset),
        b: aud(b.monthlyCashFlowAfterRentAndOffset),
        diff:
            '${_diff(a.monthlyCashFlowAfterRentAndOffset, b.monthlyCashFlowAfterRentAndOffset, money: true)} / mo',
        better:
            _winner(
              a,
              b,
              (s) => s.monthlyCashFlowAfterRentAndOffset,
              lower: true,
            )?.houseKey.title ??
            'Tie',
      ),
      _DecisionMetric(
        icon: Icons.percent,
        title: 'Projected ROI (${(_inputs.loanTermYears ?? 30).round()} years)',
        description:
            'Final equity plus rent and offset, less expense-aware cash invested',
        a: percent(a.projectedReturnOnInvestment),
        b: percent(b.projectedReturnOnInvestment),
        diff: _diff(
          a.projectedReturnOnInvestment,
          b.projectedReturnOnInvestment,
        ),
        better:
            _winner(
              a,
              b,
              (s) => s.projectedReturnOnInvestment,
            )?.houseKey.title ??
            'Tie',
      ),
      _DecisionMetric(
        icon: Icons.account_balance_outlined,
        title: 'Government fees total',
        description:
            'Stamp duty plus mortgage, discharge and transfer registration',
        a: aud(a.governmentFeesTotal),
        b: aud(b.governmentFeesTotal),
        diff: _diff(a.governmentFeesTotal, b.governmentFeesTotal, money: true),
        better:
            _winner(
              a,
              b,
              (s) => s.governmentFeesTotal,
              lower: true,
            )?.houseKey.title ??
            'Tie',
      ),
    ];

    return Column(
      children: rows.map((row) => _decisionMetricRow(t, row)).toList(),
    );
  }

  Widget _decisionMetricRow(_Palette t, _DecisionMetric row) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.controlSurface,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          final title = Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: t.iconTile,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(row.icon, color: t.accentStrong, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.title,
                      style: TextStyle(
                        color: t.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      row.description,
                      style: TextStyle(
                        color: t.muted,
                        fontSize: 12,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          final values = Wrap(
            spacing: 16,
            runSpacing: 10,
            alignment: WrapAlignment.end,
            children: [
              _comparisonValue(t, 'House A', row.a),
              _comparisonValue(t, 'House B', row.b),
              _comparisonValue(t, 'Difference', row.diff),
              _badge(
                t,
                row.better == 'Tie' ? 'Tie' : 'Better',
                strong: row.better != 'Tie',
              ),
            ],
          );
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, const SizedBox(height: 14), values],
            );
          }
          return Row(
            children: [
              Expanded(child: title),
              const SizedBox(width: 18),
              values,
            ],
          );
        },
      ),
    );
  }

  Widget _comparisonValue(_Palette t, String label, String value) {
    return SizedBox(
      width: 110,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: t.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: t.text,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _singlePanel(_Palette t, ScenarioCalculation scenario) {
    return _panel(
      t,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeading(
              t,
              'Single property detail',
              'End-to-end outcome for House A',
            ),
            const SizedBox(height: 18),
            _scenarioCard(t, scenario, true),
          ],
        ),
      ),
    );
  }

  Widget _longTermView(
    _Palette t,
    ScenarioCalculation a,
    ScenarioCalculation b,
  ) {
    return _panel(
      t,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _sectionHeading(
                    t,
                    'Long-term view',
                    'How the decision plays out over time',
                  ),
                ),
                _badge(
                  t,
                  '${(_inputs.loanTermYears ?? 30).round()} years view',
                ),
              ],
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1100
                    ? 4
                    : constraints.maxWidth >= 760
                    ? 2
                    : 1;
                final cardWidth =
                    (constraints.maxWidth - (columns - 1) * 14) / columns;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _chartCard(
                      t,
                      'Equity ownership over time',
                      '% of property value',
                      a,
                      b,
                      (row) => row.equityPercentage,
                      percent,
                      cardWidth,
                    ),
                    _chartCard(
                      t,
                      'Debt remaining over time',
                      'Amount',
                      a,
                      b,
                      (row) => row.closingBalance,
                      aud,
                      cardWidth,
                    ),
                    _chartCard(
                      t,
                      'Interest cost over time',
                      'Cumulative interest',
                      a,
                      b,
                      (row) => row.totalInterestPaid,
                      aud,
                      cardWidth,
                    ),
                    _chartCard(
                      t,
                      'Estimated property value over time',
                      'Property value',
                      a,
                      b,
                      (row) => row.propertyValue,
                      aud,
                      cardWidth,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _singleLongTermView(_Palette t, ScenarioCalculation scenario) {
    return _panel(
      t,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _sectionHeading(
                    t,
                    'Long-term view',
                    'How ${scenario.houseKey.title} changes over time',
                  ),
                ),
                _badge(
                  t,
                  '${(_inputs.loanTermYears ?? 30).round()} years view',
                ),
              ],
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1100
                    ? 4
                    : constraints.maxWidth >= 760
                    ? 2
                    : 1;
                final cardWidth =
                    (constraints.maxWidth - (columns - 1) * 14) / columns;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _chartCard(
                      t,
                      'Equity ownership over time',
                      '% of property value',
                      scenario,
                      null,
                      (row) => row.equityPercentage,
                      percent,
                      cardWidth,
                    ),
                    _chartCard(
                      t,
                      'Debt remaining over time',
                      'Amount',
                      scenario,
                      null,
                      (row) => row.closingBalance,
                      aud,
                      cardWidth,
                    ),
                    _chartCard(
                      t,
                      'Interest cost over time',
                      'Cumulative interest',
                      scenario,
                      null,
                      (row) => row.totalInterestPaid,
                      aud,
                      cardWidth,
                    ),
                    _chartCard(
                      t,
                      'Estimated property value over time',
                      'Property value',
                      scenario,
                      null,
                      (row) => row.propertyValue,
                      aud,
                      cardWidth,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _chartCard(
    _Palette t,
    String title,
    String subtitle,
    ScenarioCalculation a,
    ScenarioCalculation? b,
    double Function(AmortisationMonth row) valueFor,
    String Function(double value) labelFor,
    double width,
  ) {
    final spotsA = _spots(a.schedule, valueFor);
    final spotsB = b == null ? null : _spots(b.schedule, valueFor);
    final maxX = spotsB == null
        ? spotsA.last.x
        : math.max(spotsA.last.x, spotsB.last.x);
    final maxA = spotsA.map((spot) => spot.y).fold(0.0, math.max);
    final maxB = spotsB?.map((spot) => spot.y).fold(0.0, math.max) ?? 0.0;
    final maxY = math.max(maxA, maxB);
    final intervalX = maxX > 20 ? 10.0 : 5.0;

    return SizedBox(
      width: width,
      child: Container(
        height: 264,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.controlSurface,
          border: Border.all(color: t.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: t.text,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: t.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: maxX,
                  minY: 0,
                  maxY: maxY <= 0 ? 1 : maxY * 1.08,
                  clipData: const FlClipData.all(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: t.chartGrid,
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                    getDrawingVerticalLine: (_) => FlLine(
                      color: t.chartGrid,
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: t.chartAxis),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      axisNameWidget: Text(
                        'Years',
                        style: TextStyle(color: t.muted, fontSize: 10),
                      ),
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: intervalX,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.round().toString(),
                            style: TextStyle(color: t.muted, fontSize: 10),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            compactNumber(value),
                            style: TextStyle(color: t.muted, fontSize: 10),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (items) {
                        return items.map((item) {
                          final house = b == null
                              ? a.houseKey.title
                              : item.barIndex == 0
                              ? a.houseKey.title
                              : b.houseKey.title;
                          return LineTooltipItem(
                            '$house\n${labelFor(item.y)}',
                            TextStyle(
                              color: t.tooltipText,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spotsA,
                      isCurved: true,
                      color: t.lineA,
                      barWidth: 2.4,
                      dotData: const FlDotData(show: false),
                    ),
                    if (spotsB != null)
                      LineChartBarData(
                        spots: spotsB,
                        isCurved: true,
                        color: t.lineB,
                        barWidth: 2.4,
                        dotData: const FlDotData(show: false),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _legend(t, t.lineA, a.houseKey.title),
                if (b != null) ...[
                  const SizedBox(width: 18),
                  _legend(t, t.lineB, b.houseKey.title),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(_Palette t, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 16, height: 3, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: t.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _calculationNotes(_Palette t) {
    return SizedBox(
      width: double.infinity,
      child: _panel(
        t,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const iconWidth = 42.0;
              const itemGap = 30.0;
              final twoColumns = constraints.maxWidth >= 820;
              final noteWidth = twoColumns
                  ? (constraints.maxWidth - iconWidth - itemGap * 2) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: itemGap,
                runSpacing: 18,
                children: [
                  SizedBox(
                    width: twoColumns ? iconWidth : constraints.maxWidth,
                    child: Container(
                      width: iconWidth,
                      height: iconWidth,
                      decoration: BoxDecoration(
                        color: t.iconTile,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.info_outline, color: t.accentStrong),
                    ),
                  ),
                  SizedBox(
                    width: noteWidth,
                    child: _noteBlock(
                      t,
                      'Calculation notes',
                      'Offset interest is modelled monthly as an approximation. Each monthly offset payment is deposited at the start of the modelled month, and interest is charged on the loan balance less the offset balance, capped at zero.',
                    ),
                  ),
                  SizedBox(
                    width: noteWidth,
                    child: _noteBlock(
                      t,
                      'ROI is an app-defined estimate',
                      'Projected ROI includes final equity, rental income and final offset balance, less total cash invested. Entered monthly expenses are treated as recurring cash costs. Tax, vacancy, selling costs and capital gains tax are excluded.',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _noteBlock(_Palette t, String title, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: t.text,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          style: TextStyle(
            color: t.muted,
            height: 1.45,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _footer(_Palette t) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'This tool is for planning purposes only and does not constitute financial, tax or legal advice.',
            style: TextStyle(
              color: t.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          'All amounts in AUD',
          style: TextStyle(
            color: t.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _dropdownField<T>(
    _Palette t,
    String label,
    T value,
    List<T> values,
    String Function(T value) textFor,
    double width,
    ValueChanged<T> onChanged,
  ) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(t, label),
          const SizedBox(height: 7),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: t.field,
              border: Border.all(color: t.fieldBorder),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                isExpanded: true,
                borderRadius: BorderRadius.circular(8),
                dropdownColor: t.dropdown,
                iconEnabledColor: t.muted,
                style: TextStyle(
                  color: t.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                items: values
                    .map(
                      (item) => DropdownMenuItem<T>(
                        value: item,
                        child: Text(
                          textFor(item),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    onChanged(value);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggleChip(
    _Palette t,
    String label,
    bool value,
    double width,
    ValueChanged<bool> onChanged,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!value),
      child: Container(
        width: width,
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: value ? t.softSurface : t.field,
          border: Border.all(color: value ? t.borderStrong : t.fieldBorder),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              value ? Icons.check_box : Icons.check_box_outline_blank,
              color: t.accentStrong,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: t.text,
                  fontSize: 12,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField(
    _Palette t,
    String label,
    double? value,
    double width,
    ValueChanged<double?> onChanged, {
    String? prefix,
    String? suffix,
  }) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(t, label),
          const SizedBox(height: 7),
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: t.field,
              border: Border.all(color: t.fieldBorder),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                if (prefix != null) _affix(t, prefix, left: true),
                Expanded(
                  child: TextFormField(
                    initialValue: _fieldValue(value),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    cursorColor: t.accentStrong,
                    style: TextStyle(
                      color: t.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 14,
                      ),
                    ),
                    onChanged: (raw) {
                      final trimmed = raw.trim().replaceAll(',', '');
                      onChanged(
                        trimmed.isEmpty ? null : double.tryParse(trimmed),
                      );
                    },
                  ),
                ),
                if (suffix != null) _affix(t, suffix, left: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _affix(_Palette t, String text, {required bool left}) {
    return Container(
      height: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.affix,
        borderRadius: BorderRadius.horizontal(
          left: left ? const Radius.circular(7) : Radius.zero,
          right: left ? Radius.zero : const Radius.circular(7),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: t.muted,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _panel(_Palette t, {required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: t.panel.withValues(alpha: t.isDark ? 0.82 : 0.94),
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(8),
        boxShadow: _shadow(t),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(8), child: child),
    );
  }

  List<BoxShadow> _shadow(_Palette t) {
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: t.isDark ? 0.26 : 0.07),
        blurRadius: 28,
        offset: const Offset(0, 16),
      ),
    ];
  }

  Widget _sectionKicker(_Palette t, String text) {
    return Text(
      text,
      style: TextStyle(
        color: t.accentStrong,
        fontSize: 12,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _sectionHeading(_Palette t, String kicker, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionKicker(t, kicker),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            color: t.text,
            fontSize: 15,
            height: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(_Palette t, String label) {
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: t.muted,
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _miniStat(_Palette t, String label, String value, double width) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: t.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: t.text,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(_Palette t, String text, {bool strong = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: strong ? t.badgeStrong : t.badge,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: strong ? t.badgeStrongText : t.badgeText,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  ScenarioCalculation? _winner(
    ScenarioCalculation a,
    ScenarioCalculation b,
    double Function(ScenarioCalculation scenario) valueFor, {
    bool lower = false,
  }) {
    final aValue = valueFor(a);
    final bValue = valueFor(b);
    if ((aValue - bValue).abs() < 0.0001) {
      return null;
    }
    if (lower) {
      return aValue < bValue ? a : b;
    }
    return aValue > bValue ? a : b;
  }

  String _gapText(
    double a,
    double b, {
    bool lower = false,
    required bool money,
  }) {
    if ((a - b).abs() < 0.0001) {
      return 'No gap';
    }
    final house = lower ? (a < b ? 'A' : 'B') : (a > b ? 'A' : 'B');
    final gap = (a - b).abs();
    final formatted = money ? aud(gap) : '${gap.toStringAsFixed(1)} pp';
    return 'Better by $formatted for House $house';
  }

  String _diff(double a, double b, {bool money = false}) {
    final diff = b - a;
    final sign = diff > 0 ? '+' : '';
    if (money) {
      return '$sign${aud(diff)}';
    }
    return '$sign${diff.toStringAsFixed(1)} pp';
  }

  List<FlSpot> _spots(
    List<AmortisationMonth> rows,
    double Function(AmortisationMonth row) selector,
  ) {
    final out = <FlSpot>[];
    for (final row in rows) {
      if (row.month % 12 == 0 || row.month == rows.last.month) {
        out.add(FlSpot(row.year, selector(row)));
      }
    }
    return out;
  }

  String _fieldValue(double? value) {
    if (value == null) {
      return '';
    }
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toString();
  }
}

class _DecisionMetric {
  const _DecisionMetric({
    required this.icon,
    required this.title,
    required this.description,
    required this.a,
    required this.b,
    required this.diff,
    required this.better,
  });

  final IconData icon;
  final String title;
  final String description;
  final String a;
  final String b;
  final String diff;
  final String better;
}

class _Palette {
  const _Palette({
    required this.isDark,
    required this.background,
    required this.backgroundAlt,
    required this.panel,
    required this.controlSurface,
    required this.softSurface,
    required this.buttonSurface,
    required this.segmentActive,
    required this.field,
    required this.affix,
    required this.dropdown,
    required this.readoutRow,
    required this.text,
    required this.readoutText,
    required this.tooltipText,
    required this.muted,
    required this.accent,
    required this.accentStrong,
    required this.border,
    required this.borderStrong,
    required this.fieldBorder,
    required this.readoutStart,
    required this.readoutEnd,
    required this.iconTile,
    required this.badge,
    required this.badgeText,
    required this.badgeStrong,
    required this.badgeStrongText,
    required this.chartGrid,
    required this.chartAxis,
    required this.lineA,
    required this.lineB,
  });

  final bool isDark;
  final Color background;
  final Color backgroundAlt;
  final Color panel;
  final Color controlSurface;
  final Color softSurface;
  final Color buttonSurface;
  final Color segmentActive;
  final Color field;
  final Color affix;
  final Color dropdown;
  final Color readoutRow;
  final Color text;
  final Color readoutText;
  final Color tooltipText;
  final Color muted;
  final Color accent;
  final Color accentStrong;
  final Color border;
  final Color borderStrong;
  final Color fieldBorder;
  final Color readoutStart;
  final Color readoutEnd;
  final Color iconTile;
  final Color badge;
  final Color badgeText;
  final Color badgeStrong;
  final Color badgeStrongText;
  final Color chartGrid;
  final Color chartAxis;
  final Color lineA;
  final Color lineB;

  static _Palette fromDark(bool dark) {
    if (dark) {
      return const _Palette(
        isDark: true,
        background: Color(0xFF07110F),
        backgroundAlt: Color(0xFF101816),
        panel: Color(0xFF121D1A),
        controlSurface: Color(0xFF101B18),
        softSurface: Color(0xFF1B3630),
        buttonSurface: Color(0x6614211E),
        segmentActive: Color(0xFF176F68),
        field: Color(0xFF0B1513),
        affix: Color(0xFF172622),
        dropdown: Color(0xFF14201D),
        readoutRow: Color(0xFF0F1917),
        text: Color(0xFFEFF6F3),
        readoutText: Color(0xFFEFFCF7),
        tooltipText: Color(0xFFFFFFFF),
        muted: Color(0xFFA9B9B3),
        accent: Color(0xFF57D2C7),
        accentStrong: Color(0xFF8AE9DA),
        border: Color(0xFF2D403A),
        borderStrong: Color(0xFF4F7D74),
        fieldBorder: Color(0xFF324A43),
        readoutStart: Color(0xFF073F3C),
        readoutEnd: Color(0xFF335D48),
        iconTile: Color(0xFF1C4D45),
        badge: Color(0xFF1B3B36),
        badgeText: Color(0xFFBFEDE5),
        badgeStrong: Color(0xFFB87322),
        badgeStrongText: Color(0xFF1C1105),
        chartGrid: Color(0x442E5A53),
        chartAxis: Color(0xFF2F4540),
        lineA: Color(0xFF48DDD4),
        lineB: Color(0xFFFF704E),
      );
    }
    return const _Palette(
      isDark: false,
      background: Color(0xFFF3F8F7),
      backgroundAlt: Color(0xFFEAF4F1),
      panel: Color(0xFFFFFFFF),
      controlSurface: Color(0xFFF9FBFA),
      softSurface: Color(0xFFEAF6F3),
      buttonSurface: Color(0xFFFFFFFF),
      segmentActive: Color(0xFFE5F4F1),
      field: Color(0xFFFFFFFF),
      affix: Color(0xFFEFF4F2),
      dropdown: Color(0xFFFFFFFF),
      readoutRow: Color(0xFFFBFCFC),
      text: Color(0xFF1F2937),
      readoutText: Color(0xFFFFFFFF),
      tooltipText: Color(0xFF0F1715),
      muted: Color(0xFF61706B),
      accent: Color(0xFF0A7A6D),
      accentStrong: Color(0xFF006C61),
      border: Color(0xFFD9E3DF),
      borderStrong: Color(0xFF91CFC5),
      fieldBorder: Color(0xFFC8D7D2),
      readoutStart: Color(0xFF006E65),
      readoutEnd: Color(0xFF018673),
      iconTile: Color(0xFFE3F3EF),
      badge: Color(0xFFE5F5F1),
      badgeText: Color(0xFF087267),
      badgeStrong: Color(0xFFDFF5E8),
      badgeStrongText: Color(0xFF087742),
      chartGrid: Color(0xFFE1E9E6),
      chartAxis: Color(0xFFD8E2DE),
      lineA: Color(0xFF097D77),
      lineB: Color(0xFF5FA45C),
    );
  }
}

class _HouseSketchPainter extends CustomPainter {
  _HouseSketchPainter(this.t);

  final _Palette t;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = t.accent.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final fill = Paint()
      ..color = t.accent.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    final house = Path()
      ..moveTo(size.width * 0.16, size.height * 0.74)
      ..lineTo(size.width * 0.16, size.height * 0.34)
      ..lineTo(size.width * 0.62, size.height * 0.22)
      ..lineTo(size.width * 0.86, size.height * 0.35)
      ..lineTo(size.width * 0.86, size.height * 0.74)
      ..close();
    canvas.drawPath(house, fill);
    canvas.drawPath(house, stroke);

    for (final x in [0.24, 0.42, 0.62]) {
      canvas.drawRect(
        Rect.fromLTWH(
          size.width * x,
          size.height * 0.42,
          size.width * 0.12,
          size.height * 0.16,
        ),
        stroke,
      );
    }
    canvas.drawLine(
      Offset(size.width * 0.16, size.height * 0.74),
      Offset(size.width * 0.9, size.height * 0.74),
      stroke,
    );

    for (final x in [0.1, 0.72]) {
      canvas.drawLine(
        Offset(size.width * x, size.height * 0.74),
        Offset(size.width * x, size.height * 0.48),
        stroke,
      );
      canvas.drawCircle(
        Offset(size.width * x, size.height * 0.43),
        size.width * 0.045,
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HouseSketchPainter oldDelegate) =>
      oldDelegate.t != t;
}
