import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/device_control.dart';
import '../services/firebase_service.dart';

class ControlScreen extends StatefulWidget {
  final FirebaseService firebaseService;

  const ControlScreen({super.key, required this.firebaseService});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  double? _pendingThreshold;
  bool _saving = false;

  Future<void> _saveThreshold(int value) async {
    setState(() => _saving = true);
    try {
      await widget.firebaseService.setGasThreshold(value);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.surface,
            content: Text('Threshold updated to $value'),
          ),
        );
      }
      _pendingThreshold = null;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DeviceControl>(
      stream: widget.firebaseService.controlStream(),
      builder: (context, ctrlSnap) {
        final control = ctrlSnap.data ?? DeviceControl.defaults();

        return StreamBuilder<int>(
          stream: widget.firebaseService.thresholdStream(),
          builder: (context, threshSnap) {
            final serverThreshold = threshSnap.data ?? 400;
            final sliderValue =
                (_pendingThreshold ?? serverThreshold.toDouble()).clamp(100, 950).toDouble();

            return SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  const Text(
                    'Device Control',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Remote commands sync directly with ESP32',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 20),
                  _ModeCard(
                    autoMode: control.autoMode,
                    onChanged: (isAuto) {
                      widget.firebaseService.setAutoMode(isAuto);
                    },
                  ),
                  const SizedBox(height: 14),
                  _ControlSwitchCard(
                    title: 'Mute Alarm Buzzer',
                    subtitle: 'Silence audio warning even when gas exceeds limit',
                    icon: control.buzzerMuted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    accent: AppTheme.warningColor,
                    value: control.buzzerMuted,
                    onChanged: (val) =>
                        widget.firebaseService.setBuzzerMuted(val),
                  ),
                  const SizedBox(height: 12),
                  Opacity(
                    opacity: control.autoMode ? 0.55 : 1.0,
                    child: _ControlSwitchCard(
                      title: 'Manual Buzzer Trigger',
                      subtitle: control.autoMode
                          ? 'Switch to Manual Mode to test buzzer directly'
                          : 'Turn buzzer ON or OFF manually from app',
                      icon: Icons.notifications_active_rounded,
                      accent: AppTheme.dangerColor,
                      value: control.manualBuzzer,
                      onChanged: control.autoMode
                          ? null
                          : (val) =>
                              widget.firebaseService.setManualBuzzer(val),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.accentColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gas Safety Threshold',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Trigger alert above this value',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.accentColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                sliderValue.round().toString(),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppTheme.accentColor,
                            inactiveTrackColor:
                                Colors.white.withValues(alpha: 0.1),
                            thumbColor: Colors.white,
                            overlayColor:
                                AppTheme.accentColor.withValues(alpha: 0.2),
                          ),
                          child: Slider(
                            value: sliderValue,
                            min: 100,
                            max: 950,
                            divisions: 85,
                            onChanged: (v) {
                              setState(() => _pendingThreshold = v);
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [300, 450, 600, 750].map((preset) {
                            final selected = sliderValue.round() == preset;
                            return ChoiceChip(
                              label: Text('$preset'),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  _pendingThreshold = preset.toDouble();
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: _saving
                                ? null
                                : () => _saveThreshold(sliderValue.round()),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.accentColor,
                              foregroundColor: AppTheme.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: _saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.cloud_upload_rounded),
                            label: const Text(
                              'Apply Threshold to Device',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ModeCard extends StatelessWidget {
  final bool autoMode;
  final ValueChanged<bool> onChanged;

  const _ModeCard({required this.autoMode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            (autoMode ? AppTheme.accentColor : AppTheme.warningColor)
                .withValues(alpha: 0.18),
            AppTheme.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (autoMode ? AppTheme.accentColor : AppTheme.warningColor)
              .withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                autoMode ? Icons.shield_rounded : Icons.pan_tool_rounded,
                color: autoMode ? AppTheme.accentColor : AppTheme.warningColor,
              ),
              const SizedBox(width: 8),
              Text(
                autoMode ? 'Auto Protection Active' : 'Manual Override Mode',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            autoMode
                ? 'Alarm responds automatically whenever readings exceed your threshold.'
                : 'You directly control the buzzer from the mobile application.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.auto_awesome_rounded, size: 16),
                  label: Text('Auto'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.touch_app_rounded, size: 16),
                  label: Text('Manual'),
                ),
              ],
              selected: {autoMode},
              onSelectionChanged: (set) => onChanged(set.first),
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlSwitchCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _ControlSwitchCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: value
              ? accent.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: accent,
          ),
        ],
      ),
    );
  }
}