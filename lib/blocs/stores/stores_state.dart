import 'package:equatable/equatable.dart';

import '../../models/store.dart';

enum StoresStatus { initial, loading, loaded, failure }

/// Store names and icons for cards, chips and the detail screen.
class StoresState extends Equatable {
  const StoresState({this.status = StoresStatus.initial, this.stores = const []});

  final StoresStatus status;
  final List<Store> stores;

  /// Stores shown first in the filter chips, in this order.
  static const List<String> featuredIds = ['1', '7', '25', '11', '15'];

  /// Lookup by id; null while loading or for an unknown store.
  Store? byId(String? storeID) {
    for (final store in stores) {
      if (store.storeID == storeID) return store;
    }
    return null;
  }

  /// Active stores, featured ones (Steam, GOG, Epic, Humble, Fanatical) first.
  List<Store> get chipStores {
    final active = stores.where((s) => s.isActive).toList();
    int rank(Store s) {
      final i = featuredIds.indexOf(s.storeID);
      return i == -1 ? featuredIds.length : i;
    }

    return active..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  @override
  List<Object?> get props => [status, stores];
}
