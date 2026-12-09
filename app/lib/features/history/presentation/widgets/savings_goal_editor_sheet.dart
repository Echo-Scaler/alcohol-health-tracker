import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:alcohol_health_app/features/goals/presentation/goal_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showSavingsGoalEditorSheet(
  BuildContext context, {
  UserGoal? existingGoal,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => SavingsGoalEditorSheet(existingGoal: existingGoal),
  );
}

class SavingsGoalEditorSheet extends ConsumerStatefulWidget {
  const SavingsGoalEditorSheet({
    super.key,
    this.existingGoal,
  });

  final UserGoal? existingGoal;

  @override
  ConsumerState<SavingsGoalEditorSheet> createState() =>
      _SavingsGoalEditorSheetState();
}

class _SavingsGoalEditorSheetState
    extends ConsumerState<SavingsGoalEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _avgSpendController;
  late final TextEditingController _goalController;
  late String _currencyCode;
  bool _isSaving = false;

  static const _currencies = ['JPY', 'USD', 'MMK', 'EUR', 'GBP'];

  @override
  void initState() {
    super.initState();
    final existing = widget.existingGoal;
    _currencyCode = existing?.currencyCode ?? 'JPY';
    _avgSpendController = TextEditingController(
      text: existing?.avgSpendPerDrinkingDay != null
          ? existing!.avgSpendPerDrinkingDay!.toStringAsFixed(0)
          : '',
    );
    _goalController = TextEditingController(
      text: existing?.monthlySavingsGoal != null
          ? existing!.monthlySavingsGoal!.toStringAsFixed(0)
          : '',
    );
  }

  @override
  void dispose() {
    _avgSpendController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() => _isSaving = true);
    await ref.read(goalControllerProvider.notifier).saveSavingsSettings(
          currencyCode: _currencyCode,
          avgSpendPerDrinkingDay:
              double.tryParse(_avgSpendController.text.trim()),
          monthlySavingsGoal: double.tryParse(_goalController.text.trim()),
        );
    HapticFeedback.lightImpact();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        bottomInset + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Financial Savings Goal',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed:
                        _isSaving ? null : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Currency',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _currencies.map((code) {
                  return ChoiceChip(
                    key: Key('currency_chip_$code'),
                    label: Text(code),
                    selected: _currencyCode == code,
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() => _currencyCode = code),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('savings_avg_spend_field'),
                controller: _avgSpendController,
                enabled: !_isSaving,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Avg spend per drinking day ($_currencyCode)',
                  hintText: 'e.g. 1500 (leave blank to auto-estimate)',
                ),
                validator: (value) {
                  final raw = value?.trim() ?? '';
                  if (raw.isEmpty) return null;
                  final parsed = double.tryParse(raw);
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid amount (>= 0).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('savings_monthly_goal_field'),
                controller: _goalController,
                enabled: !_isSaving,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Monthly savings goal ($_currencyCode)',
                  hintText: 'e.g. 15000',
                ),
                validator: (value) {
                  final raw = value?.trim() ?? '';
                  if (raw.isEmpty) return null;
                  final parsed = double.tryParse(raw);
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid goal (>= 0).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                key: const Key('save_savings_goal_button'),
                onPressed: _isSaving ? null : _save,
                child: Text(_isSaving ? 'Saving...' : 'Save Savings Settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
