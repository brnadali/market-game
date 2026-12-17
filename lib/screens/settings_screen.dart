import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import '../widgets/ui/game_background.dart';
import '../widgets/ui/game_button.dart';
import '../widgets/ui/panel.dart';
import '../widgets/ui/screen_header.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final controller = context.read<GameController>();
    final s = S.of(controller.language);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          s.resetTitle,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(s.resetBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(
              s.reset,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await controller.resetAllProgress();

    if (!context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.resetDone)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final controller = context.watch<GameController>();

    Widget toggle({
      required IconData icon,
      required String title,
      String? subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: Icon(icon, color: AppColors.inkSoft),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: subtitle == null ? null : Text(subtitle),
        value: value,
        onChanged: onChanged,
      );
    }

    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: s.settings),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Panel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          toggle(
                            icon: Icons.volume_up_rounded,
                            title: s.sound,
                            value: controller.soundEnabled,
                            onChanged: controller.setSoundEnabled,
                          ),
                          toggle(
                            icon: Icons.music_note_rounded,
                            title: s.music,
                            value: controller.musicEnabled,
                            onChanged: controller.setMusicEnabled,
                          ),
                          toggle(
                            icon: Icons.vibration_rounded,
                            title: s.haptics,
                            subtitle: s.hapticsSub,
                            value: controller.hapticsEnabled,
                            onChanged: controller.setHapticsEnabled,
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.language_rounded,
                              color: AppColors.inkSoft,
                            ),
                            title: Text(
                              s.language,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            trailing: SegmentedButton<AppLanguage>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                  value: AppLanguage.tr,
                                  label: Text(s.turkish),
                                ),
                                ButtonSegment(
                                  value: AppLanguage.en,
                                  label: Text(s.english),
                                ),
                              ],
                              selected: {controller.language},
                              onSelectionChanged: (v) =>
                                  controller.setLanguage(v.first),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            s.progress,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppColors.inkSoft,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _StatRow(
                            s.unlockedLevel,
                            '${controller.highestUnlockedLevel}',
                          ),
                          _StatRow(s.totalStars, '${controller.totalStars}'),
                          _StatRow(
                            s.freeOrders,
                            '${controller.completedOrders}',
                          ),
                          const SizedBox(height: 14),
                          GameButton(
                            label: s.resetProgress,
                            icon: Icons.delete_outline_rounded,
                            height: 48,
                            fontSize: 15,
                            color: AppColors.danger,
                            shadowColor: const Color(0xFFB71C1C),
                            onPressed: () => _confirmReset(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Center(
                      child: Text(
                        'Market Game • v1.2.0',
                        style: TextStyle(color: AppColors.inkMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.inkSoft),
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
