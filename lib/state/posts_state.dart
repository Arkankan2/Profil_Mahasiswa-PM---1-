import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostsState extends ChangeNotifier {
  PostsState({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;
  List<Post> _posts = [];
  bool _isLoading = false;
  String? _error;

  List<Post> get posts => List.unmodifiable(_posts);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _posts.isEmpty;

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _posts = await _api.fetchPosts();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
