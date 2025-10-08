// lib/widgets/news_story_card.dart
import 'package:flutter/material.dart';
import '../models/story_model.dart';
import '../screens/story_detail_screen.dart';
import 'segmented_bias_bar.dart';
import '../app_theme.dart';

class NewsStoryCard extends StatelessWidget {
  final Story story;
  const NewsStoryCard({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => StoryDetailScreen(story: story)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          // --- CHANGE 1: Use a Row for a side-by-side layout ---
          child: Row(
            children: [
              // --- Text content on the left ---
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.categories.join(' · ').toUpperCase(),
                      style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      story.headline,
                      style: textTheme.headlineSmall,
                      maxLines: 3, // Prevent long headlines from breaking layout
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${story.articleCount} articles from ${story.sourceCount} sources',
                      style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    SegmentedBiasBar(
                      leftBias: story.leftBias,
                      centerBias: story.centerBias,
                      rightBias: story.rightBias,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // --- CHANGE 2: Add the thumbnail image on the right ---
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  story.thumbnail,
                  width: 120,
                  height: 80,
                  fit: BoxFit.cover,
                  // Show a placeholder if the image fails to load
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 120,
                      height: 80,
                      color: AppColors.progressTrack,
                      child: const Icon(Icons.image_not_supported, color: AppColors.textSecondary),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}