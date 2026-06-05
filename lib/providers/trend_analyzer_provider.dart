import 'package:flutter/foundation.dart';
import '../models/publication.dart';
import '../models/author.dart';
import '../models/journal.dart';
import '../models/dashboard_stats.dart';
import '../services/openalex_api_service.dart';

class TrendAnalyzerProvider with ChangeNotifier {
  final OpenAlexApiService _apiService = OpenAlexApiService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Publication> _publications = [];
  String _currentQuery = '';

  // Computed and aggregated state
  DashboardStats _dashboardStats = DashboardStats.empty();
  List<Publication> _topPublications = [];
  List<Journal> _topJournals = [];
  List<Author> _topAuthors = [];
  List<MapEntry<int, int>> _yearlyTrend = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Publication> get publications => _publications;
  String get currentQuery => _currentQuery;
  DashboardStats get dashboardStats => _dashboardStats;
  List<Publication> get topPublications => _topPublications;
  List<Journal> get topJournals => _topJournals;
  List<Author> get topAuthors => _topAuthors;
  List<MapEntry<int, int>> get yearlyTrend => _yearlyTrend;

  /// Performs topic keyword search through the API and computes trend aggregates.
  Future<void> searchTopic(String query) async {
    if (query.trim().isEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await _apiService.fetchPublications(query);
      _publications = results;
      _currentQuery = query;

      if (results.isEmpty) {
        _errorMessage = 'No publications found for "$query".';
        _resetAggregates();
      } else {
        _computeAggregates();
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      _resetAggregates();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Resets state back to starting empty values.
  void clearSearch() {
    _publications = [];
    _currentQuery = '';
    _errorMessage = null;
    _resetAggregates();
    notifyListeners();
  }

  void _resetAggregates() {
    _dashboardStats = DashboardStats.empty();
    _topPublications = [];
    _topJournals = [];
    _topAuthors = [];
    _yearlyTrend = [];
  }

  void _computeAggregates() {
    // 1. Top Publications (Ranked by citations count descending)
    final sortedByCitations = List<Publication>.from(_publications)
      ..sort((a, b) => b.citationCount.compareTo(a.citationCount));
    _topPublications = sortedByCitations;

    // 2. Average Citation Count
    double totalCitations = 0;
    for (var pub in _publications) {
      totalCitations += pub.citationCount;
    }
    final avgCitations = _publications.isEmpty ? 0.0 : totalCitations / _publications.length;

    // 3. Top Journals Ranking
    final Map<String, int> journalCounts = {};
    for (var pub in _publications) {
      final name = pub.journalName;
      journalCounts[name] = (journalCounts[name] ?? 0) + 1;
    }

    _topJournals = journalCounts.entries
        .map((e) => Journal(name: e.key, paperCount: e.value))
        .toList()
      ..sort((a, b) => b.paperCount.compareTo(a.paperCount));

    final String topJournalName = _topJournals.isNotEmpty ? _topJournals.first.name : 'N/A';

    // 4. Top Contributing Authors
    final Map<String, int> authorPaperCounts = {};
    final Map<String, int> authorCitations = {};
    for (var pub in _publications) {
      for (var authorName in pub.authors) {
        if (authorName.toLowerCase() == 'unknown author') continue;
        authorPaperCounts[authorName] = (authorPaperCounts[authorName] ?? 0) + 1;
        authorCitations[authorName] = (authorCitations[authorName] ?? 0) + pub.citationCount;
      }
    }

    if (authorPaperCounts.isEmpty) {
      authorPaperCounts['Unknown Author'] = _publications.length;
      authorCitations['Unknown Author'] = totalCitations.toInt();
    }

    _topAuthors = authorPaperCounts.entries
        .map((e) => Author(
              name: e.key,
              paperCount: e.value,
              totalCitations: authorCitations[e.key] ?? 0,
            ))
        .toList()
      ..sort((a, b) => b.paperCount.compareTo(a.paperCount));

    final String topAuthorName = _topAuthors.isNotEmpty ? _topAuthors.first.name : 'N/A';

    // 5. Activity over Time (Yearly Trend)
    final Map<int, int> yearCounts = {};
    for (var pub in _publications) {
      if (pub.publicationYear > 0) {
        yearCounts[pub.publicationYear] = (yearCounts[pub.publicationYear] ?? 0) + 1;
      }
    }

    int mostActiveYr = 0;
    int maxYearCount = -1;
    yearCounts.forEach((year, count) {
      if (count > maxYearCount) {
        maxYearCount = count;
        mostActiveYr = year;
      }
    });

    final List<int> sortedYears = yearCounts.keys.toList()..sort();
    if (sortedYears.isNotEmpty) {
      final minYear = sortedYears.first;
      final maxYear = sortedYears.last;

      final List<MapEntry<int, int>> trend = [];
      // Pad missing years if span is small (<= 20 years) to create a continuous curve.
      // Otherwise, keep only existing years to avoid massive chart scroll spans.
      if (maxYear - minYear <= 20) {
        for (int y = minYear; y <= maxYear; y++) {
          trend.add(MapEntry(y, yearCounts[y] ?? 0));
        }
      } else {
        for (var y in sortedYears) {
          trend.add(MapEntry(y, yearCounts[y]!));
        }
      }
      _yearlyTrend = trend;
    } else {
      _yearlyTrend = [];
    }

    // 6. Most Influential Paper (top-cited)
    final mostInfluential = _topPublications.isNotEmpty ? _topPublications.first : null;

    // Package stats
    _dashboardStats = DashboardStats(
      totalPublications: _publications.length,
      averageCitations: avgCitations,
      mostActiveYear: mostActiveYr,
      topJournal: topJournalName,
      topAuthor: topAuthorName,
      mostInfluentialPaper: mostInfluential,
    );
  }
}
