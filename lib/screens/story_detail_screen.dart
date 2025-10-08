// lib/screens/story_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/story_model.dart';
import '../services/api_service.dart';
import '../widgets/bias_indicator.dart';
import '../app_theme.dart';

// --- NEW: A helper function to get logos based on the source name ---
String getLogoForSource(String sourceName) {
  // In a real app, you'd expand this map or use a logo-finding API.
  final Map<String, String> logoMap = {
    'seattle_times': 'https://logo.clearbit.com/seattletimes.com',
    'thehindu': 'https://logo.clearbit.com/thehindu.com',
    'scmp': 'https://logo.clearbit.com/scmp.com',
    'bbc': 'https://logo.clearbit.com/bbc.com',
    'oneindia': 'https://logo.clearbit.com/oneindia.com',
  };
  // Default to a generic globe icon if the source is not in our map
  return logoMap[sourceName.toLowerCase()] ?? 'https://static.thenounproject.com/png/1879031-200.png';
}
// -----------------------------------------------------------------

class StoryDetailScreen extends StatefulWidget {
  final Story story;
  const StoryDetailScreen({super.key, required this.story});

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> with TickerProviderStateMixin {
  late Future<StoryDetail> _detailFuture;
  late TabController _summaryTabController;
  late TabController _articlesTabController;
  List<Article> _filteredArticles = [];
  
  @override
  void initState() {
    super.initState();
    _detailFuture = ApiService().fetchStoryDetail(widget.story.id);
    _summaryTabController = TabController(length: 4, vsync: this);
    _articlesTabController = TabController(length: 4, vsync: this);
    
    _articlesTabController.addListener(() {
      if (!_articlesTabController.indexIsChanging) {
        _filterArticles();
      }
    });
  }

  void _filterArticles() {
    _detailFuture.then((detail) {
      final articles = detail.articles;
      final filterIndex = _articlesTabController.index;
      setState(() {
        if (filterIndex == 0) _filteredArticles = articles;
        else if (filterIndex == 1) _filteredArticles = articles.where((a) => a.bias == Bias.left).toList();
        else if (filterIndex == 2) _filteredArticles = articles.where((a) => a.bias == Bias.center).toList();
        else _filteredArticles = articles.where((a) => a.bias == Bias.right).toList();
      });
    });
  }

  @override
  void dispose() {
    _summaryTabController.dispose();
    _articlesTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.story.categories.join(' · ').toUpperCase(), style: textTheme.labelSmall),
        centerTitle: true,
      ),
      body: FutureBuilder<StoryDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('Story details not found.'));
          }

          final storyDetail = snapshot.data!;
          final articles = storyDetail.articles;
          if (_filteredArticles.isEmpty) {
            _filteredArticles = articles;
          }

          final total = articles.length;
          final leftCount = articles.where((a) => a.bias == Bias.left).length;
          final centerCount = articles.where((a) => a.bias == Bias.center).length;
          final rightCount = articles.where((a) => a.bias == Bias.right).length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.story.headline, style: textTheme.headlineMedium),
                const SizedBox(height: 24),
                
                Card(
                  child: Column(
                    children: [
                      TabBar(
                        controller: _summaryTabController,
                        tabs: const [Tab(text: 'Comparison'), Tab(text: 'Left'), Tab(text: 'Center'), Tab(text: 'Right')],
                      ),
                      SizedBox(
                        height: 200,
                        child: TabBarView(
                          controller: _summaryTabController,
                          children: [
                            _buildSummaryView(storyDetail.summary.comparison),
                            _buildSummaryView(storyDetail.summary.summaries['left']),
                            _buildSummaryView(storyDetail.summary.summaries['center']),
                            _buildSummaryView(storyDetail.summary.summaries['right']),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Bias Distribution", style: textTheme.headlineSmall),
                        const SizedBox(height: 16),
                        BiasIndicator(label: "Left", percentage: total > 0 ? leftCount/total : 0, color: AppColors.biasLeft),
                        const SizedBox(height: 12),
                        BiasIndicator(label: "Center", percentage: total > 0 ? centerCount/total : 0, color: AppColors.biasCenter),
                        const SizedBox(height: 12),
                        BiasIndicator(label: "Right", percentage: total > 0 ? rightCount/total : 0, color: AppColors.biasRight),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                Card(
                  child: Column(
                    children: [
                      TabBar(
                        controller: _articlesTabController,
                        tabs: const [Tab(text: 'All'), Tab(text: 'Left'), Tab(text: 'Center'), Tab(text: 'Right')],
                      ),
                      // --- NEW: Using ListView.separated to add dividers ---
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredArticles.length,
                        // This builds each item in the list
                        itemBuilder: (context, index) {
                          final article = _filteredArticles[index];
                          return ListTile(
                            // --- NEW: Added a leading property for the logo ---
                            leading: CircleAvatar(
                              backgroundColor: Colors.transparent,
                              child: Image.network(
                                getLogoForSource(article.source),
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.public),
                              ),
                            ),
                            title: Text(article.title),
                            subtitle: Text(article.source),
                            onTap: () async {
                              final uri = Uri.parse(article.link);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri);
                              }
                            },
                          );
                        },
                        // This builds the separator between each item
                        separatorBuilder: (context, index) {
                          return Divider(
                            color: AppColors.backgroundPrimary.withOpacity(0.5),
                            height: 1,
                          );
                        },
                      )
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildSummaryView(String? text) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: text == null || text.isEmpty 
          ? const Center(child: Text("Summary not available."))
          : SingleChildScrollView(child: Text(text)),
    );
  }
}