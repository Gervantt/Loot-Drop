import 'package:equatable/equatable.dart';

import '../../models/watch_item.dart';

enum WatchlistAction { added, removed }

/// The last add/remove, kept so the UI can offer Undo.
class WatchlistChange extends Equatable {
  const WatchlistChange(this.action, this.item, this.index);

  final WatchlistAction action;
  final WatchItem item;

  /// Where the item was, so Undo puts it back in the same place.
  final int index;

  @override
  List<Object?> get props => [action, item, index];
}

/// Saved games, newest first.
class WatchlistState extends Equatable {
  const WatchlistState({this.items = const [], this.lastChange});

  final List<WatchItem> items;
  final WatchlistChange? lastChange;

  /// Shown on the navigation badge.
  int get count => items.length;

  /// Games that got cheaper since they were saved.
  int get droppedCount => items.where((item) => item.priceDropped).length;

  bool contains(String gameID) => items.any((item) => item.gameID == gameID);

  @override
  List<Object?> get props => [items, lastChange];
}
