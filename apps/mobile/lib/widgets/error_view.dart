import 'package:flutter/material.dart';

import '../data/api_exception.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../util/api_errors.dart';
import 'empty_state.dart';

/// A request failed: says why and offers to try again.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offline = error.failure == ApiFailure.unreachable;
    return Center(
      child: SingleChildScrollView(
        child: EmptyState(
          icon: offline ? AppIcons.cloudOff : AppIcons.error,
          error: !offline,
          title: offline ? l10n.offlineTitle : l10n.loadFailed,
          body: offline ? l10n.offlineBody : apiErrorMessage(l10n, error),
          action: l10n.retry,
          onAction: onRetry,
        ),
      ),
    );
  }
}
