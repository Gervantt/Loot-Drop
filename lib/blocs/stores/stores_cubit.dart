import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_exception.dart';
import '../../repositories/deals_repository.dart';
import 'stores_state.dart';

export 'stores_state.dart';

/// Loads the store list once per app start.
class StoresCubit extends Cubit<StoresState> {
  StoresCubit(this._repository) : super(const StoresState());

  final DealsRepository _repository;

  Future<void> load() async {
    if (state.status == StoresStatus.loading || state.status == StoresStatus.loaded) return;
    // UI: cards show a letter tile instead of the store name for now.
    emit(StoresState(status: StoresStatus.loading, stores: state.stores));
    try {
      final stores = await _repository.fetchStores();
      if (isClosed) return;
      // UI: store names/icons appear on cards; store chips appear in the filter row.
      emit(StoresState(status: StoresStatus.loaded, stores: stores));
    } on ApiException {
      if (isClosed) return;
      // UI: keeps letter tiles and only the "All" chip; load() can be called again.
      emit(StoresState(status: StoresStatus.failure, stores: state.stores));
    }
  }
}
