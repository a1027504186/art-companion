import "dart:io";
import "dart:convert";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../../core/database/app_database.dart";
import "../../../core/theme/app_theme.dart";
import "../../../core/services/share_service.dart";
import "../../../shared/providers/database_provider.dart";

class InspirationCard extends ConsumerWidget {
  final Inspiration inspiration;
  const InspirationCard({super.key, required this.inspiration});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = _parseTags(inspiration.tagsJson);

    // Choose mock names and avatar letters for aesthetics
    final List<String> mockNames = ["Marcus", "Sophia", "David", "Emma", "Olivia"];
    final authorName = mockNames[inspiration.id % mockNames.length];
    final avatarLetter = authorName[0];

    final timeStr = "${inspiration.createdAt.hour.toString().padLeft(2, '0')}:${inspiration.createdAt.minute.toString().padLeft(2, '0')}";

    String actionText = "收录了提示词";
    String sourceStr = "Prompt / Formula";
    if (inspiration.type == 'article') {
      actionText = "收录了文章";
      try {
        if (inspiration.url != null && inspiration.url!.isNotEmpty) {
          sourceStr = "${Uri.parse(inspiration.url!).host} / Article";
        } else {
          sourceStr = "Web / Article";
        }
      } catch (_) {
        sourceStr = "Web / Article";
      }
    } else if (inspiration.type == 'imagetext') {
      actionText = "收录了图文";
      sourceStr = "Midjourney V6 / Prompt";
    }

    return InkWell(
      onTap: () async {
        final db = ref.read(databaseProvider);
        final chips = await db.getChipsByInspiration(inspiration.id);
        
        if (!context.mounted) return;
        
        showModalBottomSheet(
          context: context,
          backgroundColor: AppTheme.cardColor,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          builder: (ctx) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.onSurfaceMuted, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.share_rounded, color: AppTheme.primary),
                title: const Text("导出知识分享卡", style: TextStyle(color: AppTheme.onSurface)),
                onTap: () {
                  Navigator.pop(ctx);
                  ShareService.exportWidgetToGallery(
                    context,
                    KnowledgeShareCard(
                      inspiration: inspiration,
                      chips: chips,
                    ),
                    "inspiration_${inspiration.id}.png",
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy_rounded, color: AppTheme.syncDone),
                title: const Text("复制所有提示词芯片", style: TextStyle(color: AppTheme.onSurface)),
                onTap: () {
                  Navigator.pop(ctx);
                  final text = chips.map((c) => "${c.namespace}${c.content}").join(", ");
                  if (text.isNotEmpty) {
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("已复制提示词芯片到剪贴板！"), backgroundColor: AppTheme.syncDone)
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("没有可复制的芯片"), backgroundColor: Colors.orange)
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Avatar + Name + Action + Tags, and Time
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE5E7EB),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    avatarLetter,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Name + Action + Tags Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            authorName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1D20),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            actionText,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),
                      if (tags.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: tags.map((t) => _TagChip(tag: t)).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                // Time
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFA0A0A5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Content Row: Text on left, Image thumbnail on right
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sourceStr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        inspiration.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF374151),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (inspiration.thumbnailPath != null && inspiration.thumbnailPath!.isNotEmpty) ...[
                  const SizedBox(width: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(inspiration.thumbnailPath!),
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => const SizedBox(),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
          ],
        ),
      ),
    );
  }

  List<String> _parseTags(String json) {
    try {
      return List<String>.from(jsonDecode(json) as List);
    } catch (_) {
      return [];
    }
  }
}

class _TagChip extends StatelessWidget {
  final String tag;
  const _TagChip({required this.tag});

  @override
  Widget build(BuildContext context) {
    final prefix = tag.isNotEmpty ? tag[0] : '';
    final color = AppTheme.namespaceColor(prefix);
    final isNamespaced = ['@', '#', r'$', '%'].contains(prefix);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isNamespaced
            ? color.withValues(alpha: 0.15)
            : AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isNamespaced ? color.withValues(alpha: 0.4) : Colors.transparent,
          width: 0.5,
        ),
      ),
      child: Text(
        tag,
        style: TextStyle(
          fontSize: 10,
          color: isNamespaced ? color : AppTheme.onSurfaceMuted,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
