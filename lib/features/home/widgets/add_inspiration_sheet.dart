import "dart:convert";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:drift/drift.dart" show Value;
import "../../../core/database/app_database.dart";
import "../../../core/services/api_service.dart";
import "../../../core/theme/app_theme.dart";
import "../../../shared/providers/database_provider.dart";

class AddInspirationSheet extends ConsumerStatefulWidget {
  const AddInspirationSheet({super.key});
  @override
  ConsumerState<AddInspirationSheet> createState() => _AddInspirationSheetState();
}

class _AddInspirationSheetState extends ConsumerState<AddInspirationSheet> {
  String _type = "article";
  final _titleCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  final List<String> _tags = [];

  bool _extracting = false;
  String? _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _urlCtrl.dispose();
    _contentCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  void _addTag() {
    final t = _tagCtrl.text.trim();
    if (t.isNotEmpty && !_tags.contains(t)) {
      setState(() { _tags.add(t); });
      _tagCtrl.clear();
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    final db = ref.read(databaseProvider);
    final content = _contentCtrl.text.trim();

    setState(() {
      _extracting = true;
      _error = null;
    });

    try {
      // 1. Insert inspiration
      final inspirationId = await db.insertInspiration(InspirationsCompanion.insert(
        type: _type,
        title: title,
        url: Value(_urlCtrl.text.trim().isEmpty ? null : _urlCtrl.text.trim()),
        rawContent: Value(content),
        tagsJson: Value(jsonEncode(_tags)),
      ));

      // 2. Insert manual prompt chips
      for (final tag in _tags) {
        if (tag.isNotEmpty) {
          final prefix = tag[0];
          if (prefix == "@" || prefix == "#" || prefix == "\$" || prefix == "%") {
            final chipText = tag.substring(1).trim();
            if (chipText.isNotEmpty) {
              await db.insertChip(PromptChipsCompanion.insert(
                content: chipText,
                namespace: prefix,
                inspirationId: inspirationId,
              ));
            }
          }
        }
      }

      // 3. AI Extract if content is not empty and API is configured
      final api = ApiService();
      if (content.isNotEmpty && api.isConfigured) {
        try {
          final aiChips = await api.extractPromptChips(content);
          for (final chip in aiChips) {
            final c = chip["content"];
            final ns = chip["namespace"];
            if (c != null && ns != null) {
              await db.insertChip(PromptChipsCompanion.insert(
                content: c,
                namespace: ns,
                inspirationId: inspirationId,
              ));
            }
          }
        } catch (e) {
          debugPrint("AI chip extraction failed: $e");
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _extracting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppTheme.onSurfaceMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            )),
            const SizedBox(height: 16),
            const Text("Add Inspiration", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.onSurface)),
            const SizedBox(height: 16),
            Row(children: ["article", "imagetext", "text"].map((t) {
              final lbl = {"article": "Article", "imagetext": "Image+Text", "text": "Formula"}[t]!;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(lbl),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                  selectedColor: AppTheme.primary.withValues(alpha: 0.3),
                  backgroundColor: AppTheme.surfaceVariant,
                  labelStyle: TextStyle(color: _type == t ? AppTheme.primary : AppTheme.onSurfaceMuted, fontSize: 12),
                ),
              );
            }).toList()),
            const SizedBox(height: 12),
            TextField(controller: _titleCtrl, style: const TextStyle(color: AppTheme.onSurface), decoration: const InputDecoration(hintText: "Title (required)")),
            const SizedBox(height: 10),
            if (_type == "article")
              TextField(controller: _urlCtrl, style: const TextStyle(color: AppTheme.onSurface), decoration: const InputDecoration(hintText: "URL (optional)")),
            const SizedBox(height: 10),
            TextField(controller: _contentCtrl, maxLines: 3, style: const TextStyle(color: AppTheme.onSurface), decoration: const InputDecoration(hintText: "Content / Prompt formula")),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextField(
                controller: _tagCtrl,
                style: const TextStyle(color: AppTheme.onSurface),
                decoration: const InputDecoration(hintText: "Add tag (e.g. @anime)"),
                onSubmitted: (_) => _addTag(),
              )),
              IconButton(onPressed: _addTag, icon: const Icon(Icons.add_circle_rounded, color: AppTheme.primary)),
            ]),
            if (_tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 4, children: _tags.map((t) => Chip(
                label: Text(t, style: const TextStyle(fontSize: 11)),
                backgroundColor: AppTheme.surfaceVariant,
                deleteIconColor: AppTheme.onSurfaceMuted,
                onDeleted: () => setState(() => _tags.remove(t)),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.zero,
              )).toList()),
            ],
            const SizedBox(height: 20),
            if (_error != null) ...[
              Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
              const SizedBox(height: 10),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _extracting ? null : _save,
                child: _extracting
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                          SizedBox(width: 10),
                          Text("AI Extracting & Saving..."),
                        ],
                      )
                    : const Text("Save"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}