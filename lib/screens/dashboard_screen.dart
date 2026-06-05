import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/trend_analyzer_provider.dart';
import '../widgets/statistic_card.dart';
import '../models/publication.dart';
import 'publication_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final Function(int) onNavigateToSearch;

  const DashboardScreen({
    super.key,
    required this.onNavigateToSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Slate-900
      appBar: AppBar(
        title: Text(
          'Research Dashboard',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E293B), // Slate-800
        elevation: 0,
      ),
      body: Consumer<TrendAnalyzerProvider>(
        builder: (context, provider, child) {
          final hasData = provider.publications.isNotEmpty;

          if (!hasData) {
            return _buildEmptyState(context);
          }

          final stats = provider.dashboardStats;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Topic Banner
                  _buildTopicBanner(provider.currentQuery),
                  const SizedBox(height: 20),

                  // Section Title
                  Text(
                    'Key Insights',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Metrics Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      StatisticCard(
                        title: 'Total Papers',
                        value: stats.totalPublications.toString(),
                        icon: Icons.description_rounded,
                        iconColor: const Color(0xFF06B6D4), // Cyan
                        subtitle: 'in current analysis',
                      ),
                      StatisticCard(
                        title: 'Avg. Citations',
                        value: stats.averageCitations.toStringAsFixed(1),
                        icon: Icons.format_quote_rounded,
                        iconColor: const Color(0xFFF59E0B), // Amber
                        subtitle: 'citations per paper',
                      ),
                      StatisticCard(
                        title: 'Active Year',
                        value: stats.mostActiveYear > 0 ? stats.mostActiveYear.toString() : 'N/A',
                        icon: Icons.calendar_today_rounded,
                        iconColor: const Color(0xFF6366F1), // Indigo
                        subtitle: 'peak publication year',
                      ),
                      StatisticCard(
                        title: 'Top Journal',
                        value: stats.topJournal,
                        icon: Icons.menu_book_rounded,
                        iconColor: const Color(0xFF0D9488), // Teal
                        subtitle: 'most active venue',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Top Author card (Spans full width for readability of names)
                  StatisticCard(
                    title: 'Top Contributing Author',
                    value: stats.topAuthor,
                    icon: Icons.person_rounded,
                    iconColor: const Color(0xFFEC4899), // Pink
                    subtitle: 'author with most papers in topic',
                  ),
                  const SizedBox(height: 24),

                  // Most Influential Paper Section
                  if (stats.mostInfluentialPaper != null) ...[
                    Text(
                      'Most Influential Paper',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfluentialPaperCard(context, stats.mostInfluentialPaper!),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopicBanner(String query) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1B4B), Color(0xFF1E293B)], // Indigo-950 to Slate-800
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF4338CA).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Analyzing Topic',
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF818CF8), // Indigo-400
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            query,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfluentialPaperCard(BuildContext context, Publication paper) {
    String authorsText = paper.authors.join(', ');
    if (paper.authors.length > 3) {
      authorsText = '${paper.authors.take(3).join(', ')} et al.';
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFD97706), // Amber-600 border for prominence
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD97706).withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PublicationDetailScreen(publication: paper),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                          const SizedBox(width: 4),
                          Text(
                            'Highest Citations',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFF59E0B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      paper.publicationYear > 0 ? paper.publicationYear.toString() : 'N/A',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  paper.title,
                  style: GoogleFonts.outfit(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  authorsText,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: const Color(0xFFCBD5E1),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  paper.journalName,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(color: Color(0xFF334155), height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.format_quote_rounded, size: 20, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 6),
                        Text(
                          '${paper.citationCount} Citations',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          'Read Abstract',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF38BDF8),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 10, color: Color(0xFF38BDF8)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF334155),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.analytics_outlined,
                  size: 48,
                  color: Color(0xFF0D9488),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Trend Analyzer Dashboard',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Get comprehensive insights into publication volumes, average citation impact, contributing journals, and authors.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF94A3B8),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () => onNavigateToSearch(1), // Index of Search screen
                icon: const Icon(Icons.search_rounded, size: 18),
                label: const Text('Start Searching'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
