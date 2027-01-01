import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../util/money_format.dart';
import 'category_tile.dart';
import 'progress_bar.dart';

/// What a [TransactionRow] shows the amount as.
enum AmountTone {
  /// spent, or an ordinary amount
  normal,

  /// money coming in: green
  income,

  estimate,
}

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: child,
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      onTap: semanticLabel == null ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: onTap == null
            ? content
            : Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.m),
                  onTap: onTap,
                  child: content,
                ),
              ),
      ),
    );
  }
}

class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.details,
    required this.amount,
    required this.spokenAmount,
    this.meta,
    this.tone = AmountTone.normal,
    this.planned = false,
    this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String details;
  final String amount;
  final String spokenAmount;
  final String? meta;
  final AmountTone tone;
  final bool planned;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final large = largeText(context);
    final amountText = Text(
      amount,
      style: AppType.amount1.copyWith(
        color: switch (tone) {
          AmountTone.normal => c.text,
          AmountTone.income => c.positive,
          AmountTone.estimate => c.warning,
        },
      ),
    );
    final metaText = meta == null
        ? null
        : Text(meta!, style: AppType.caption.copyWith(color: c.textTertiary));
    return Opacity(
      opacity: planned ? 0.64 : 1,
      child: ListRow(
        onTap: onTap,
        semanticLabel: [
          title,
          if (details.isNotEmpty) details,
          spokenAmount,
          ?meta,
        ].join(', '),
        child: Row(
          children: [
            CategoryTile(color: color, icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: large ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body1Strong.copyWith(color: c.text),
                  ),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      details,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                  if (large) ...[amountText, ?metaText],
                ],
              ),
            ),
            if (!large) ...[
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [amountText, ?metaText],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EnvelopeRow extends StatelessWidget {
  const EnvelopeRow({
    super.key,
    required this.color,
    required this.icon,
    required this.name,
    required this.spentMinor,
    required this.planMinor,
    this.pace,
    this.note,
    this.onTap,
  });

  final Color color;
  final IconData icon;
  final String name;
  final int spentMinor;
  final int planMinor;
  final double? pace;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final planned = planMinor > 0;
    final left = planMinor - spentMinor;
    final level = budgetLevel(spentMinor, planMinor);
    final percent = planned ? (spentMinor * 100 / planMinor).round() : null;
    final (String status, Color tone, IconData? sign) = !planned
        ? (
            spentMinor > 0
                ? l10n.overBy(formatShort(spentMinor))
                : l10n.noPlanYet,
            spentMinor > 0 ? c.danger : c.textSecondary,
            spentMinor > 0 ? AppIcons.error : null,
          )
        : left < 0
        ? (l10n.overBy(formatShort(-left)), c.danger, AppIcons.error)
        : left == 0
        ? (l10n.planUsedUp, c.warning, AppIcons.warning)
        : level == BudgetLevel.near
        ? (l10n.leftAmount(formatShort(left)), c.warning, AppIcons.warning)
        : (l10n.leftAmount(formatShort(left)), c.text, null);
    final spokenStatus = left < 0
        ? l10n.overBy(spokenMinor(-left))
        : left == 0 && planned
        ? l10n.planUsedUp
        : l10n.leftAmount(spokenMinor(left));
    return ListRow(
      onTap: onTap,
      semanticLabel: [
        name,
        l10n.spentOfPlan(spokenMinor(spentMinor), spokenMinor(planMinor)),
        spokenStatus,
        if (percent != null) '$percent%',
        if (note != null && note!.isNotEmpty) note!,
      ].join(', '),
      child: Row(
        children: [
          CategoryTile(color: color, icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.body1Strong.copyWith(color: c.text),
                      ),
                    ),
                    if (percent != null)
                      Text(
                        '$percent%',
                        style: AppType.label2.copyWith(color: c.textSecondary),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                BudgetBar(
                  fraction: planned
                      ? spentMinor / planMinor
                      : (spentMinor > 0 ? 1 : 0),
                  level: level,
                  pace: planned ? pace : null,
                ),
                const SizedBox(height: 5),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      l10n.spentOfPlan(
                        formatBare(spentMinor),
                        formatShort(planMinor),
                      ),
                      style: AppType.caption.copyWith(color: c.textSecondary),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (sign != null) ...[
                          Icon(sign, size: 16, fill: 1, color: tone),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            status,
                            style: AppType.label2.copyWith(color: tone),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (note != null && note!.isNotEmpty)
                  Text(
                    note!,
                    style: AppType.caption.copyWith(color: c.textTertiary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
