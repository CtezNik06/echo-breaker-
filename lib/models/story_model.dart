// lib/models/story_model.dart
import 'dart:math';

// This enum defines the possible bias types.
enum Bias { left, center, right, unknown }

// This class represents a single news source from the main story list.
class ArticleSource {
  final String name;
  final String biasString;

  ArticleSource({required this.name, required this.biasString});

  // A getter to convert the bias string from the API into our enum.
  Bias get bias {
    if (biasString.contains('left')) return Bias.left;
    if (biasString.contains('right')) return Bias.right;
    if (biasString.contains('center')) return Bias.center;
    return Bias.unknown;
  }

  factory ArticleSource.fromJson(Map<String, dynamic> json) {
    return ArticleSource(
      name: json['name'] ?? 'Unknown Source',
      biasString: json['bias'] ?? '',
    );
  }
}

// lib/models/story_model.dart

// ... (Bias enum and ArticleSource class are unchanged)

// REPLACE THE EXISTING STORY CLASS WITH THIS ONE
class Story {
  final String id;
  final List<String> categories;
  final String headline;
  final String thumbnail;
  final int articleCount;
  final List<ArticleSource> sources;

  // --- CHANGE 1: Re-add these as final properties ---
  final double leftBias;
  final double centerBias;
  final double rightBias;

  Story({
    required this.id,
    required this.categories,
    required this.headline,
    required this.thumbnail,
    required this.articleCount,
    this.sources = const [],
    // Add them to the constructor
    required this.leftBias,
    required this.centerBias,
    required this.rightBias,
  });

  // A getter for source count
  int get sourceCount => sources.length;
  
  // --- CHANGE 2: The factory now calculates and passes the bias values ---
  factory Story.fromJson(Map<String, dynamic> json) {
    var sourcesFromJson = json['sources'] as List<dynamic>? ?? [];
    List<ArticleSource> sourcesList = sourcesFromJson.map((i) => ArticleSource.fromJson(i)).toList();
    
    var categoriesFromJson = json['categories'] as List<dynamic>? ?? [];
    List<String> categoriesList = categoriesFromJson.map((i) => i.toString()).toList();

    // --- BIAS CALCULATION LOGIC ---
    int totalSources = sourcesList.length;
    double calculatedLeftBias = 0.0;
    double calculatedCenterBias = 0.0;
    double calculatedRightBias = 0.0;

    if (totalSources > 0) {
      final leftCount = sourcesList.where((s) => s.bias == Bias.left).length;
      final centerCount = sourcesList.where((s) => s.bias == Bias.center).length;
      final rightCount = sourcesList.where((s) => s.bias == Bias.right).length;

      calculatedLeftBias = leftCount / totalSources;
      calculatedCenterBias = centerCount / totalSources;
      calculatedRightBias = rightCount / totalSources;
    }
    // --- END OF CALCULATION ---

    return Story(
      id: json['_id'] ?? Random().nextDouble().toString(),
      headline: json['main_headline'] ?? 'No Headline',
      articleCount: json['article_count'] ?? 0,
      categories: categoriesList,
      thumbnail: json['thumbnail'] ?? '',
      sources: sourcesList,
      // Pass the calculated values to the constructor
      leftBias: calculatedLeftBias,
      centerBias: calculatedCenterBias,
      rightBias: calculatedRightBias,
    );
  }
}

// ... (The other classes like Summary, Article, StoryDetail are unchanged)

// --- NEW MODELS FOR THE DETAIL PAGE ---

// Represents the AI-generated summaries.
class Summary {
  final String comparison;
  final Map<String, String> summaries;

  Summary({required this.comparison, required this.summaries});

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      comparison: json['comparison'] ?? 'No comparison available.',
      summaries: Map<String, String>.from(json['summaries'] ?? {}),
    );
  }
}

// Represents a single article in the detail view.
class Article {
  final String title;
  final String source;
  final String link;
  final String biasString;

  Article({required this.title, required this.source, required this.link, required this.biasString});

  Bias get bias {
    if (biasString.contains('left')) return Bias.left;
    if (biasString.contains('right')) return Bias.right;
    if (biasString.contains('center')) return Bias.center;
    return Bias.unknown;
  }

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: json['title'] ?? 'No Title',
      source: json['source'] ?? 'Unknown Source',
      link: json['link'] ?? '',
      biasString: json['bias'] ?? '',
    );
  }
}

// Represents the entire payload for the story detail API endpoint.
class StoryDetail {
  final List<Article> articles;
  final Summary summary;

  StoryDetail({required this.articles, required this.summary});

  factory StoryDetail.fromJson(Map<String, dynamic> json) {
    var articlesFromJson = json['articles'] as List<dynamic>? ?? [];
    List<Article> articlesList = articlesFromJson.map((i) => Article.fromJson(i)).toList();

    return StoryDetail(
      articles: articlesList,
      summary: Summary.fromJson(json['summary'] ?? {}),
    );
  }
}