import 'package:flutter/material.dart';

import '../api/api_exception.dart';

/// Loading indicator shown while data is being fetched.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message!, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}

/// Empty state shown when there is no data to display.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    this.message,
    this.iconData,
    this.actionLabel,
    this.onAction,
  });

  final String? message;
  final IconData? iconData;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            iconData ?? Icons.inbox_outlined,
            size: 56,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            message ?? 'Nothing here yet',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// Error state with a readable message and a retry action.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.exception,
    required this.onRetry,
    this.retryLabel = 'Retry',
  });

  final ApiException exception;
  final VoidCallback onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 56, color: colors.error),
            const SizedBox(height: 16),
            Text(
              _messageFor(exception),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      ),
    );
  }

  static String _messageFor(ApiException exception) => switch (exception) {
    OfflineException() =>
      'No internet connection. Check your connection and try again.',
    ApiTimeoutException() => 'The request took too long. Please try again.',
    UnauthorizedException() =>
      'Your session has expired. Please sign in again.',
    RateLimitException(:final retryAfter) =>
      retryAfter == null
          ? 'Too many requests. Please try again later.'
          : 'Too many requests. Try again in ${retryAfter.inSeconds} seconds.',
    BadResponseException() => 'The server sent data we could not read.',
    HttpStatusException(:final statusCode) when statusCode >= 500 =>
      'The service is temporarily unavailable. Please try again later.',
    HttpStatusException() =>
      'The request could not be completed. Please try again.',
  };
}

/// Indicates that displayed cached data may be out of date.
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: colors.onTertiaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'This information may be out of date.',
                style: TextStyle(color: colors.onTertiaryContainer),
              ),
            ),
            TextButton(onPressed: onRefresh, child: const Text('Refresh')),
          ],
        ),
      ),
    );
  }
}
