import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/profile_remote_datasource.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../shared/models/review_model.dart';
import '../../../../shared/models/list_model.dart';

final userProfileProvider =
    StateNotifierProvider.family<UserProfileNotifier, UserProfileState, String>(
  (ref, username) {
    final dataSource = ref.read(profileRemoteDataSourceProvider);
    return UserProfileNotifier(dataSource: dataSource, username: username);
  },
);

class UserProfileState {
  final UserModel? user;
  final Map<String, dynamic>? stats;
  final List<ReviewModel> reviews;
  final List<MovieListModel> lists;
  final bool isLoading;
  final bool isFollowing;
  final String? error;

  const UserProfileState({
    this.user,
    this.stats,
    this.reviews = const [],
    this.lists = const [],
    this.isLoading = false,
    this.isFollowing = false,
    this.error,
  });

  UserProfileState copyWith({
    UserModel? user,
    Map<String, dynamic>? stats,
    List<ReviewModel>? reviews,
    List<MovieListModel>? lists,
    bool? isLoading,
    bool? isFollowing,
    String? error,
  }) {
    return UserProfileState(
      user: user ?? this.user,
      stats: stats ?? this.stats,
      reviews: reviews ?? this.reviews,
      lists: lists ?? this.lists,
      isLoading: isLoading ?? this.isLoading,
      isFollowing: isFollowing ?? this.isFollowing,
      error: error,
    );
  }
}

class UserProfileNotifier extends StateNotifier<UserProfileState> {
  final ProfileRemoteDataSource _dataSource;
  final String username;

  UserProfileNotifier({
    required ProfileRemoteDataSource dataSource,
    required this.username,
  })  : _dataSource = dataSource,
        super(const UserProfileState());

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _dataSource.getUserProfile(username),
        _dataSource.getUserStats(username),
        _dataSource.getUserReviews(username),
        _dataSource.getUserLists(username),
      ]);

      state = state.copyWith(
        user: UserModel.fromJson(results[0] as Map<String, dynamic>),
        stats: results[1] as Map<String, dynamic>?,
        reviews: (results[2] as List<dynamic>)
            .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        lists: (results[3] as List<dynamic>)
            .map((e) => MovieListModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleFollow() async {
    try {
      await _dataSource.followUser(username);
      state = state.copyWith(isFollowing: !state.isFollowing);
    } catch (_) {}
  }
}
