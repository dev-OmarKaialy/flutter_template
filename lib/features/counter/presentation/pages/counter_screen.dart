import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:template/core/extensions/context_extensions.dart';
import 'package:template/core/services/dependencies.dart';
import 'package:template/core/theme/app_theme.dart';
import 'package:template/core/widgets/main_app_bar.dart';
import 'package:template/core/widgets/main_error_widget.dart';

import '../../../asmaa_allah/presentation/pages/asmaa_allah_screen.dart';
import '../bloc/counter_bloc.dart';
import '../widgets/islamic_frame_painter.dart';
import '../widgets/islamic_pattern_painter.dart';
import '../widgets/tasbih_beads_painter.dart';

/// Counter screen with an ornamental Islamic design.
///
/// The display shows 33 prayer beads arranged in a circle, an ornamental
/// frame painted around the current value and a pulsing glow on the next
/// bead to be counted. The counter logic lives in [CounterBloc].
class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> with SingleTickerProviderStateMixin {
  static const int _beadsPerRound = 33;

  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    getIt<CounterBloc>().add(const CounterStarted());
    _pulseController = AnimationController(vsync: this, duration: AppTheme.animationSlow)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CounterBloc>.value(
      value: getIt<CounterBloc>(),
      child: Scaffold(
        appBar: const MainAppBar(title: 'المسبحة'),
        drawer: const _CounterDrawer(),
        body: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: IslamicPatternPainter(opacity: 0.12)),
            ),
            SafeArea(
              child: BlocListener<CounterBloc, CounterState>(
                listener: (context, state) {
                  final message = state.errorMessage;
                  if (state.status == CounterStatus.failure && message != null) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(message)));
                  }
                },
                child: BlocBuilder<CounterBloc, CounterState>(
                  buildWhen: (previous, current) =>
                      previous.value != current.value || previous.status != current.status,
                  builder: (context, state) {
                    if (state.status == CounterStatus.failure) {
                      return MainErrorWidget(
                        onPressed: () => context.read<CounterBloc>().add(const CounterStarted()),
                      );
                    }
                    return _CounterColumn(
                      value: state.value,
                      isLoading: state.status == CounterStatus.loading,
                      beadsPerRound: _beadsPerRound,
                      pulse: _pulseController,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The value-driven part of the screen: beads, frame, number, round label
/// and control buttons. Rebuilds only when the counter value or status
/// changes, keeping the scaffold chrome static.
class _CounterColumn extends StatelessWidget {
  const _CounterColumn({
    required this.value,
    required this.isLoading,
    required this.beadsPerRound,
    required this.pulse,
  });

  final int value;
  final bool isLoading;
  final int beadsPerRound;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final progressInRound = value % beadsPerRound;
    final round = value ~/ beadsPerRound + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: _CounterDisplay(value: value, beadsPerRound: beadsPerRound, pulse: pulse),
          ),
        ),
        _RoundChip(round: round, progressInRound: progressInRound, beadsPerRound: beadsPerRound),
        SizedBox(height: AppTheme.spacingXXXL.h),
        _TapButton(
          onTap: isLoading
              ? null
              : () => context.read<CounterBloc>().add(const CounterIncrementPressed()),
        ),
        SizedBox(height: 20.h),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: value == 0
                    ? null
                    : () => context.read<CounterBloc>().add(const CounterDecrementPressed()),
                icon: const Icon(Icons.undo),
                label: const Text('تراجع'),
              ),
            ),
            SizedBox(width: AppTheme.spacingM.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: value == 0 ? null : () => _resetCounter(context, value),
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة الضبط'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _resetCounter(BuildContext context, int currentValue) {
    final bloc = context.read<CounterBloc>();
    for (var i = 0; i < currentValue; i++) {
      bloc.add(const CounterDecrementPressed());
    }
  }
}

/// The circular beads ring with the ornamental frame and counter number at
/// its heart, sized responsively to the available square.
class _CounterDisplay extends StatelessWidget {
  const _CounterDisplay({required this.value, required this.beadsPerRound, required this.pulse});

  final int value;
  final int beadsPerRound;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth;
        return AspectRatio(
          aspectRatio: 1,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: pulse,
                  builder: (context, child) => CustomPaint(
                    painter: TasbihBeadsPainter(
                      beadsPerRound: beadsPerRound,
                      activeCount: value % beadsPerRound,
                      pulse: pulse.value,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(side * 0.13),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Positioned.fill(child: CustomPaint(painter: IslamicFramePainter())),
                      _CounterNumber(value: value),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The animated counter value sitting inside the ornamental frame.
class _CounterNumber extends StatelessWidget {
  const _CounterNumber({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth * 0.5;
        return Container(
          width: side,
          height: side,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppTheme.tertiaryColor.withValues(alpha: 0.18),
                AppTheme.tertiaryColor.withValues(alpha: 0.04),
                Colors.transparent,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.secondaryColor.withValues(alpha: 0.35),
                blurRadius: 26,
                spreadRadius: 2,
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: AppTheme.animationFast,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: Tween<double>(begin: 1.25, end: 1).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: FittedBox(
              key: ValueKey<int>(value),
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                style: context.textTheme.displayLarge?.copyWith(
                  color: AppTheme.primaryColor,
                  fontSize: 64.sp,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    Shadow(color: AppTheme.secondaryColor.withValues(alpha: 0.7), blurRadius: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Small chip showing the current round and progress within it.
class _RoundChip extends StatelessWidget {
  const _RoundChip({
    required this.round,
    required this.progressInRound,
    required this.beadsPerRound,
  });

  final int round;
  final int progressInRound;
  final int beadsPerRound;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppTheme.spacingL.w,
          vertical: AppTheme.spacingS.h,
        ),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusXL.r),
          border: Border.all(color: AppTheme.secondaryColor.withValues(alpha: 0.5)),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Text(
          'الجولة $round  •  $progressInRound / $beadsPerRound',
          style: context.textTheme.titleMedium?.copyWith(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// The big circular tap button used to count a bead.
class _TapButton extends StatelessWidget {
  const _TapButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Ink(
            width: 212.w,
            height: 212.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppTheme.tertiaryColor, AppTheme.primaryColor, AppTheme.secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: AppTheme.secondaryColor, width: 3.w),
              boxShadow: [
                ...AppTheme.buttonShadow,
                BoxShadow(
                  color: AppTheme.secondaryColor.withValues(alpha: 0.45),
                  blurRadius: 22,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, color: AppTheme.onPrimaryColor, size: 28),
                  SizedBox(height: AppTheme.spacingXS.h),
                  Text(
                    'تسبيح',
                    style: context.textTheme.headlineMedium?.copyWith(
                      color: AppTheme.onPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The drawer linking to the other main screens.
class _CounterDrawer extends StatelessWidget {
  const _CounterDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: 120),
          ListTile(
            tileColor: Colors.transparent,
            leading: Icon(Icons.repeat, color: context.theme.colorScheme.onPrimary),
            title: Text(
              'المسبحة',
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.theme.colorScheme.onPrimary,
              ),
            ),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            tileColor: Colors.transparent,
            leading: Icon(Icons.format_list_bulleted, color: context.theme.colorScheme.onPrimary),
            title: Text(
              'أسماء الله الحسنى',
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.theme.colorScheme.onPrimary,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AsmaaAllahScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
