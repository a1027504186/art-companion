import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/providers/database_provider.dart';

class ProjectCard extends ConsumerWidget {
  final Project project;
  final VoidCallback onTap;
  const ProjectCard({super.key, required this.project, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagesAsync = ref.watch(imagesByProjectProvider(project.id));

    return imagesAsync.when(
      loading: () => const SizedBox(height: 120, child: Center(child: CircularProgressIndicator())),
      error: (e, _) => Center(child: Text("加载配图错误: $e")),
      data: (images) {
        // Calculate average rating from rated images
        double avgRating = 0.0;
        final ratedImages = images.where((img) => img.starRating > 0).toList();
        if (ratedImages.isNotEmpty) {
          avgRating = ratedImages.map((img) => img.starRating).reduce((a, b) => a + b) / ratedImages.length;
        }

        final isCompleted = project.status == 'completed';

        return Opacity(
          opacity: isCompleted ? 0.8 : 1.0,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D000000),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1D20),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "配图: ${images.length}张 · 成本: ￥${project.totalCost.toStringAsFixed(1)}",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.normal,
                              color: isCompleted ? const Color(0xFF9CA3AF) : const Color(0xFF8E8E93),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Rating Badge
                    if (avgRating > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: Color(0xFFF59E0B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              avgRating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1D20),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                // Description / Goal
                if (project.goal.isNotEmpty) ...[
                  Text(
                    project.goal,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: isCompleted ? const Color(0xFF6B7280) : const Color(0xFF374151),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                // Thumbnails Row
                if (images.isNotEmpty) ...[
                  Row(
                    children: [
                      ...images.take(3).map((img) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(img.imagePath),
                              width: 66,
                              height: 66,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      }),
                      if (images.length > 3)
                        Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "+${images.length - 3}",
                            style: TextStyle(
                              color: isCompleted ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                // Bottom Buttons Row
                Row(
                  children: [
                    // Entering War Room / Review
                    Expanded(
                      child: GestureDetector(
                        onTap: onTap,
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: isCompleted ? const Color(0xFFF9FAFB) : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isCompleted ? Icons.archive_outlined : Icons.auto_awesome_rounded,
                                size: 16,
                                color: isCompleted ? const Color(0xFF9CA3AF) : const Color(0xFF1A1D20),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isCompleted ? "查看复盘" : "进入作战台",
                                style: TextStyle(
                                  color: isCompleted ? const Color(0xFF9CA3AF) : const Color(0xFF1A1D20),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // More Button
                    GestureDetector(
                      onTap: () {
                        // More options dialog can be shown
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isCompleted ? const Color(0xFFF9FAFB) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.more_horiz_rounded,
                          size: 20,
                          color: isCompleted ? const Color(0xFF9CA3AF) : const Color(0xFF1A1D20),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
