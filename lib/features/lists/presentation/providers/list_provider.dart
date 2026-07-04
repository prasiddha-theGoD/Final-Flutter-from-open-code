import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/list_remote_datasource.dart';
import '../../../../shared/models/list_model.dart';

final userListsProvider = StateNotifierProvider<UserListsNotifier, UserListsState>((ref) {
  final dataSource = ref.read(listRemoteDataSourceProvider);
  return UserListsNotifier(dataSource: dataSource);
});

class UserListsState {
  final List<MovieListModel> lists;
  final bool isLoading;
  final String? error;

  const UserListsState({
    this.lists = const [],
    this.isLoading = false,
    this.error,
  });

  UserListsState copyWith({
    List<MovieListModel>? lists,
    bool? isLoading,
    String? error,
  }) {
    return UserListsState(
      lists: lists ?? this.lists,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class UserListsNotifier extends StateNotifier<UserListsState> {
  final ListRemoteDataSource _dataSource;

  UserListsNotifier({required ListRemoteDataSource dataSource})
      : _dataSource = dataSource,
        super(const UserListsState());

  Future<void> loadUserLists() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final raw = await _dataSource.getUserLists();
      state = state.copyWith(
        lists: raw
            .map((e) => MovieListModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createList({
    required String name,
    String? description,
    bool isPrivate = false,
  }) async {
    try {
      final raw = await _dataSource.createList(
        name: name,
        description: description,
        isPrivate: isPrivate,
      );
      final newList = MovieListModel.fromJson(raw);
      state = state.copyWith(lists: [...state.lists, newList]);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteList(String id) async {
    try {
      await _dataSource.deleteList(id);
      state = state.copyWith(
        lists: state.lists.where((l) => l.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final listDetailProvider =
    StateNotifierProvider.family<ListDetailNotifier, ListDetailState, String>(
  (ref, listId) {
    final dataSource = ref.read(listRemoteDataSourceProvider);
    return ListDetailNotifier(dataSource: dataSource, listId: listId);
  },
);

class ListDetailState {
  final MovieListModel? list;
  final List<dynamic> movies;
  final bool isLoading;
  final String? error;

  const ListDetailState({
    this.list,
    this.movies = const [],
    this.isLoading = false,
    this.error,
  });

  ListDetailState copyWith({
    MovieListModel? list,
    List<dynamic>? movies,
    bool? isLoading,
    String? error,
  }) {
    return ListDetailState(
      list: list ?? this.list,
      movies: movies ?? this.movies,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ListDetailNotifier extends StateNotifier<ListDetailState> {
  final ListRemoteDataSource _dataSource;
  final String listId;

  ListDetailNotifier({
    required ListRemoteDataSource dataSource,
    required this.listId,
  })  : _dataSource = dataSource,
        super(const ListDetailState());

  Future<void> loadListDetail() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final raw = await _dataSource.getListDetail(listId);
      state = state.copyWith(
        list: MovieListModel.fromJson(raw),
        movies: (raw['movies'] as List<dynamic>?) ?? [],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
