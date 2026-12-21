import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/device_control.dart';
import '../models/live_reading.dart';
import '../services/firebase_service.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/status_badge.dart';

class DashboardScreen extends StatelessWidget {
  final FirebaseService firebaseService;

  const DashboardScreen({super.key, required this.firebaseService});

  Color _stateColor(int gasValue, int threshold) {
    if (gasValue >= threshold) return AppTheme.dangerColor;
    if (gasValue >= threshold * 0.75) return AppTheme.warningColor;
    return AppTheme.safeColor;
  }

  String _stateLabel(int gasValue, int threshold) {
    if (gasValue >= threshold) return 'DANGER DETECTED';
    if (gasValue >= threshold * 0.75) return 'ELEVATED LEVEL';
    return 'AIR QUALITY SAFE';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<LiveReading>(
      stream: firebaseService.liveReadingStream(),
      builder: (context, liveSnap) {
        final reading = liveSnap.data ?? LiveReading.empty();
        final isOnline = Formatters.isDeviceOnline(reading.lastUpdated);

        return StreamBuilder<int>(
          stream: firebaseService.thresholdStream(),
          builder: (context, threshSnap) {
            final threshold = threshSnap.data ?? 400;
            final stateColor = _stateColor(reading.gasValue, threshold);
            final stateLabel = _stateLabel(reading.gasValue, threshold);
            final isDanger = reading.gasValue >= threshold;

            return StreamBuilder<DeviceControl>(
              stream: firebaseService.controlStream(),
              builder: (context, ctrlSnap) {
                final control = ctrlSnap.data ?? DeviceControl.defaults();

                return Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.55),
                      radius: 1.15,
                      colors: [
                        stateColor.withValues(alpha: 0.14),
                        AppTheme.background,
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: ResponsiveContainer(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'GasGuard Monitor',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Real-time ESP32 Telemetry',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusBadge(isOnline: isOnline),
                            ],
                          ),
                          const SizedBox(height: 14),
                          if (isDanger)
                            Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.dangerColor.withValues(alpha: 0.28),
                                    AppTheme.dangerColor.withValues(alpha: 0.12),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppTheme.dangerColor
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.warning_rounded,
                                    color: AppTheme.dangerColor,
                                    size: 26,
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'High Gas Level!',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          'Ventilate area immediately.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton.tonalIcon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.dangerColor
                                          .withValues(alpha: 0.3),
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () {
                                      firebaseService
                                          .setBuzzerMuted(!control.buzzerMuted);
                                    },
                                    icon: Icon(
                                      control.buzzerMuted
                                          ? Icons.volume_up_rounded
                                          : Icons.volume_off_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      control.buzzerMuted ? 'Unmute' : 'Mute',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          _HeroGaugeCard(
                            gasValue: reading.gasValue,
                            threshold: threshold,
                            color: stateColor,
                            statusLabel: stateLabel,
                          ),
                          const SizedBox(height: 14),
                          ResponsiveTileGrid(
                            children: [
                              _InfoGlassTile(
                                title: 'Buzzer Alarm',
                                value: reading.buzzerOn
                                    ? 'ACTIVE'
                                    : (control.buzzerMuted
                                        ? 'MUTED'
                                        : 'STANDBY'),
                                icon: reading.buzzerOn
                                    ? Icons.notifications_active_rounded
                                    : Icons.notifications_off_rounded,
                                accent: reading.buzzerOn
                                    ? AppTheme.dangerColor
                                    : (control.buzzerMuted
                                        ? AppTheme.warningColor
                                        : AppTheme.safeColor),
                              ),
                              _InfoGlassTile(
                                title: 'Safety Limit',
                                value: '$threshold',
                                icon: Icons.speed_rounded,
                                accent: AppTheme.accentColor,
                              ),
                              _InfoGlassTile(
                                title: 'Operation Mode',
                                value: control.autoMode ? 'AUTO' : 'MANUAL',
                                icon: Icons.tune_rounded,
                                accent: control.autoMode
                                    ? AppTheme.accentColor
                                    : AppTheme.warningColor,
                              ),
                              _InfoGlassTile(
                                title: 'Last Update',
                                value: Formatters.formatShortTime(
                                  reading.lastUpdated,
                                ),
                                icon: Icons.schedule_rounded,
                                accent: Colors.purpleAccent,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _RatioBarCard(
                            gasValue: reading.gasValue,
                            threshold: threshold,
                            color: stateColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _HeroGaugeCard extends StatelessWidget {
  final int gasValue;
  final int threshold;
  final Color color;
  final String statusLabel;

  const _HeroGaugeCard({
    required this.gasValue,
    required this.threshold,
    required this.color,
    required this.statusLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.14),
            blurRadius: 28,
            spreadRadius: 1,
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gaugeSize = (constraints.maxWidth * 0.62).clamp(165.0, 235.0);
          final gaugeHeight = gaugeSize * 0.86;
          final numberFont = (gaugeSize * 0.22).clamp(38.0, 52.0);

          return Column(
            children: [
              SizedBox(
                width: gaugeSize,
                height: gaugeHeight,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: gasValue.toDouble().clamp(0, 1000)),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, _) {
                    return CustomPaint(
                      painter: _GasGaugePainter(
                        value: animatedValue,
                        threshold: threshold.toDouble(),
                        maxValue: 1000,
                        activeColor: color,
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                animatedValue.round().toString(),
                                style: TextStyle(
                                  fontSize: numberFont,
                                  fontWeight: FontWeight.w800,
                                  color: color,
                                  height: 1,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'CONCENTRATION INDEX',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  letterSpacing: 1.0,
                                  color: Colors.grey.shade400,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: color.withValues(alpha: 0.45)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      gasValue >= threshold
                          ? Icons.gpp_bad_rounded
                          : Icons.verified_user_rounded,
                      size: 16,
                      color: color,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        statusLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GasGaugePainter extends CustomPainter {
  final double value;
  final double threshold;
  final double maxValue;
  final Color activeColor;

  _GasGaugePainter({
    required this.value,
    required this.threshold,
    required this.maxValue,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.56);
    final radius = math.min(size.width, size.height) * 0.44;
    const startAngle = 135 * math.pi / 180;
    const sweepTotal = 270 * math.pi / 180;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepTotal, false, trackPaint);

    final ratio = (value / maxValue).clamp(0.0, 1.0);
    if (ratio > 0) {
      final glowPaint = Paint()
        ..color = activeColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 21
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      final progressPaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, sweepTotal * ratio, false, glowPaint);
      canvas.drawArc(
          rect, startAngle, sweepTotal * ratio, false, progressPaint);
    }

    final threshRatio = (threshold / maxValue).clamp(0.0, 1.0);
    final threshAngle = startAngle + sweepTotal * threshRatio;
    final inner = Offset(
      center.dx + (radius - 12) * math.cos(threshAngle),
      center.dy + (radius - 12) * math.sin(threshAngle),
    );
    final outer = Offset(
      center.dx + (radius + 12) * math.cos(threshAngle),
      center.dy + (radius + 12) * math.sin(threshAngle),
    );

    final markerPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(inner, outer, markerPaint);
  }

  @override
  bool shouldRepaint(covariant _GasGaugePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.threshold != threshold ||
        oldDelegate.activeColor != activeColor;
  }
}

class _InfoGlassTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;

  const _InfoGlassTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatioBarCard extends StatelessWidget {
  final int gasValue;
  final int threshold;
  final Color color;

  const _RatioBarCard({
    required this.gasValue,
    required this.threshold,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final double ratio =
        threshold > 0 ? (gasValue / threshold).clamp(0.0, 1.5) : 0.0;
    final int percent = (ratio * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Level vs Safety Threshold',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (gasValue / threshold).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            gasValue >= threshold
                ? 'Exceeded limit by ${gasValue - threshold} units.'
                : '${threshold - gasValue} units below trigger limit.',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}