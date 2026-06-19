import "package:flutter/material.dart";
import "../../../core/theme/app_theme.dart";

class RatingDialog extends StatefulWidget {
  final int initialStars;
  final List<String> initialDefects;
  final void Function(int stars, List<String> defects) onSaved;
  const RatingDialog({
    super.key,
    required this.onSaved,
    this.initialStars = 0,
    this.initialDefects = const [],
  });

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  int _stars = 0;
  final Set<String> _defects = {};

  @override
  void initState() {
    super.initState();
    _stars = widget.initialStars;
    _defects.addAll(widget.initialDefects);
  }

  static const List<String> _defectTags = [
    "Blurry", "Wrong hands", "Distorted face", "Bad composition",
    "Color bleeding", "Low detail", "Artifacts", "Wrong style",
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("Rate Image", style: TextStyle(color: AppTheme.onSurface, fontWeight: FontWeight.w700)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Stars", style: TextStyle(color: AppTheme.onSurfaceMuted, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final s = i + 1;
              return GestureDetector(
                onTap: () => setState(() => _stars = s),
                child: Icon(
                  _stars >= s ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: _stars >= s ? AppTheme.starColor : AppTheme.onSurfaceMuted,
                  size: 36,
                ),
              );
            }),
          ),
          if (_stars > 0 && _stars <= 3) ...[
            const SizedBox(height: 16),
            const Text("Issues (select all that apply)", style: TextStyle(color: AppTheme.onSurfaceMuted, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _defectTags.map((tag) {
                final selected = _defects.contains(tag);
                return FilterChip(
                  label: Text(tag, style: const TextStyle(fontSize: 12)),
                  selected: selected,
                  onSelected: (v) => setState(() => v ? _defects.add(tag) : _defects.remove(tag)),
                  selectedColor: AppTheme.primary.withValues(alpha: 0.3),
                  backgroundColor: AppTheme.surfaceVariant,
                  labelStyle: TextStyle(color: selected ? AppTheme.primary : AppTheme.onSurfaceMuted),
                  checkmarkColor: AppTheme.primary,
                );
              }).toList(),
            ),
          ],
          if (_stars >= 4) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppTheme.syncDone.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Icon(Icons.star_rounded, color: AppTheme.syncDone, size: 16),
                const SizedBox(width: 8),
                const Expanded(child: Text("High quality! Extract prompts for reuse.", style: TextStyle(color: AppTheme.syncDone, fontSize: 12))),
              ]),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel", style: TextStyle(color: AppTheme.onSurfaceMuted)),
        ),
        ElevatedButton(
          onPressed: _stars > 0 ? () { widget.onSaved(_stars, _defects.toList()); Navigator.of(context).pop(); } : null,
          child: const Text("Save"),
        ),
      ],
    );
  }
}