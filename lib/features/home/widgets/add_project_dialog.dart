import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/database_provider.dart';

class AddProjectDialog extends ConsumerStatefulWidget {
  const AddProjectDialog({super.key});

  @override
  ConsumerState<AddProjectDialog> createState() => _AddProjectDialogState();
}

class _AddProjectDialogState extends ConsumerState<AddProjectDialog> {
  final _nameCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    final db = ref.read(databaseProvider);
    await db.insertProject(ProjectsCompanion.insert(
      name: _nameCtrl.text.trim(),
      goal: Value(_goalCtrl.text.trim()),
    ));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('新建项目', style: TextStyle(color: AppTheme.onSurface)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            style: const TextStyle(color: AppTheme.onSurface),
            decoration: const InputDecoration(
              hintText: '项目名称（必填）',
              prefixIcon: Icon(Icons.rocket_launch_rounded, color: AppTheme.primary),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _goalCtrl,
            maxLines: 2,
            style: const TextStyle(color: AppTheme.onSurface),
            decoration: const InputDecoration(
              hintText: '项目目标（如：学习赛博朋克风格生图）',
              prefixIcon: Icon(Icons.flag_rounded, color: AppTheme.onSurfaceMuted),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消', style: TextStyle(color: AppTheme.onSurfaceMuted)),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('创建'),
        ),
      ],
    );
  }
}
