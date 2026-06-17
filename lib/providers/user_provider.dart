import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/user_model.dart';
import '../data/repositories/user_repository.dart';

class UserListState {
  final List<UserModel> users;
  final bool loading;
  final String? error;

  const UserListState({
    this.users = const [],
    this.loading = false,
    this.error,
  });

  UserListState copyWith({
    List<UserModel>? users,
    bool? loading,
    String? error,
  }) {
    return UserListState(
      users: users ?? this.users,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

class UserListNotifier extends StateNotifier<UserListState> {
  final UserRepository _repository;

  UserListNotifier(this._repository) : super(const UserListState());

  Future<void> loadUsuarios({int? rolId, int? especialidadId}) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final users = await _repository.getUsuarios(
        rolId: rolId,
        especialidadId: especialidadId,
      );
      state = UserListState(users: users);
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: 'Error al cargar usuarios',
      );
    }
  }

  Future<void> crearUsuario({
    required String nombres,
    required String email,
    required String password,
    required String cargo,
    required String piso,
    required String oficina,
    required int rolId,
    int? especialidadId,
  }) async {
    try {
      await _repository.crearUsuario(
        nombres: nombres,
        email: email,
        password: password,
        cargo: cargo,
        piso: piso,
        oficina: oficina,
        rolId: rolId,
        especialidadId: especialidadId,
      );
      await loadUsuarios();
    } catch (e) {
      state = state.copyWith(error: 'Error al crear usuario');
    }
  }

  Future<void> editarUsuario(String id,
      {String? nombres,
      String? cargo,
      String? piso,
      String? oficina,
      bool? activo}) async {
    try {
      await _repository.editarUsuario(id,
          nombres: nombres,
          cargo: cargo,
          piso: piso,
          oficina: oficina,
          activo: activo);
      await loadUsuarios();
    } catch (e) {
      state = state.copyWith(error: 'Error al editar usuario');
    }
  }

  Future<void> desactivarUsuario(String id) async {
    try {
      await _repository.desactivarUsuario(id);
      await loadUsuarios();
    } catch (e) {
      state = state.copyWith(error: 'Error al desactivar usuario');
    }
  }

}

final userListProvider =
    StateNotifierProvider<UserListNotifier, UserListState>((ref) {
  final repository = ref.read(userRepositoryProvider);
  return UserListNotifier(repository);
});
