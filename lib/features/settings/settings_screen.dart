import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/colors.dart';
import '../../data/content/anchor_options.dart';
import '../../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _enabled;
  String? _morning;
  String? _evening;
  bool _survival = false;

  @override
  void initState() {
    super.initState();
    _enabled = settingsStorage.notificationsEnabled;
    _morning = settingsStorage.morningAnchorId;
    _evening = settingsStorage.eveningAnchorId;
    _survival = settingsStorage.survivalMode;
  }

  Future<void> _apply() async {
    await settingsStorage.setNotificationsEnabled(_enabled);
    await settingsStorage.setMorningAnchor(_morning);
    await settingsStorage.setEveningAnchor(_evening);
    await settingsStorage.setSurvivalMode(_survival);

    if (_enabled) {
      final granted = await notificationService.requestPermission();
      if (granted) {
        await notificationService.rescheduleAll();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Разрешение на уведомления не дано. Включи в Настройках iOS.',
            ),
          ),
        );
      }
    } else {
      await notificationService.rescheduleAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text(''),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            Text('Настройки', style: theme.textTheme.displayLarge),
            const SizedBox(height: 28),
            _Section(
              title: 'Напоминания',
              subtitle: 'Утром и вечером — мягкий пуш с фразой. '
                  'Если выключишь, всё работает как обычно, просто без подсказок.',
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _enabled,
                    onChanged: (v) async {
                      setState(() => _enabled = v);
                      await _apply();
                    },
                    title: const Text('Включить напоминания'),
                  ),
                  if (_enabled) ...[
                    const SizedBox(height: 16),
                    Text('УТРОМ', style: _label(theme)),
                    const SizedBox(height: 8),
                    _AnchorList(
                      options: morningAnchors,
                      selected: _morning,
                      accent: AppColors.saffron,
                      onTap: (id) async {
                        setState(() => _morning = _morning == id ? null : id);
                        await _apply();
                      },
                    ),
                    const SizedBox(height: 16),
                    Text('ВЕЧЕРОМ', style: _label(theme)),
                    const SizedBox(height: 8),
                    _AnchorList(
                      options: eveningAnchors,
                      selected: _evening,
                      accent: AppColors.sageDeep,
                      onTap: (id) async {
                        setState(() => _evening = _evening == id ? null : id);
                        await _apply();
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Режим выживания',
              subtitle: 'Когда сегодня всё рушится. Квесты становятся '
                  'короче — 30 секунд вместо 2-3 минут. Без анимаций, без счёта капель. '
                  'Можно включать и выключать в любой момент.',
              child: SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _survival,
                onChanged: (v) async {
                  setState(() => _survival = v);
                  await _apply();
                },
                title: const Text('Включить режим выживания'),
              ),
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Дополнительно',
              subtitle: 'Что я заметила, опросники, календарь.',
              child: Column(
                children: [
                  _LinkRow(
                    icon: Icons.insights_rounded,
                    accent: AppColors.terracotta,
                    title: 'Что я заметила',
                    subtitle: 'Корреляции между шагами и настроением',
                    onTap: () => context.push('/insights'),
                  ),
                  _LinkRow(
                    icon: Icons.assignment_rounded,
                    accent: AppColors.saffron,
                    title: 'Опросники',
                    subtitle: 'PSS, PBI, CSI — раз в 2 недели или когда захочется',
                    onTap: () => context.push('/questionnaire'),
                  ),
                  _LinkRow(
                    icon: Icons.calendar_month_rounded,
                    accent: AppColors.sageDeep,
                    title: 'Календарь',
                    subtitle: 'Месяц настроений и шагов',
                    onTap: () => context.push('/calendar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                'Если очень тяжело — 8-800-2000-122',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle? _label(ThemeData theme) => theme.textTheme.bodySmall?.copyWith(
        color: AppColors.terracotta,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(subtitle, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnchorList extends StatelessWidget {
  const _AnchorList({
    required this.options,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final List<AnchorOption> options;
  final String? selected;
  final Color accent;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.map((a) {
        final isSel = a.id == selected;
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Material(
            color: isSel ? accent.withValues(alpha: 0.18) : AppColors.cream,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => onTap(a.id),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSel ? accent : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSel ? Icons.check_circle_rounded : Icons.circle_outlined,
                      color: isSel ? accent : AppColors.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(a.text)),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
