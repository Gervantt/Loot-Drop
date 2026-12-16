import 'dart:async';

import 'package:equatable/equatable.dart';

/// Everything the Deals screen can ask DealsBloc to do.
sealed class DealsEvent extends Equatable {
  const DealsEvent();

  @override
  List<Object?> get props => const [];
}

/// Screen opened: load the first page.
final class DealsStarted extends DealsEvent {
  const DealsStarted();
}

/// Pull-to-refresh. [completer] finishes when the reload is done, so
/// RefreshIndicator knows when to hide its spinner.
final class DealsRefreshed extends DealsEvent {
  DealsRefreshed({Completer<void>? completer}) : completer = completer ?? Completer<void>();

  final Completer<void> completer;
}

/// The list was scrolled near its end: append the next page.
final class DealsNextPageRequested extends DealsEvent {
  const DealsNextPageRequested();
}

/// Retry button on the error view or the offline banner.
final class DealsRetryPressed extends DealsEvent {
  const DealsRetryPressed();
}
