import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/database/app_database.dart';
import '../../shared/providers/database_provider.dart';

class ProjectDetailPage extends ConsumerStatefulWidget {
  final int projectId;
  const ProjectDetailPage({super.key, required this.projectId});

  @override
  ConsumerState<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends ConsumerState<ProjectDetailPage> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectProvider(widget.projectId));
    final imagesAsync = ref.watch(imagesByProjectProvider(widget.projectId));
    final screenHeight = MediaQuery.of(context).size.height;
    // Calculate minChildSize to ensure image bottom is always covered
    // Image height is 400. 1 - (400 / screenHeight) gives the size that exactly touches image bottom.
    // We add a bit more to overlap.
    final minSize = (1 - (380 / screenHeight)).clamp(0.4, 0.9);

    return Scaffold(
      backgroundColor: Colors.black,
      body: projectAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("加载失败: $e")),
        data: (project) {
          if (project == null) return const Center(child: Text("未找到项目"));

          return imagesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text("加载图片失败: $e")),
            data: (images) {
              return Stack(
                children: [
                  // Top Carousel Area (Fixed at top)
                  _buildCarousel(images),
                  
                  // Back Button
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 24),
                        ),
                      ),
                    ),
                  ),

                  // Scrollable Content
                  DraggableScrollableSheet(
                    initialChildSize: minSize,
                    minChildSize: minSize,
                    maxChildSize: 0.95,
                    builder: (context, scrollController) {
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // White Detail Card
                          Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x1A000000),
                                  blurRadius: 20,
                                  offset: Offset(0, -5),
                                ),
                              ],
                            ),
                            child: ListView(
                              controller: scrollController,
                              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                              children: [
                                // Handle
                                Center(
                                  child: Container(
                                    width: 40,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE5E7EB),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),

                                Text(
                                  project.name,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A1D20),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "创建时间: ${DateFormat("yyyy-MM-dd").format(project.createdAt)}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF9CA3AF),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                const Divider(height: 1, color: Color(0xFFF3F4F6)),
                                const SizedBox(height: 24),

                                _buildSectionTitle("项目目标"),
                                const SizedBox(height: 12),
                                Text(
                                  project.goal.isNotEmpty ? project.goal : "暂无目标描述",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF4B5563),
                                    height: 1.6,
                                  ),
                                ),
                                const SizedBox(height: 32),

                                _buildSectionTitle("参考图"),
                                const SizedBox(height: 16),
                                _buildReferenceImages(images),
                                const SizedBox(height: 32),

                                _buildSectionTitle("日期进展"),
                                const SizedBox(height: 16),
                                _buildProgressLogs(images),
                                const SizedBox(height: 32),

                                if (project.status == 'completed') ...[
                                  _buildSectionTitle("复盘和反馈"),
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF9FAFB),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      project.goal,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF4B5563),
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // Pagination Dots (Relative to Card)
                          if (images.isNotEmpty)
                            Positioned(
                              top: -24,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(images.length, (index) => Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _currentPage == index ? Colors.white : Colors.white.withOpacity(0.5),
                                  ),
                                )),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCarousel(List<GeneratedImage> images) {
    if (images.isEmpty) {
      return Container(
        height: 400,
        color: Colors.black,
        child: const Icon(Icons.image, size: 48, color: Colors.white),
      );
    }
    return SizedBox(
      height: 400,
      child: PageView.builder(
        controller: _pageController,
        itemCount: images.length,
        onPageChanged: (index) => setState(() => _currentPage = index),
        itemBuilder: (context, index) {
          return Container(
            color: Colors.black,
            child: Image.file(
              File(images[index].imagePath),
              fit: BoxFit.contain,
              alignment: Alignment.topCenter,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1A1D20),
      ),
    );
  }

  Widget _buildReferenceImages(List<GeneratedImage> images) {
    final refImages = images
        .where((img) => img.referenceImagePath != null && img.referenceImagePath!.isNotEmpty)
        .map((img) => img.referenceImagePath!)
        .toSet()
        .toList();

    if (refImages.isEmpty) {
      return const Text("暂无参考图", style: TextStyle(color: Colors.grey, fontSize: 14));
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: refImages.length,
        itemBuilder: (context, index) {
          return Container(
            width: 100,
            height: 100,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: FileImage(File(refImages[index])),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressLogs(List<GeneratedImage> images) {
    if (images.isEmpty) {
      return const Text("暂无进展记录", style: TextStyle(color: Colors.grey, fontSize: 14));
    }

    final Map<String, List<GeneratedImage>> grouped = {};
    for (var img in images) {
      final dateStr = DateFormat("yyyy-MM-dd").format(img.createdAt);
      grouped.putIfAbsent(dateStr, () => []).add(img);
    }

    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      children: sortedDates.asMap().entries.map((entry) {
        final index = entry.key;
        final dateStr = entry.value;
        final dayImages = grouped[dateStr]!;
        
        return _buildProgressLogItem(
          dateStr,
          "今日生成 ${dayImages.length} 张图片",
          isFirst: index == 0,
          isLast: index == sortedDates.length - 1,
        );
      }).toList(),
    );
  }

  Widget _buildProgressLogItem(String title, String subtitle, {bool isFirst = false, bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 4,
                height: 12,
                color: isFirst ? Colors.transparent : const Color(0xFFE5E7EB),
              ),
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B00),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Container(
                  width: 4,
                  color: isLast ? Colors.transparent : const Color(0xFFE5E7EB),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1D20),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
