import 'package:flutter/foundation.dart';
import 'package:garbanzo_ai/core/guarded_state.dart';
import 'package:garbanzo_ai/features/chat/models/search_result.dart';
import 'package:garbanzo_ai/features/chat/services/search_service.dart';

class SearchProvider extends ChangeNotifier with GuardedStateMixin {
  SearchProvider({SearchService? service})
    : _searchService = service ?? SearchService.instance;

  final SearchService _searchService;

  String _searchQuery = '';
  SearchResults? _results;
  int _currentPage = 1;

  String get searchQuery => _searchQuery;
  SearchResults? get results => _results;
  int get currentPage => _currentPage;

  bool get hasResults => _results != null && _results!.items.isNotEmpty;
  bool get hasMore => _results?.hasMore ?? false;
  int get totalResults => _results?.total ?? 0;

  Future<void> search(String query, {int page = 1}) async {
    _searchQuery = query;
    _currentPage = page;
    final found = await runGuarded(
      'Failed to search conversations',
      () => _searchService.searchConversations(query: query, page: page),
    );
    if (found != null) {
      _results = found;
    }
  }

  Future<void> nextPage() async {
    if (!hasMore) return;
    await search(_searchQuery, page: _currentPage + 1);
  }

  Future<void> previousPage() async {
    if (_currentPage <= 1) return;
    await search(_searchQuery, page: _currentPage - 1);
  }

  void clearSearch() {
    _searchQuery = '';
    _results = null;
    _currentPage = 1;
    clearError();
    notifyListeners();
  }
}
