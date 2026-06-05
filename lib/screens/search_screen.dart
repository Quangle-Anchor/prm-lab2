import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/trend_analyzer_provider.dart';
import '../widgets/publication_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch(BuildContext context) {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      FocusScope.of(context).unfocus();
      context.read<TrendAnalyzerProvider>().searchTopic(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Slate-900
      appBar: AppBar(
        title: Text(
          'Topic Search',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E293B), // Slate-800
        elevation: 0,
        actions: [
          Consumer<TrendAnalyzerProvider>(
            builder: (context, provider, child) {
              if (provider.publications.isNotEmpty || provider.currentQuery.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.clear_all_rounded, color: Colors.white70),
                  tooltip: 'Clear Results',
                  onPressed: () {
                    _searchController.clear();
                    provider.clearSearch();
                  },
                );
              }
              return const SizedBox.shrink();
            },
          )
        ],
      ),
      body: Column(
        children: [
          // Search Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: const Color(0xFF1E293B), // Slate-800
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A), // Slate-900
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 15),
                      cursorColor: const Color(0xFF0D9488),
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _handleSearch(context),
                      decoration: InputDecoration(
                        hintText: 'Enter topic (e.g. quantum computing)',
                        hintStyle: GoogleFonts.inter(color: const Color(0xFF64748B), fontSize: 14),
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8)),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _handleSearch(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D9488), // Teal-600
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
              ],
            ),
          ),

          // Main Results view
          Expanded(
            child: Consumer<TrendAnalyzerProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF06B6D4)),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Searching OpenAlex database...',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF94A3B8),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.errorMessage != null) {
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.5)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 40,
                              color: Color(0xFFEF4444),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Search Failed',
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              provider.errorMessage!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => _handleSearch(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.15),
                                foregroundColor: const Color(0xFFEF4444),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
                                ),
                              ),
                              child: const Text('Try Again'),
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                }

                if (provider.publications.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.school_outlined,
                              size: 50,
                              color: Color(0xFF6366F1), // Indigo
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Explore Research Trends',
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Search for topics like "artificial intelligence", "bioplastics", or "covid-19" to retrieve key scholarly insights.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF64748B),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.publications.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0, left: 4.0),
                        child: Text(
                          'Showing ${provider.publications.length} results for "${provider.currentQuery}"',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                      );
                    }
                    return PublicationCard(
                      publication: provider.publications[index - 1],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
