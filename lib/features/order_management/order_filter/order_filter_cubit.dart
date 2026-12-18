import 'package:flutter_bloc/flutter_bloc.dart';

import '../order_management_state.dart';
import 'order_filter_state.dart';

class OrderFilterCubit extends Cubit<OrderFilterState> {
  OrderFilterCubit({this.fixedBranch})
    : super(OrderFilterState(branch: fixedBranch ?? 'All branches'));

  final String? fixedBranch;

  void statusChanged(OrderFilter status) {
    emit(state.copyWith(status: status));
  }

  void channelChanged(SalesChannelFilter channel) {
    if (channel == SalesChannelFilter.all) {
      emit(state.copyWith(channels: const {SalesChannelFilter.all}));
      return;
    }

    final channels = {...state.channels}..remove(SalesChannelFilter.all);
    if (!channels.add(channel)) channels.remove(channel);
    emit(
      state.copyWith(
        channels: channels.isEmpty ? const {SalesChannelFilter.all} : channels,
      ),
    );
  }

  void branchChanged(String branch) {
    if (fixedBranch != null) return;
    emit(state.copyWith(branch: branch));
  }

  void dateRangeChanged(OrderDateRange dateRange) {
    emit(state.copyWith(dateRange: dateRange));
  }

  void reset() {
    emit(OrderFilterState(branch: fixedBranch ?? 'All branches'));
  }
}
