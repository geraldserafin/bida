import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/api_exception.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/budget_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/envelope_visuals.dart';
import '../../util/haptics.dart';
import '../../util/money_steps.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/pressable.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/settings_row.dart';
import '../../widgets/transaction_row.dart';

/// The envelopes of the household (F12): any member adds, renames and
/// archives them. One with expenses is archived, not deleted.
class EnvelopesScreen extends StatelessWidget {
  const EnvelopesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final state = context.watch<BudgetState>();
    final household = state.household;
    return AppScaffold(
      topBar: FormTopBar(title: l10n.envelopes, where: household?.name),
      actions: [
        if (household != null)
          AppButton(
            label: l10n.addEnvelope,
            icon: AppIcons.add,
            onPressed: () => _edit(context, null),
          ),
      ],
      body: ListView(
        padding: pagePadding(context, actions: true),
        children: [
          ListCard(
            children: [
              for (final e in state.envelopes)
                Row(
                  children: [
                    Expanded(
                      child: ListRow(
                        onTap: () => _edit(context, e),
                        child: Row(
                          children: [
                            CategoryTile(
                              color: e.archived
                                  ? c.textTertiary
                                  : e.displayColor,
                              icon: e.displayIcon,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.name,
                                    style: AppType.body1Strong.copyWith(
                                      color: e.archived
                                          ? c.textSecondary
                                          : c.text,
                                    ),
                                  ),
                                  if (e.archived)
                                    Text(
                                      l10n.archived,
                                      style: AppType.caption.copyWith(
                                        color: c.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SheetMenuButton<String>(
                      title: e.name,
                      onSelected: (action) => _act(context, e, action),
                      options: [
                        SheetOption(
                          'edit',
                          l10n.editEnvelope,
                          leading: const Icon(AppIcons.edit),
                        ),
                        SheetOption(
                          'archive',
                          e.archived ? l10n.unarchive : l10n.archive,
                          leading: Icon(
                            e.archived
                                ? AppIcons.unarchive
                                : AppIcons.inventory2,
                          ),
                        ),
                        SheetOption(
                          'delete',
                          l10n.deleteEnvelope,
                          danger: true,
                          leading: Icon(AppIcons.delete, color: c.danger),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _act(BuildContext context, Envelope e, String action) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    if (action == 'edit') return _edit(context, e);
    if (action == 'archive') {
      await attemptMoney(
        context,
        () => state.change((repo) => repo.setArchived(e.id, !e.archived)),
      );
      return;
    }
    final sure = await confirmDanger(
      context,
      title: l10n.deleteEnvelopeTitle,
      body: l10n.deleteEnvelopeConfirm(e.name),
      action: l10n.deleteEnvelope,
    );
    if (!sure) return;
    try {
      await state.change((repo) => repo.deleteEnvelope(e.id));
    } on ApiException catch (error) {
      if (!context.mounted) return;
      if (error.tag != 'EnvelopeHasExpenses') {
        await attemptMoney(context, () => Future.error(error));
        return;
      }
      final archive = await confirmDanger(
        context,
        title: l10n.envelopeHasExpensesTitle,
        body: l10n.errEnvelopeHasExpenses,
        action: l10n.archive,
        danger: false,
      );
      if (archive && context.mounted) {
        await attemptMoney(
          context,
          () => state.change((repo) => repo.setArchived(e.id, true)),
        );
      }
    }
  }

  Future<void> _edit(BuildContext context, Envelope? existing) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<BudgetState>();
    final household = state.household;
    if (household == null) return;
    final saved =
        await showAppSheet<({String name, String color, String icon})>(
          context,
          title: existing == null ? l10n.addEnvelope : l10n.editEnvelope,
          builder: (_) => _EnvelopeForm(existing: existing),
        );
    if (saved == null || !context.mounted) return;
    final (:name, :color, :icon) = saved;
    final ok = await attemptMoney(
      context,
      () => state.change(
        (repo) => existing == null
            ? repo.createEnvelope(
                household.id,
                name: name,
                color: color,
                icon: icon,
              )
            : repo.updateEnvelope(
                existing.id,
                name: name,
                color: color,
                icon: icon,
              ),
      ),
    );
    if (ok) Haptics.success();
  }
}

class _EnvelopeForm extends StatefulWidget {
  const _EnvelopeForm({required this.existing});

  final Envelope? existing;

  @override
  State<_EnvelopeForm> createState() => _EnvelopeFormState();
}

class _EnvelopeFormState extends State<_EnvelopeForm> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late String _color = shownColor(
    widget.existing?.color ?? envelopeColorPalette.first,
  );
  late String _icon = shownIcon(widget.existing?.icon);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      Haptics.error();
      setState(() => _error = AppLocalizations.of(context).enterName);
      return;
    }
    Navigator.of(context).pop((name: name, color: _color, icon: _icon));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final color = parseHex(_color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: CategoryTile(
            color: color,
            icon: envelopeIcons[_icon] ?? AppIcons.label,
            size: 64,
          ),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: l10n.name,
          controller: _name,
          maxLength: 30,
          errorText: _error,
          onSheet: true,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: 16),
        FieldLabel(l10n.chooseColor),
        const SizedBox(height: 8),
        _Grid(
          children: [
            for (final (i, hex) in envelopeColorPalette.indexed)
              Pressable(
                selected: hex == _color,
                semanticLabel: '${l10n.chooseColor} ${i + 1}',
                shape: const CircleBorder(),
                onTap: () {
                  Haptics.select();
                  setState(() => _color = hex);
                },
                child: Container(
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 2,
                      color: hex == _color ? c.text : Colors.transparent,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: parseHex(hex),
                      shape: BoxShape.circle,
                    ),
                    child: hex == _color
                        ? const Icon(
                            AppIcons.check,
                            size: 20,
                            color: Brand.night,
                          )
                        : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FieldLabel(l10n.chooseIcon),
        const SizedBox(height: 8),
        _Grid(
          children: [
            for (final MapEntry(key: name, value: icon)
                in envelopeIcons.entries)
              Pressable(
                selected: name == _icon,
                semanticLabel: '${l10n.chooseIcon} $name',
                color: name == _icon
                    ? color.withValues(alpha: 0.16)
                    : c.surface3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.s),
                  side: name == _icon
                      ? BorderSide(color: color, width: 2)
                      : BorderSide.none,
                ),
                onTap: () {
                  Haptics.select();
                  setState(() => _icon = name);
                },
                child: SizedBox.square(
                  dimension: 48,
                  child: Icon(icon, color: name == _icon ? color : c.text),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        AppButton(label: l10n.save, raised: true, onPressed: _save),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = ((box.maxWidth - 6 * 48) / 5).clamp(0.0, 16.0);
      return Wrap(
        spacing: gap.floorToDouble(),
        runSpacing: 8,
        children: children,
      );
    },
  );
}
