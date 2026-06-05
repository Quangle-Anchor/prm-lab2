class Publication {
  final String id;
  final String title;
  final int publicationYear;
  final int citationCount;
  final String journalName;
  final List<String> authors;
  final String? doi;
  final String abstractText;

  Publication({
    required this.id,
    required this.title,
    required this.publicationYear,
    required this.citationCount,
    required this.journalName,
    required this.authors,
    this.doi,
    required this.abstractText,
  });

  factory Publication.fromJson(Map<String, dynamic> json) {
    // 1. Resolve journal/venue name
    String journal = 'Unknown Venue';
    final primaryLocation = json['primary_location'];
    if (primaryLocation != null) {
      final source = primaryLocation['source'];
      if (source != null && source['display_name'] != null) {
        journal = source['display_name'].toString();
      } else if (primaryLocation['raw_source_name'] != null) {
        journal = primaryLocation['raw_source_name'].toString();
      }
    }

    // 2. Resolve authors
    final List<String> authorList = [];
    final authorships = json['authorships'];
    if (authorships is List) {
      for (var auth in authorships) {
        if (auth is Map) {
          final authorObj = auth['author'];
          if (authorObj is Map && authorObj['display_name'] != null) {
            authorList.add(authorObj['display_name'].toString());
          }
        }
      }
    }
    if (authorList.isEmpty) {
      authorList.add('Unknown Author');
    }

    // 3. Resolve abstract from abstract_inverted_index
    String reconstructedAbstract = 'No abstract available.';
    final abstractIndex = json['abstract_inverted_index'];
    if (abstractIndex is Map) {
      try {
        int maxIndex = -1;
        abstractIndex.forEach((word, positions) {
          if (positions is List) {
            for (var pos in positions) {
              if (pos is int && pos > maxIndex) {
                maxIndex = pos;
              }
            }
          }
        });
        
        if (maxIndex != -1) {
          List<String?> wordsList = List.filled(maxIndex + 1, null);
          abstractIndex.forEach((word, positions) {
            if (positions is List) {
              for (var pos in positions) {
                if (pos is int && pos >= 0 && pos <= maxIndex) {
                  wordsList[pos] = word.toString();
                }
              }
            }
          });
          reconstructedAbstract = wordsList.map((w) => w ?? '').join(' ').trim();
        }
      } catch (e) {
        reconstructedAbstract = 'Failed to reconstruct abstract.';
      }
    }

    return Publication(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['display_name']?.toString() ?? 'Untitled Paper',
      publicationYear: json['publication_year'] as int? ?? 0,
      citationCount: json['cited_by_count'] as int? ?? 0,
      journalName: journal,
      authors: authorList,
      doi: json['doi']?.toString(),
      abstractText: reconstructedAbstract.isEmpty ? 'No abstract available.' : reconstructedAbstract,
    );
  }
}
