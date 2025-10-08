// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/story_model.dart';
import '../services/api_service.dart';
import '../widgets/news_story_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Story>> _storiesFuture;
  
  // The list of filters now includes "Global"
  final List<String> _filters = ['Top Stories', 'Global', 'Business', 'Politics', 'Sports', 'General'];
  late String _selectedFilter;

  @override
  void initState() {
    super.initState();
    _storiesFuture = ApiService().fetchStories();
    _selectedFilter = _filters.first; // Select "Top Stories" by default
  }

  // This function contains all the filtering logic
  List<Story> _getFilteredStories(List<Story> allStories) {
    switch (_selectedFilter) {
      case 'Top Stories':
        return allStories.where((s) => s.articleCount > 25).toList();
      case 'Global':
        return allStories.where((s) => s.categories.contains('world')).toList();
      case 'Business':
        return allStories.where((s) => s.categories.contains('business')).toList();
      case 'Politics':
        return allStories.where((s) => s.categories.contains('politics')).toList();
      case 'Sports':
        return allStories.where((s) => s.categories.contains('sports')).toList();
      case 'General':
        return allStories.where((s) => s.categories.contains('news') || s.categories.contains('general')).toList();
      default:
        return allStories;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The AppBar is now simple, with no TabBar
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        title: const Text('EchoBreaker'),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.person_outline), onPressed: () {})],
      ),
      body: Column(
        children: [
          // Filter Chips Section
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: _selectedFilter == filter,
                    onSelected: (bool selected) {
                      if (selected) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      }
                    },
                  ),
                );
              },
            ),
          ),
          // News Feed Section
          Expanded(
            child: FutureBuilder<List<Story>>(
              future: _storiesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No stories found.'));
                }

                // We get the full list and then apply the filter
                final allStories = snapshot.data!;
                final filteredStories = _getFilteredStories(allStories);
                
                if (filteredStories.isEmpty) {
                  return Center(child: Text('No stories found for "$_selectedFilter".'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: filteredStories.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: NewsStoryCard(story: filteredStories[index]),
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