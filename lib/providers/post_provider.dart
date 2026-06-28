import 'package:flutter/material.dart';
import 'package:test_case/core/constants/view_state.dart';
import 'package:test_case/core/errors/app_exception.dart';
import 'package:test_case/models/post.dart';
import 'package:test_case/repositories/post_repository.dart';

class PostProvider extends ChangeNotifier {
  final PostRepository _repo;

  PostProvider({PostRepository? repo}) : _repo = repo ?? PostRepository();

  ViewState _state = ViewState.idle;
  List<Post> _posts = [];
  String _errorMessage = '';
  bool _isNetworkError = false;

  final Map<int, List<Post>> _userPostsCache = {};

  ViewState get state => _state;
  List<Post> get posts => _posts;
  String get errorMessage => _errorMessage;
  bool get isNetworkError => _isNetworkError;

  Future<void> fetchPosts(int userId, {bool forceRefresh = false}) async {
    _clearError();
    _setState(ViewState.loading);
    notifyListeners();
    
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      if (!forceRefresh && _userPostsCache.containsKey(userId)) {
        _posts = _userPostsCache[userId]!;
        _setState(ViewState.success);
        notifyListeners();
        return;
      }

      _posts = await _repo.getPostByUser(userId);
      _userPostsCache[userId] = _posts;
      
      _setState(ViewState.success);
      notifyListeners();
    } on AppException catch (e) {
      _handleException(e);
    } catch (e) {
      _handleUnknownError(e);
    }
  }

  // Optimistic UI
  // Create
  Future<void> createPost(Post post) async {
    _clearError();

    final tempPost = Post(
      id: DateTime.now().millisecondsSinceEpoch,
      userId: post.userId,
      title: post.title,
      body: post.body,
    );

    _posts.insert(0, tempPost);
    notifyListeners();

    try {
      final createdPost = await _repo.createPost(post);

      final index = _posts.indexWhere((p) => p.id == tempPost.id);

      if (index != -1) {
        _posts[index] = createdPost;
        notifyListeners();
      }
    } on AppException catch (e) {
      _posts.removeWhere((p) => p.id == tempPost.id);

      _handleException(e);
      notifyListeners();
    } catch (e) {
      _posts.removeWhere((p) => p.id == tempPost.id);

      _handleUnknownError(e);
      notifyListeners();
    }
  }

  // Update
  Future<void> updatePost(Post updatedPost) async {
    _clearError();

    final index = _posts.indexWhere((p) => p.id == updatedPost.id);

    if (index == -1) return;

    _posts[index] = updatedPost;
    notifyListeners();

    try {
      final serverPost = await _repo.updatePost(updatedPost);
      _posts[index] = serverPost;
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Delete
  Future<void> deletePost(int postId) async {
    _clearError();

    final index = _posts.indexWhere((p) => p.id == postId);

    if (index == -1) return;

    final deletedPost = _posts[index];

    _posts.removeAt(index);
    notifyListeners();

    try {
      await _repo.deletePost(postId);
    } on AppException catch (e) {
      _posts.insert(index, deletedPost);
      _handleException(e);
      notifyListeners();
    } catch (e) {
      _posts.insert(index, deletedPost);
      _handleUnknownError(e);
      notifyListeners();
    }
  }

  void _clearError() {
    _errorMessage = '';
    _isNetworkError = false;
  }

  void _handleException(AppException e) {
    _errorMessage = e.message;
    _isNetworkError = e.isNetworkError;
    _setState(ViewState.error);
  }

  void _handleUnknownError(Object e) {
    _errorMessage = e.toString();
    _isNetworkError = false;
    _setState(ViewState.error);
  }

  void _setState(ViewState state) {
    _state = state;
  }
}
