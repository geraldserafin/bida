import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/google_sign_in.dart';
import '../../l10n/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../state/app_settings.dart';
import '../../state/auth_state.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../util/haptics.dart';
import '../../util/money_steps.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/messages.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/settings_row.dart';
import '../../widgets/skeleton.dart';
import '../wallet/wallet_screen.dart';

/// App settings: general, appearance, security, data.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _auth = AuthService();

  bool _loading = true;
  bool _hasPin = false;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hasPin = await _auth.hasPin();
    final available = await _auth.canUseBiometrics();
    final enabled = await _auth.isBiometricEnabled();
    if (!mounted) return;
    setState(() {
      _hasPin = hasPin;
      _biometricAvailable = available;
      _biometricEnabled = enabled;
      _loading = false;
    });
  }

  // ---- security -------------------------------------------------------------

  Future<void> _toggleLock(bool enable) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (enable) {
      final pin = await _showPinSetup();
      if (pin == null) return;
      await _auth.setPin(pin);
      showMessage(messenger, l10n.pinSaved);
    } else {
      if (!await _askCurrentPin()) return;
      await _auth.clearPin();
      showMessage(messenger, l10n.lockDisabled);
    }
    await _load();
  }

  Future<void> _changePin() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await _askCurrentPin() || !mounted) return;
    final pin = await _showPinSetup();
    if (pin == null) return;
    await _auth.setPin(pin);
    showMessage(messenger, l10n.pinSaved);
  }

  Future<bool> _askCurrentPin() async =>
      await showAppSheet<bool>(
        context,
        title: AppLocalizations.of(context).currentPin,
        builder: (_) => _CurrentPinForm(auth: _auth),
      ) ==
      true;

  Future<void> _toggleBiometric(bool enabled) async {
    await _auth.setBiometricEnabled(enabled);
    if (mounted) setState(() => _biometricEnabled = enabled);
  }

  Future<String?> _showPinSetup() => showAppSheet<String>(
    context,
    title: AppLocalizations.of(context).setPin,
    builder: (_) => const _PinSetupForm(),
  );

  // ---- the dashboard and the account -----------------------------------------

  Future<void> _pickRange(AppSettings settings) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final range = await chooseFromSheet<DashboardRange>(
      context,
      title: l10n.dashboardShows,
      selected: settings.dashboardRange,
      options: [
        for (final r in DashboardRange.values)
          SheetOption(r, _rangeLabel(l10n, r)),
      ],
    );
    if (range == null || !mounted) return;
    DateTimeRange? custom;
    if (range == DashboardRange.custom) {
      final now = DateTime.now();
      custom = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: DateTime(now.year + 2),
        initialDateRange: settings.customRange,
      );
      if (custom == null) return;
    }
    await settings.setDashboardRange(range, custom: custom);
    await state.refresh();
  }

  String _rangeLabel(AppLocalizations l10n, DashboardRange r) => switch (r) {
    DashboardRange.month => l10n.rangeMonth,
    DashboardRange.period => l10n.rangePeriod,
    DashboardRange.custom => l10n.rangeCustom,
  };

  Future<void> _setName() async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final auth = context.read<AuthState>();
    final text = await askText(
      context,
      title: l10n.yourName,
      label: l10n.yourName,
      helper: l10n.yourNameHint,
      initial: auth.name ?? '',
      action: l10n.save,
    );
    if (text == null || !mounted) return;
    final newName = text.isEmpty ? null : text;
    final saved = await attemptMoney(
      context,
      () => state.change((repo) => repo.setName(newName)),
    );
    if (saved) auth.renamed(newName);
  }

  /// F04: confirmed by typing the address; refused while the user owes a
  /// household.
  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final auth = context.read<AuthState>();
    final typed = await showAppSheet<String>(
      context,
      title: l10n.deleteAccountTitle,
      builder: (_) => const _DeleteAccountForm(),
    );
    if (typed == null || !mounted) return;
    final deleted = await attemptMoney(
      context,
      () => state.repository.deleteAccount(typed),
    );
    if (deleted && mounted) await attemptMoney(context, auth.signOut);
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthState>();
    final confirmed = await confirmDanger(
      context,
      title: l10n.signOutTitle,
      body: l10n.forgotSignOutBody,
      action: l10n.signOut,
      danger: false,
    );
    // the app closes this screen once the user is signed out
    if (!confirmed || !mounted) return;
    if (await attemptMoney(context, auth.signOut)) await signOutOfGoogle();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<AppSettings>();
    final c = AppColors.of(context);

    if (_loading) {
      return AppScaffold(
        topBar: FormTopBar(title: l10n.settings),
        body: const LoadingRows(),
      );
    }

    return AppScaffold(
      topBar: FormTopBar(title: l10n.settings),
      body: ListView(
        padding: pagePadding(context),
        children: [
          // ---- Account ----
          RowGroup(
            title: l10n.account,
            children: [
              SettingsRow(
                icon: AppIcons.mail,
                title: context.watch<AuthState>().email ?? '',
                subtitle: l10n.signedInLabel,
              ),
              SettingsRow(
                icon: AppIcons.badge,
                title: l10n.yourName,
                value: context.watch<AuthState>().name,
                onTap: _setName,
              ),
              SettingsRow(
                icon: AppIcons.accountBalanceWallet,
                title: l10n.wallet,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const WalletScreen()),
                ),
              ),
            ],
          ),

          // ---- Appearance and the dashboard ----
          RowGroup(
            title: l10n.appearance,
            children: [
              SettingsRow(
                icon: AppIcons.dateRange,
                title: l10n.dashboardShows,
                subtitle: _rangeLabel(l10n, settings.dashboardRange),
                onTap: () => _pickRange(settings),
              ),
              SettingsRow(
                icon: AppIcons.visibilityOff,
                title: l10n.hideAmounts,
                toggled: settings.hideAmounts,
                onToggle: (_) => context.read<BudgetState>().toggleAmounts(),
              ),
              SettingsRow(
                icon: AppIcons.animation,
                title: l10n.reduceMotion,
                toggled: settings.reduceMotion,
                onToggle: settings.setReduceMotion,
              ),
              SettingsRow(
                icon: AppIcons.vibration,
                title: l10n.vibrations,
                toggled: settings.haptics,
                onToggle: settings.setHaptics,
              ),
            ],
          ),

          // ---- Security ----
          RowGroup(
            title: l10n.security,
            children: [
              SettingsRow(
                icon: AppIcons.lock,
                title: l10n.appLock,
                subtitle: l10n.appLockSubtitle,
                toggled: _hasPin,
                onToggle: _toggleLock,
              ),
              if (_hasPin)
                SettingsRow(
                  icon: AppIcons.pin,
                  title: l10n.changePin,
                  onTap: _changePin,
                ),
              if (_hasPin && _biometricAvailable)
                SettingsRow(
                  icon: AppIcons.fingerprint,
                  title: l10n.biometricUnlock,
                  toggled: _biometricEnabled,
                  onToggle: _toggleBiometric,
                ),
            ],
          ),

          const SizedBox(height: 32),
          RowGroup(
            children: [
              SettingsRow(
                icon: AppIcons.logout,
                title: l10n.signOut,
                trailing: const SizedBox.shrink(),
                onTap: _signOut,
              ),
            ],
          ),
          const SizedBox(height: 32),
          RowGroup(
            children: [
              SettingsRow(
                icon: AppIcons.delete,
                title: l10n.deleteAccount,
                danger: true,
                onTap: _deleteAccount,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            '${l10n.appTitle} v$appVersion',
            textAlign: TextAlign.center,
            style: AppType.caption.copyWith(color: c.textTertiary),
          ),
        ],
      ),
    );
  }
}

