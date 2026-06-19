import "dart:io";
import "dart:typed_data";
import "package:flutter/material.dart";
import "package:path_provider/path_provider.dart";
import "package:screenshot/screenshot.dart";
import "package:gal/gal.dart";
import "../database/app_database.dart";

class ShareService {
  static final ScreenshotController _screenshotController = ScreenshotController();

  static Future<void> saveImageToGallery(BuildContext context, String imagePath) async {
    try {
      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        final request = await Gal.requestAccess();
        if (!request) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Gallery permission denied"), backgroundColor: Colors.redAccent)
            );
          }
          return;
        }
      }

      await Gal.putImage(imagePath);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Image saved to gallery successfully!"), backgroundColor: Colors.green)
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save image: $e"), backgroundColor: Colors.redAccent)
        );
      }
    }
  }

  static Future<void> exportWidgetToGallery(BuildContext context, Widget widget, String fileName) async {
    try {
      // 1. Check/request permission
      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        final request = await Gal.requestAccess();
        if (!request) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Gallery permission denied"), backgroundColor: Colors.redAccent)
            );
          }
          return;
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Generating share card..."), duration: Duration(seconds: 1))
        );
      }

      // 2. Capture widget
      final Uint8List? bytes = await _screenshotController.captureFromWidget(
        widget,
        context: context,
        delay: const Duration(milliseconds: 100),
      );

      if (bytes == null) {
        throw Exception("Failed to capture screenshot");
      }

      // 3. Write to temp file
      final tempDir = await getTemporaryDirectory();
      final tempFile = File("${tempDir.path}/$fileName");
      await tempFile.writeAsBytes(bytes);

      // 4. Save to gallery
      await Gal.putImage(tempFile.path);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Share card saved to gallery!"), backgroundColor: Colors.green)
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save share card: $e"), backgroundColor: Colors.redAccent)
        );
      }
    }
  }
}

class PolaroidShareCard extends StatelessWidget {
  final GeneratedImage image;
  final String projectName;
  final String retrospective;

  const PolaroidShareCard({
    super.key,
    required this.image,
    required this.projectName,
    required this.retrospective,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image frame
          Container(
            width: 328,
            height: 328,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300, width: 0.5),
            ),
            child: Image.file(
              File(image.imagePath),
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 20),
          // Prompt text
          Text(
            image.prompt,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          // Divider
          Container(
            height: 1,
            color: Colors.grey.shade200,
          ),
          const SizedBox(height: 12),
          // Rating and Project info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    Icons.star_rounded,
                    color: index < image.starRating
                        ? const Color(0xFFFFB300)
                        : Colors.grey.shade300,
                    size: 18,
                  );
                }),
              ),
              Text(
                projectName,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          if (retrospective.isNotEmpty && retrospective != "未填写复盘") ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.shade50.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                "💡 避坑总结: $retrospective",
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.amber.shade900,
                  height: 1.4,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Center(
            child: Text(
              "—— Generated via Art Companion ——",
              style: TextStyle(
                fontSize: 9,
                color: Colors.grey,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class KnowledgeShareCard extends StatelessWidget {
  final Inspiration inspiration;
  final List<PromptChip> chips;

  const KnowledgeShareCard({
    super.key,
    required this.inspiration,
    required this.chips,
  });

  @override
  Widget build(BuildContext context) {
    final styleChips = chips.where((c) => c.namespace == "@").toList();
    final sceneChips = chips.where((c) => c.namespace == "#").toList();
    final lightChips = chips.where((c) => c.namespace == "\$").toList();
    final modelChips = chips.where((c) => c.namespace == "%").toList();

    return Container(
      width: 360,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF4B44CC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    inspiration.type.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6C63FF),
                    ),
                  ),
                ),
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFF6C63FF),
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              inspiration.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
            if (inspiration.rawContent.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                inspiration.rawContent,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            const Text(
              "提取的 Prompt 芯片",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),

            if (chips.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  "暂无提取的提示词芯片",
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                ),
              )
            else ...[
              if (styleChips.isNotEmpty)
                _buildChipSection("🎨 画风", styleChips, const Color(0xFF1E88E5)),
              if (sceneChips.isNotEmpty)
                _buildChipSection("🎬 场景", sceneChips, const Color(0xFF43A047)),
              if (lightChips.isNotEmpty)
                _buildChipSection("☀️ 光影", lightChips, const Color(0xFFFB8C00)),
              if (modelChips.isNotEmpty)
                _buildChipSection("⚙️ 模型", modelChips, const Color(0xFF8E24AA)),
            ],

            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Text(
                    "扫码复制提示词 • 灵感沉淀助手",
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "—— Art Companion ——",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.5),
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipSection(String title, List<PromptChip> list, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: list.map((c) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: color.withValues(alpha: 0.25), width: 0.5),
                ),
                child: Text(
                  "${c.namespace}${c.content}",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
