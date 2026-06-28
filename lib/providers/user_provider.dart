import 'package:flutter/widgets.dart';
import 'package:test_case/core/constants/view_state.dart';
import 'package:test_case/core/errors/app_exception.dart';
import 'package:test_case/models/user.dart';
import 'package:test_case/repositories/user_repository.dart';

class UserProvider extends ChangeNotifier {
  final UserRepository _repo;

  UserProvider({UserRepository? repo}) : _repo = repo ?? UserRepository();

  ViewState _state = ViewState.idle;
  List<User> _users = [];
  String _errorMessage = '';
  bool _isNetworkError = false;

  ViewState get state => _state;
  List<User> get users => _users;
  String get errorMessage => _errorMessage;
  bool get isNetworkError => _isNetworkError;

  Future<void> fetchUsers() async {
    _errorMessage = '';
    _isNetworkError = false;

    _setState(ViewState.loading);

    try {
      _users = await _repo.getUsers();
      _setState(ViewState.success);
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
      _setState(ViewState.error);
    } catch (e) {
      _errorMessage = e.toString();
      _isNetworkError = false;
      _setState(ViewState.error);
    }
  }

  void _setState(ViewState state) {
    _state = state;
    notifyListeners();
  }
}