/// The version of the build, given by the release workflow.
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');

class _CurrentPinForm extends StatefulWidget {
  const _CurrentPinForm({required this.auth});

  final AuthService auth;

  @override
  State<_CurrentPinForm> createState() => _CurrentPinFormState();
}

class _CurrentPinFormState extends State<_CurrentPinForm> {
  final _controller = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await widget.auth.verifyPin(_controller.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      Haptics.error();
      _controller.clear();
      setState(() => _wrong = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(
          label: l10n.enterPin,
          controller: _controller,
          autofocus: true,
          obscure: true,
          onSheet: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          errorText: _wrong ? l10n.wrongPin : null,
          onChanged: (_) {
            if (_wrong) setState(() => _wrong = false);
          },
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 24),
        AppButton(label: l10n.confirm, raised: true, onPressed: _submit),
      ],
    );
  }
}

class _PinSetupForm extends StatefulWidget {
  const _PinSetupForm();

  @override
  State<_PinSetupForm> createState() => _PinSetupFormState();
}

class _PinSetupFormState extends State<_PinSetupForm> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _pinError;
  String? _confirmError;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final pin = _pinController.text;
    setState(() {
      _pinError = pin.length == AuthService.pinLength ? null : l10n.pinTooShort;
      _confirmError = _pinError == null && pin != _confirmController.text
          ? l10n.pinsDontMatch
          : null;
    });
    if (_pinError != null || _confirmError != null) {
      Haptics.error();
      return;
    }
    Navigator.of(context).pop(pin);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final digits = [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(AuthService.pinLength),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(
          label: l10n.enterPin,
          controller: _pinController,
          autofocus: true,
          obscure: true,
          onSheet: true,
          helper: l10n.pinTooShort,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: digits,
          errorText: _pinError,
          onChanged: (_) => setState(() => _pinError = null),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: l10n.confirmPin,
          controller: _confirmController,
          obscure: true,
          onSheet: true,
          keyboardType: TextInputType.number,
          inputFormatters: digits,
          errorText: _confirmError,
          onChanged: (_) => setState(() => _confirmError = null),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 24),
        AppButton(label: l10n.save, raised: true, onPressed: _submit),
      ],
    );
  }
}

class _DeleteAccountForm extends StatefulWidget {
  const _DeleteAccountForm();

  @override
  State<_DeleteAccountForm> createState() => _DeleteAccountFormState();
}

class _DeleteAccountFormState extends State<_DeleteAccountForm> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typed = _email.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.deleteAccountBody,
          style: AppType.body2.copyWith(
            color: AppColors.of(context).textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: l10n.email,
          controller: _email,
          onSheet: true,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: l10n.deleteAccount,
          kind: ButtonKind.danger,
          onPressed: typed.isEmpty
              ? null
              : () => Navigator.of(context).pop(typed),
        ),
        const SizedBox(height: 8),
        AppButton(
          label: l10n.cancel,
          kind: ButtonKind.tonal,
          raised: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
