import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import '../../core/database/app_database.dart';
import '../../shared/providers/database_provider.dart';

class GalleryPage extends ConsumerWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(allProjectsProvider);
    final imagesAsync = ref.watch(allImagesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 20),
                children: [
                  _buildProjectSection(context, projectsAsync, ref),
                  const SizedBox(height: 12),
                  _buildImageSection(context, imagesAsync),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "作品库",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1D20),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.tune_rounded, size: 16, color: Color(0xFF1A1D20)),
                SizedBox(width: 6),
                Text(
                  "筛选",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1D20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectSection(BuildContext context, AsyncValue<List<Project>> projectsAsync, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "项目集",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1D20),
            ),
          ),
        ),
        const SizedBox(height: 16),
        projectsAsync.when(
          loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
          error: (e, _) => Center(child: Text("加载项目错误: $e")),
          data: (projects) {
            if (projects.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text("暂无项目", style: TextStyle(color: Colors.grey)),
              );
            }
            return SizedBox(
              height: 270,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: projects.length,
                itemBuilder: (context, index) {
                  final project = projects[index];
                  return _ProjectGalleryCard(project: project);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildImageSection(BuildContext context, AsyncValue<List<GeneratedImage>> imagesAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "图片集",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1D20),
            ),
          ),
        ),
        const SizedBox(height: 16),
        imagesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text("加载图片错误: $e")),
          data: (images) {
            if (images.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text("暂无图片", style: TextStyle(color: Colors.grey)),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: MasonryGridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                itemCount: images.length,
                itemBuilder: (context, index) {
                  final image = images[index];
                  return GestureDetector(
                    onTap: () => context.push("/gallery/image/${image.id}"),
                    child: _ImageGalleryCard(image: image),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ProjectGalleryCard extends ConsumerWidget {
  final Project project;
  const _ProjectGalleryCard({required this.project});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagesAsync = ref.watch(imagesByProjectProvider(project.id));

    return imagesAsync.when(
      loading: () => const SizedBox(width: 180, child: Center(child: CircularProgressIndicator())),
      error: (e, _) => const SizedBox(width: 180, child: Center(child: Icon(Icons.error))),
      data: (images) {
        double avgRating = 0.0;
        final ratedImages = images.where((img) => img.starRating > 0).toList();
        if (ratedImages.isNotEmpty) {
          avgRating = ratedImages.map((img) => img.starRating).reduce((a, b) => a + b) / ratedImages.length;
        }

        return GestureDetector(
          onTap: () => context.push("/gallery/project/${project.id}"),
          child: Container(
            width: 180,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: images.isNotEmpty
                            ? Image.file(File(images.first.imagePath), fit: BoxFit.cover)
                            : Container(color: Colors.grey[300], child: const Icon(Icons.image, color: Colors.white)),
                      ),
                    ),
                    if (avgRating > 0)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                              const SizedBox(width: 4),
                              Text(
                                avgRating.toStringAsFixed(1),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1D20),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  project.goal.isNotEmpty ? project.goal : "暂无描述",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ImageGalleryCard extends StatelessWidget {
  final GeneratedImage image;
  const _ImageGalleryCard({required this.image});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(File(image.imagePath)),
            ),
            if (image.starRating > 0)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        image.starRating.toString(),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.star_rounded, size: 11, color: Color(0xFFF59E0B)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (image.prompt.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            image.prompt,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1D20),
            ),
          ),
        ],
        if (image.thinkingLog.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            image.thinkingLog,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ],
    );
  }
}
