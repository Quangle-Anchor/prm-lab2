import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/trend_analyzer_provider.dart';
import '../widgets/trend_line_chart.dart';
import '../widgets/journal_bar_chart.dart';
import 'publication_detail_screen.dart';
import '../models/author.dart';
import '../models/publication.dart';

class TrendAnalysisScreen extends StatelessWidget {
  final Function(int) onNavigateToSearch;

  const TrendAnalysisScreen({
    super.key,
    required this.onNavigateToSearch,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A), // Slate-900
        appBar: AppBar(
          title: Text(
            'Trend Analysis',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white),
          ),
          backgroundColor: const Color(0xFF1E293B), // Slate-800
          elevation: 0,
          bottom: TabBar(
            indicatorColor: const Color(0xFF0D9488), // Teal-600
            labelColor: const Color(0xFF2DD4BF), // Teal-400
            unselectedLabelColor: const Color(0xFF94A3B8),
            labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14),
            unselectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w500, fontSize: 14),
            tabs: const [
              Tab(
                icon: Icon(Icons.show_chart_rounded, size: 20),
                text: 'Trends & Charts',
              ),
              Tab(
                icon: Icon(Icons.emoji_events_rounded, size: 20),
                text: 'Top Rankings',
              ),
            ],
          ),
        ),
        body: Consumer<TrendAnalyzerProvider>(
          builder: (context, provider, child) {
            if (provider.publications.isEmpty) {
              return _buildEmptyState(context);
            }

            return TabBarView(
              children: [
                _buildChartsTab(provider),
                _buildRankingsTab(context, provider),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildChartsTab(TrendAnalyzerProvider provider) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Line Chart Container
            _buildChartCard(
              title: 'Activity Over Time',
              subtitle: 'Number of publications per year',
              icon: Icons.trending_up_rounded,
              iconColor: const Color(0xFF2DD4BF),
              child: SizedBox(
                height: 220,
                child: TrendLineChart(trendData: provider.yearlyTrend),
              ),
            ),
            const SizedBox(height: 16),

            // Bar Chart Container
            _buildChartCard(
              title: 'Top Research Journals',
              subtitle: 'Journals contributing the most publications',
              icon: Icons.pie_chart_rounded,
              iconColor: const Color(0xFF6366F1),
              child: JournalBarChart(journals: provider.topJournals),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildRankingsTab(BuildContext context, TrendAnalyzerProvider provider) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Authors
            _buildSectionHeader('Top Contributing Authors', Icons.people_rounded),
            const SizedBox(height: 10),
            _buildAuthorsList(provider.topAuthors),
            
            const SizedBox(height: 24),
            
            // Top Papers
            _buildSectionHeader('Top Influential Papers', Icons.star_rounded),
            const SizedBox(height: 10),
            _buildPapersList(context, provider.topPublications),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2DD4BF), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildAuthorsList(List<Author> authors) {
    final displayList = authors.take(5).toList();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: displayList.length,
        separatorBuilder: (context, index) => const Divider(color: Color(0xFF334155), height: 1),
        itemBuilder: (context, index) {
          final author = displayList[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildRankBadge(index + 1),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        author.name,
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Total Citations: ${author.totalCitations}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D9488).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${author.paperCount} papers',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2DD4BF),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPapersList(BuildContext context, List<Publication> papers) {
    final displayList = papers.take(5).toList();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: displayList.length,
        separatorBuilder: (context, index) => const Divider(color: Color(0xFF334155), height: 1),
        itemBuilder: (context, index) {
          final paper = displayList[index];
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PublicationDetailScreen(publication: paper),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRankBadge(index + 1),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          paper.title,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              paper.publicationYear > 0 ? paper.publicationYear.toString() : 'N/A',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text('•', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                paper.journalName,
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: const Color(0xFF64748B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Icon(Icons.format_quote_rounded, size: 14, color: Color(0xFFF59E0B)),
                      Text(
                        '${paper.citationCount}',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRankBadge(int rank) {
    Color badgeColor;
    Color textColor = Colors.white;

    switch (rank) {
      case 1:
        badgeColor = const Color(0xFFF59E0B); // Gold
        textColor = const Color(0xFF78350F);
        break;
      case 2:
        badgeColor = const Color(0xFF94A3B8); // Silver
        textColor = const Color(0xFF1E293B);
        break;
      case 3:
        badgeColor = const Color(0xFFB45309); // Bronze
        textColor = const Color(0xFFFEF3C7);
        break;
      default:
        badgeColor = const Color(0xFF334155); // Slate
        textColor = const Color(0xFF94A3B8);
    }

    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: badgeColor,
        shape: BoxShape.circle,
      ),
      child: Text(
        rank.toString(),
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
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
                  Icons.insert_chart_outlined_rounded,
                  size: 48,
                  color: Color(0xFF6366F1),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Trend Analytics & Charts',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Search for topics in the Search tab to generate trends charts and author rankings.',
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
                label: const Text('Go to Search'),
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
