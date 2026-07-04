import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/feed_remote_datasource.dart';
import '../../../../shared/models/activity_model.dart';

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  final dataSource = ref.read(feedRemoteDataSourceProvider);
  return FeedNotifier(dataSource: dataSource);
});

class FeedState {
  final List<ActivityModel> activities;
  final bool isLoading;
  final String? error;

  const FeedState({
    this.activities = const [],
    this.isLoading = false,
    this.error,
  });

  FeedState copyWith({
    List<ActivityModel>? activities,
    bool? isLoading,
    String? error,
  }) {
    return FeedState(
      activities: activities ?? this.activities,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class FeedNotifier extends StateNotifier<FeedState> {
  final FeedRemoteDataSource _dataSource;

  FeedNotifier({required FeedRemoteDataSource dataSource})
      : _dataSource = dataSource,
        super(const FeedState());

  Future<void> loadFeed() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final raw = await _dataSource.getActivityFeed();
      state = state.copyWith(
        activities: raw
            .map((e) => ActivityModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
