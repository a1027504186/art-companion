import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../shared/providers/database_provider.dart';

class ImageDetailPage extends ConsumerWidget {
  final int imageId;
  const ImageDetailPage({super.key, required this.imageId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageAsync = ref.watch(imageProvider(imageId));
    final screenHeight = MediaQuery.of(context).size.height;
    final minSize = (1 - (380 / screenHeight)).clamp(0.4, 0.9);

    return Scaffold(
      backgroundColor: Colors.black,
      body: imageAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("加载失败: $e")),
        data: (image) {
          if (image == null) return const Center(child: Text("未找到图片"));
          
          final projectAsync = ref.watch(projectProvider(image.projectId));
          
          return Stack(
            children: [
              // Top Image Area
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 400,
                child: Container(
                  color: Colors.black,
                  child: Image.file(
                    File(image.imagePath),
                    fit: BoxFit.contain,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
              
              // Top Buttons
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTopButton(
                        icon: Icons.chevron_left_rounded,
                        onPressed: () => Navigator.pop(context),
                      ),
                      _buildTopButton(
                        icon: Icons.bookmark_border_rounded,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Content Sheet
              DraggableScrollableSheet(
                initialChildSize: minSize,
                minChildSize: minSize,
                maxChildSize: 0.95,
                builder: (context, scrollController) {
                  return Container(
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
                        
                        const Text(
                          "提示词",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1D20),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          image.prompt,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF4B5563),
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        Row(
                          children: [
                            projectAsync.when(
                              data: (project) => project == null ? const SizedBox() : Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "项目：${project.name}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A1D20),
                                  ),
                                ),
                              ),
                              loading: () => const SizedBox(),
                              error: (_, __) => const SizedBox(),
                            ),
                            if (image.starRating > 0) ...[
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF7ED),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                                    const SizedBox(width: 4),
                                    Text(
                                      image.starRating.toDouble().toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFF59E0B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        // Metadata Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildMetadataItem(
                              icon: Icons.help_outline_rounded,
                              value: DateFormat("yyyy-MM-dd HH:mm").format(image.createdAt),
                              label: "开始生成时间",
                            ),
                            _buildMetadataItem(
                              icon: Icons.aspect_ratio_rounded,
                              value: "1024×1024",
                              label: "尺寸",
                            ),
                            _buildMetadataItem(
                              icon: Icons.bolt_rounded,
                              value: "High",
                              label: "质量",
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        // Action Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () {
                              context.go(
                                "/chat/${image.projectId}?prompt=${Uri.encodeComponent(image.prompt)}",
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6B00),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                              elevation: 0,
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "参考提示词",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopButton({required IconData icon, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildMetadataItem({required IconData icon, required String value, required String label}) {
    return Column(
      children: [
        Icon(icon, size: 24, color: const Color(0xFF1A1D20)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1D20),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }
}
