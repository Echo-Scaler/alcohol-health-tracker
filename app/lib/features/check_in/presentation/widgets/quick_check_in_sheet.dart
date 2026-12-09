import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/check_in/data/check_in_repository.dart';
import 'package:alcohol_health_app/features/check_in/domain/daily_check_in.dart';
import 'package:alcohol_health_app/features/check_in/presentation/check_in_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showQuickCheckInSheet(
  BuildContext context, {
  DailyCheckIn? existingCheckIn,
  required bool defaultAlcoholFreeDay,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => QuickCheckInSheet(
      existingCheckIn: existingCheckIn,
      defaultAlcoholFreeDay: defaultAlcoholFreeDay,
    ),
  );
}

class QuickCheckInSheet extends ConsumerStatefulWidget {
  const QuickCheckInSheet({
    super.key,
    this.existingCheckIn,
    required this.defaultAlcoholFreeDay,
  });

  final DailyCheckIn? existingCheckIn;
  final bool defaultAlcoholFreeDay;

  @override
  ConsumerState<QuickCheckInSheet> createState() => _QuickCheckInSheetState();
}

class _QuickCheckInSheetState extends ConsumerState<QuickCheckInSheet> {
  late int _mood;
  late int _stress;
  late int _energy;
  late int _anxiety;
  late bool _isAlcoholFreeDay;
  late TextEditingController _noteController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingCheckIn;
    _mood = existing?.mood ?? 3;
    _stress = existing?.stressLevel ?? 2;
    _energy = existing?.energyLevel ?? 3;
    _anxiety = existing?.anxietyLevel ?? 2;
    _isAlcoholFreeDay =
        existing?.isAlcoholFreeDay ?? widget.defaultAlcoholFreeDay;
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final dateKey = widget.existingCheckIn?.checkInDate ??
          CheckInRepository.formatDateKey(DateTime.now());
      await ref.read(checkInControllerProvider.notifier).saveCheckIn(
            existing: widget.existingCheckIn,
            checkInDate: dateKey,
            mood: _mood,
            stressLevel: _stress,
            energyLevel: _energy,
            anxietyLevel: _anxiety,
            isAlcoholFreeDay: _isAlcoholFreeDay,
            note: _noteController.text,
          );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.existingCheckIn == null
                  ? 'Daily Check-In'
                  : 'Update Daily Check-In',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'A 20-second reflection on how your mind and body feel today.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _ScaleSelectorRow(
              keyPrefix: 'checkin_mood',
              label: 'Mood',
              value: _mood,
              valueDescription: DailyCheckIn.moodLabel(_mood),
              accent: AppColors.primaryBotanical,
              onChanged: (v) => setState(() => _mood = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            _ScaleSelectorRow(
              keyPrefix: 'checkin_stress',
              label: 'Stress',
              value: _stress,
              valueDescription: DailyCheckIn.stressLabel(_stress),
              accent: AppColors.alcoholAmber,
              onChanged: (v) => setState(() => _stress = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            _ScaleSelectorRow(
              keyPrefix: 'checkin_energy',
              label: 'Energy',
              value: _energy,
              valueDescription: DailyCheckIn.energyLabel(_energy),
              accent: AppColors.primaryTeal,
              onChanged: (v) => setState(() => _energy = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            _ScaleSelectorRow(
              keyPrefix: 'checkin_anxiety',
              label: 'Anxiety',
              value: _anxiety,
              valueDescription: DailyCheckIn.anxietyLabel(_anxiety),
              accent: AppColors.sleepIndigo,
              onChanged: (v) => setState(() => _anxiety = v),
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile.adaptive(
              key: const Key('checkin_alcohol_free_switch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Alcohol-free day reflection'),
              subtitle: const Text(
                'Mark how you feel on an alcohol-free day.',
              ),
              value: _isAlcoholFreeDay,
              onChanged: (v) => setState(() => _isAlcoholFreeDay = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const Key('checkin_note_field'),
              controller: _noteController,
              maxLines: 2,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Short reflection (optional)',
                hintText: 'e.g. Slept deeper, calm evening walk...',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const Key('save_checkin_button'),
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? 'Saving...' : 'Save Check-In'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScaleSelectorRow extends StatelessWidget {
  const _ScaleSelectorRow({
    required this.keyPrefix,
    required this.label,
    required this.value,
    required this.valueDescription,
    required this.accent,
    required this.onChanged,
  });

  final String keyPrefix;
  final String label;
  final int value;
  final String valueDescription;
  final Color accent;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$value / 5 · $valueDescription',
              style: theme.textTheme.bodySmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(5, (index) {
            final score = index + 1;
            final selected = score == value;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < 4 ? 6 : 0),
                child: InkWell(
                  key: Key('${keyPrefix}_$score'),
                  borderRadius: BorderRadius.circular(AppRadii.chip),
                  onTap: () => onChanged(score),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? accent
                          : theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(AppRadii.chip),
                    ),
                    child: Text(
                      '$score',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: selected
                            ? Colors.white
                            : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
