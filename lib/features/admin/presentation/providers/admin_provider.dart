import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/admin_remote_datasource.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../shared/models/review_model.dart';

final adminProvider = StateNotifierProvider<AdminNotifier, AdminState>((ref) {
  final dataSource = ref.read(adminRemoteDataSourceProvider);
  return AdminNotifier(dataSource: dataSource);
});

class AdminState {
  final Map<String, dynamic>? stats;
  final List<UserModel> users;
  final List<ReviewModel> reviews;
  final List<ReviewModel> flaggedReviews;
  final bool isLoading;
  final String? error;

  const AdminState({
    this.stats,
    this.users = const [],
    this.reviews = const [],
    this.flaggedReviews = const [],
    this.isLoading = false,
    this.error,
  });

  AdminState copyWith({
    Map<String, dynamic>? stats,
    List<UserModel>? users,
    List<ReviewModel>? reviews,
    List<ReviewModel>? flaggedReviews,
    bool? isLoading,
    String? error,
  }) {
    return AdminState(
      stats: stats ?? this.stats,
      users: users ?? this.users,
      reviews: reviews ?? this.reviews,
      flaggedReviews: flaggedReviews ?? this.flaggedReviews,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AdminNotifier extends StateNotifier<AdminState> {
  final AdminRemoteDataSource _dataSource;

  AdminNotifier({required AdminRemoteDataSource dataSource})
      : _dataSource = dataSource,
        super(const AdminState());

  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _dataSource.getStats(),
        _dataSource.getUsers(),
        _dataSource.getReviews(),
        _dataSource.getFlaggedReviews(),
      ]);

      state = state.copyWith(
        stats: results[0] as Map<String, dynamic>,
        users: (results[1] as List<dynamic>)
            .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        reviews: (results[2] as List<dynamic>)
            .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        flaggedReviews: (results[3] as List<dynamic>)
            .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateUserRole(String userId, String role) async {
    try {
      await _dataSource.updateUserRole(userId, role);
      await loadDashboard();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> banUser(String userId) async {
    try {
      await _dataSource.banUser(userId);
      await loadDashboard();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}
