import 'publication.dart';

class DashboardStats {
  final int totalPublications;
  final double averageCitations;
  final int mostActiveYear;
  final String topJournal;
  final String topAuthor;
  final Publication? mostInfluentialPaper;

  DashboardStats({
    required this.totalPublications,
    required this.averageCitations,
    required this.mostActiveYear,
    required this.topJournal,
    required this.topAuthor,
    this.mostInfluentialPaper,
  });

  factory DashboardStats.empty() {
    return DashboardStats(
      totalPublications: 0,
      averageCitations: 0.0,
      mostActiveYear: 0,
      topJournal: 'N/A',
      topAuthor: 'N/A',
      mostInfluentialPaper: null,
    );
  }
}
