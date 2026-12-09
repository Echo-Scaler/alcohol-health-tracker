import 'package:alcohol_health_app/core/config/health_constants.dart';
import 'package:alcohol_health_app/core/l10n/app_strings.dart';
import 'package:alcohol_health_app/core/l10n/locale_controller.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/theme/theme_mode_controller.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/auth/presentation/auth_controller.dart';
import 'package:alcohol_health_app/features/demo/demo_data_seeder.dart';
import 'package:alcohol_health_app/features/profile/presentation/widgets/data_export_sheet.dart';
import 'package:alcohol_health_app/features/profile/presentation/widgets/delete_account_dialog.dart';
import 'package:alcohol_health_app/features/settings/presentation/widgets/biometric_lock_card.dart';
import 'package:alcohol_health_app/features/settings/presentation/widgets/language_selector_card.dart';
import 'package:alcohol_health_app/features/settings/presentation/widgets/privacy_consent_card.dart';
import 'package:alcohol_health_app/features/settings/presentation/widgets/smart_reminders_card.dart';
import 'package:alcohol_health_app/features/sync/domain/sync_state.dart';
import 'package:alcohol_health_app/features/sync/presentation/sync_controller.dart';
import 'package:alcohol_health_app/features/sync/presentation/widgets/sync_status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _StandardDrinkPreset {
  const _StandardDrinkPreset({
    required this.id,
    required this.label,
    required this.grams,
  });

  final String id;
  final String label;
  final double? grams;

  static const List<_StandardDrinkPreset> all = [
    _StandardDrinkPreset(id: 'who', label: 'WHO / JP (10g)', grams: null),
    _StandardDrinkPreset(id: 'uk', label: 'UK (8g)', grams: 8.0),
    _StandardDrinkPreset(id: 'us', label: 'US (14g)', grams: 14.0),
  ];
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const List<String> _commonTimezones = [
    'UTC',
    'Asia/Yangon',
    'Asia/Tokyo',
    'Asia/Singapore',
    'Europe/London',
    'America/New_York',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _standardDrinkController = TextEditingController();

  String _selectedTimezone = 'UTC';
  bool _useWhoDefault = true;
  bool _initialized = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _standardDrinkController.dispose();
    super.dispose();
  }

  void _syncFromUserIfNeeded() {
    if (_initialized) {
      return;
    }
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      return;
    }
    _initialized = true;
    _nameController.text = user.name;
    _ageController.text = user.age != null ? user.age.toString() : '';
    _selectedTimezone = user.timezone;
    _useWhoDefault = user.standardDrinkG == null;
    _standardDrinkController.text = user.standardDrinkG != null
        ? user.standardDrinkG!.toStringAsFixed(1)
        : HealthConstants.standardDrinkGrams.toStringAsFixed(1);
  }

  Future<void> _savePreferences() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    double? standardDrinkPayload;
    if (!_useWhoDefault) {
      final parsed = double.tryParse(_standardDrinkController.text.trim());
      if (parsed == null || parsed < 5.0 || parsed > 25.0) {
        setState(() {
          _errorMessage = 'Standard drink must be between 5.0g and 25.0g.';
          _successMessage = null;
        });
        return;
      }
      standardDrinkPayload = parsed;
    }

    final rawAge = _ageController.text.trim();
    int? parsedAge;
    if (rawAge.isNotEmpty) {
      parsedAge = int.tryParse(rawAge);
      if (parsedAge == null || parsedAge < 18 || parsedAge > 120) {
        setState(() {
          _errorMessage = 'Age must be between 18 and 120.';
          _successMessage = null;
        });
        return;
      }
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _successMessage = null;
    });

    final error = await ref.read(authControllerProvider.notifier).updatePreferences(
          name: _nameController.text,
          timezone: _selectedTimezone,
          standardDrinkG: standardDrinkPayload,
          age: parsedAge,
          includeAge: rawAge.isNotEmpty ||
              ref.read(authControllerProvider).user?.age != null,
        );

    if (!mounted) {
      return;
    }

    if (error != null) {
      setState(() {
        _isSaving = false;
        _errorMessage = error;
      });
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _isSaving = false;
      _successMessage = 'Preferences saved.';
    });
  }

  String _formatSyncTime(DateTime? utcTime) {
    if (utcTime == null) {
      return 'Not synced yet';
    }
    final local = utcTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    _syncFromUserIfNeeded();

    final theme = Theme.of(context);
    final strings = AppStrings(ref.watch(localeControllerProvider));
    final authState = ref.watch(authControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final syncState = ref.watch(syncControllerProvider);
    final user = authState.user;

    final timezoneChoices = <String>{
      ..._commonTimezones,
      _selectedTimezone,
    }.toList();

    final initialLetter = (user?.name.trim().isNotEmpty ?? false)
        ? user!.name.trim().substring(0, 1).toUpperCase()
        : '?';
    final effectiveUnit =
        user?.effectiveStandardDrinkG ?? HealthConstants.standardDrinkGrams;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.profileTitle,
              key: const Key('profile_screen_title'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              strings.profileSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.sm),
            child: SyncStatusPill(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.dockClearance,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BentoSurface(
                    key: const Key('profile_account_card'),
                    radius: AppRadii.hero,
                    accentTint: AppColors.primaryBotanical,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initialLetter,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: AppColors.primaryTeal,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? 'Signed-in User',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user?.email ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.alcoholAmber
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                            // Account card badge text
                            child: Text(
                              'Active unit: 1 std drink = ${effectiveUnit.toStringAsFixed(1)} g',
                              key: const Key('profile_effective_unit_badge'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppColors.alcoholAmber,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    key: const Key('profile_preferences_card'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Tracking Preferences',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              key: const Key('profile_name_field'),
                              controller: _nameController,
                              enabled: !_isSaving,
                              decoration: const InputDecoration(
                                labelText: 'Display Name',
                              ),
                              validator: (value) {
                                final trimmed = value?.trim() ?? '';
                                if (trimmed.isEmpty) {
                                  return 'Please enter your display name.';
                                }
                                if (trimmed.length > 100) {
                                  return 'Display name must be 100 characters or fewer.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              key: const Key('profile_age_field'),
                              controller: _ageController,
                              enabled: !_isSaving,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Age (optional, 18–120)',
                                hintText: 'e.g. 28',
                              ),
                              validator: (value) {
                                final trimmed = value?.trim() ?? '';
                                if (trimmed.isEmpty) {
                                  return null;
                                }
                                final parsed = int.tryParse(trimmed);
                                if (parsed == null ||
                                    parsed < 18 ||
                                    parsed > 120) {
                                  return 'Enter an age between 18 and 120.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Standard Drink Constant (Pure Alcohol)',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: _StandardDrinkPreset.all.map((preset) {
                                final isSelected = preset.grams == null
                                    ? _useWhoDefault
                                    : (!_useWhoDefault &&
                                        double.tryParse(
                                              _standardDrinkController.text
                                                  .trim(),
                                            ) ==
                                            preset.grams);
                                return ChoiceChip(
                                  key: Key('std_drink_preset_${preset.id}'),
                                  label: Text(preset.label),
                                  selected: isSelected,
                                  onSelected: _isSaving
                                      ? null
                                      : (_) {
                                          HapticFeedback.selectionClick();
                                          setState(() {
                                            _errorMessage = null;
                                            _successMessage = null;
                                            if (preset.grams == null) {
                                              _useWhoDefault = true;
                                              _standardDrinkController.text =
                                                  HealthConstants
                                                      .standardDrinkGrams
                                                      .toStringAsFixed(1);
                                            } else {
                                              _useWhoDefault = false;
                                              _standardDrinkController.text =
                                                  preset.grams!
                                                      .toStringAsFixed(1);
                                            }
                                          });
                                        },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              key: const Key('profile_std_drink_field'),
                              controller: _standardDrinkController,
                              enabled: !_isSaving,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Custom Standard Drink (g)',
                                helperText: _useWhoDefault
                                    ? 'Using WHO default (10.0 g). Edit to set a custom value (5–25 g).'
                                    : 'Allowed range: 5.0 g – 25.0 g',
                              ),
                              onChanged: (_) => setState(() {
                                _useWhoDefault = false;
                                _errorMessage = null;
                                _successMessage = null;
                              }),
                              validator: (value) {
                                if (_useWhoDefault) {
                                  return null;
                                }
                                final parsed =
                                    double.tryParse(value?.trim() ?? '');
                                if (parsed == null ||
                                    parsed < 5.0 ||
                                    parsed > 25.0) {
                                  return 'Enter a value between 5.0 and 25.0 g.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            DropdownButtonFormField<String>(
                              key: const Key('profile_timezone_dropdown'),
                              initialValue: _selectedTimezone,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Timezone',
                              ),
                              items: timezoneChoices
                                  .map(
                                    (tz) => DropdownMenuItem<String>(
                                      value: tz,
                                      child: Text(tz),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _isSaving
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(() {
                                          _selectedTimezone = value;
                                          _errorMessage = null;
                                          _successMessage = null;
                                        });
                                      }
                                    },
                            ),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _errorMessage!,
                                key: const Key('profile_error_text'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ],
                            if (_successMessage != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _successMessage!,
                                key: const Key('profile_success_text'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.primaryTeal,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            FilledButton(
                              key: const Key('save_preferences_button'),
                              onPressed: _isSaving ? null : _savePreferences,
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Save Preferences'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BentoSurface(
                    key: const Key('profile_appearance_card'),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Appearance',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SegmentedButton<ThemeMode>(
                            key: const Key('theme_mode_selector'),
                            showSelectedIcon: false,
                            style: const ButtonStyle(
                              visualDensity: VisualDensity.compact,
                              padding: WidgetStatePropertyAll(
                                EdgeInsets.symmetric(horizontal: 8),
                              ),
                            ),
                            segments: const [
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.system,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('System'),
                                ),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Light'),
                                ),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Dark'),
                                ),
                              ),
                            ],
                            selected: {themeMode},
                            onSelectionChanged: (selection) {
                              if (selection.isNotEmpty) {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(themeModeControllerProvider.notifier)
                                    .setThemeMode(selection.first);
                              }
                            },
                          ),
                        ],
                      ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const LanguageSelectorCard(),
                  const SizedBox(height: AppSpacing.md),
                  const SmartRemindersCard(),
                  const SizedBox(height: AppSpacing.md),
                  const BiometricLockCard(),
                  const SizedBox(height: AppSpacing.md),
                  const PrivacyConsentCard(),
                  const SizedBox(height: AppSpacing.md),
                  BentoSurface(
                    key: const Key('profile_sync_card'),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.sm,
                            children: [
                              Text(
                                'Offline Sync Status',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Last sync: ${_formatSyncTime(syncState.lastSyncedAt)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Pending local changes: ${syncState.pendingCount}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton.icon(
                            key: const Key('profile_sync_now_button'),
                            onPressed: syncState.status == SyncStatus.syncing
                                ? null
                                : () => ref
                                    .read(syncControllerProvider.notifier)
                                    .syncNow(),
                            icon: const Icon(Icons.sync_rounded, size: 18),
                            label: Text(
                              syncState.status == SyncStatus.syncing
                                  ? 'Syncing...'
                                  : 'Sync Now',
                            ),
                          ),
                        ],
                      ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BentoSurface(
                    key: const Key('profile_privacy_card'),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Data & Privacy',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Export your tracking history anytime or permanently remove your account and health data.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton.icon(
                            key: const Key('profile_export_data_button'),
                            onPressed: () => showDataExportSheet(context),
                            icon: const Icon(Icons.download_outlined, size: 18),
                            label: const Text('Export My Data (JSON / CSV)'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          OutlinedButton.icon(
                            key: const Key('profile_load_demo_button'),
                            onPressed: () async {
                              await ref
                                  .read(demoDataSeederProvider)
                                  .loadSevenDayDemoData();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('7-day demo data loaded.'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.auto_graph_rounded, size: 18),
                            label: const Text('Load 7-Day Demo Data'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          OutlinedButton.icon(
                            key: const Key('profile_delete_account_button'),
                            onPressed: () => showDeleteAccountDialog(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: theme.colorScheme.error,
                              side: BorderSide(
                                color: theme.colorScheme.error
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            icon: const Icon(
                              Icons.delete_forever_outlined,
                              size: 18,
                            ),
                            label: const Text('Delete Account'),
                          ),
                        ],
                      ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    key: const Key('profile_sign_out_button'),
                    onPressed: authState.isSubmitting
                        ? null
                        : () =>
                            ref.read(authControllerProvider.notifier).logout(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(
                        color: theme.colorScheme.error.withValues(alpha: 0.4),
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Sign Out'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Personal tracking preferences only — standard drink units follow WHO/national reference definitions and are not medical advice.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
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
