import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../../core/database/app_database.dart";
import "../../../core/theme/app_theme.dart";
import "../../../shared/providers/database_provider.dart";

class ChipDrawer extends ConsumerWidget {
  final int? inspirationId;
  final void Function(String chip) onChipTapped;
  const ChipDrawer({super.key, this.inspirationId, required this.onChipTapped});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<PromptChip>>(
      future: inspirationId != null
          ? ref.read(databaseProvider).getChipsByInspiration(inspirationId!)
          : ref.read(databaseProvider).getAllChips(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final chips = snap.data!;
        return Drawer(
          backgroundColor: AppTheme.cardColor,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text("Prompt Chips", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.onSurface)),
                ),
                if (chips.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text("No chips yet.", style: TextStyle(color: AppTheme.onSurfaceMuted)),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: chips.length,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemBuilder: (ctx, i) {
                        final c = chips[i];
                        final prefix = c.namespace.isNotEmpty ? c.namespace[0] : "";
                        final color = AppTheme.namespaceColor(prefix);
                        return Card(
                          color: AppTheme.surfaceVariant,
                          margin: const EdgeInsets.only(bottom: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          child: ListTile(
                            dense: true,
                            leading: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)),
                              child: Text(c.namespace, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
                            ),
                            title: Text(c.content, style: const TextStyle(color: AppTheme.onSurface, fontSize: 13)),
                            trailing: IconButton(
                              icon: const Icon(Icons.add_rounded, color: AppTheme.primary, size: 18),
                              onPressed: () => onChipTapped(c.content),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: OutlinedButton.icon(
                    onPressed: () => _showAddChip(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text("Add Chip"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAddChip(BuildContext context, WidgetRef ref) async {
    final contentCtrl = TextEditingController();
    final nsCtrl = TextEditingController(text: "@");
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text("Add Prompt Chip", style: TextStyle(color: AppTheme.onSurface)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nsCtrl, style: const TextStyle(color: AppTheme.onSurface), decoration: const InputDecoration(hintText: "Namespace (@ # % )")),
            const SizedBox(height: 8),
            TextField(controller: contentCtrl, style: const TextStyle(color: AppTheme.onSurface), decoration: const InputDecoration(hintText: "Prompt text (English)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel", style: TextStyle(color: AppTheme.onSurfaceMuted))),
          ElevatedButton(
            onPressed: () async {
              if (contentCtrl.text.trim().isNotEmpty) {
                await ref.read(databaseProvider).insertChip(PromptChipsCompanion.insert(
                  content: contentCtrl.text.trim(),
                  namespace: nsCtrl.text.trim(),
                  inspirationId: inspirationId ?? 0,
                ));
              }
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}