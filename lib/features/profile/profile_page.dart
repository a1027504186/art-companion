import "dart:io";
import "dart:convert";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:file_picker/file_picker.dart";
import "package:intl/intl.dart";
import "package:path/path.dart" as p;
import "../../core/database/app_database.dart";
import "../../core/services/api_service.dart";
import "../../core/theme/app_theme.dart";
import "../../shared/providers/database_provider.dart";

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _baseUrlCtrl = TextEditingController();
  final _apiKeyCtrl = TextEditingController();
  final _llmModelCtrl = TextEditingController();
  final _imageModelCtrl = TextEditingController();
  final _vaultPathCtrl = TextEditingController();
  final _vaultSubDirCtrl = TextEditingController();
  
  final _baseUrlFocus = FocusNode();
  final _apiKeyFocus = FocusNode();
  final _llmModelFocus = FocusNode();
  final _imageModelFocus = FocusNode();
  final _vaultPathFocus = FocusNode();
  final _vaultSubDirFocus = FocusNode();

  ApiProvider _selectedProvider = ApiProvider.openai;
  String _selectedSize = "auto";
  String _selectedQuality = "auto";

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    
    // Add focus listeners for auto-save
    _baseUrlFocus.addListener(() { if (!_baseUrlFocus.hasFocus) _saveApiConfigAuto(); });
    _apiKeyFocus.addListener(() { if (!_apiKeyFocus.hasFocus) _saveApiConfigAuto(); });
    _llmModelFocus.addListener(() { if (!_llmModelFocus.hasFocus) _saveApiConfigAuto(); });
    _imageModelFocus.addListener(() { if (!_imageModelFocus.hasFocus) _saveApiConfigAuto(); });
    _vaultPathFocus.addListener(() { if (!_vaultPathFocus.hasFocus) _saveVaultPathAuto(); });
    _vaultSubDirFocus.addListener(() { if (!_vaultSubDirFocus.hasFocus) _saveVaultPathAuto(); });
  }

  @override
  void dispose() {
    _baseUrlCtrl.dispose();
    _apiKeyCtrl.dispose();
    _llmModelCtrl.dispose();
    _imageModelCtrl.dispose();
    _vaultPathCtrl.dispose();
    _vaultSubDirCtrl.dispose();
    
    _baseUrlFocus.dispose();
    _apiKeyFocus.dispose();
    _llmModelFocus.dispose();
    _imageModelFocus.dispose();
    _vaultPathFocus.dispose();
    _vaultSubDirFocus.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final api = ApiService();
    await api.init();
    if (!mounted) return;
    setState(() {
      _baseUrlCtrl.text = prefs.getString("api_base_url") ?? ApiProvider.openai.defaultBaseUrl;
      _apiKeyCtrl.text = prefs.getString("api_key") ?? "";
      _llmModelCtrl.text = prefs.getString("api_llm_model") ?? "gpt-4o-mini";
      _imageModelCtrl.text = prefs.getString("api_image_model") ?? "dall-e-3";
      _vaultPathCtrl.text = prefs.getString("obsidian_vault_path") ?? "";
      _vaultSubDirCtrl.text = prefs.getString("obsidian_sub_dir") ?? "4-成果/AI生图";
      final provName = prefs.getString("api_provider") ?? "openai";
      _selectedProvider = ApiProvider.values.firstWhere((p) => p.name == provName, orElse: () => ApiProvider.openai);
      _selectedSize = prefs.getString("api_image_size") ?? "auto";
      _selectedQuality = prefs.getString("api_image_quality") ?? "auto";
    });
  }

  Future<void> _saveApiConfigAuto() async {
    await ApiService().updateConfig(
      baseUrl: _baseUrlCtrl.text.trim(),
      apiKey: _apiKeyCtrl.text.trim(),
      llmModel: _llmModelCtrl.text.trim(),
      imageModel: _imageModelCtrl.text.trim(),
      imageSize: _selectedSize,
      imageQuality: _selectedQuality,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("api_provider", _selectedProvider.name);
    await prefs.setString("api_base_url", _baseUrlCtrl.text.trim());
    await prefs.setString("api_key", _apiKeyCtrl.text.trim());
    await prefs.setString("api_llm_model", _llmModelCtrl.text.trim());
    await prefs.setString("api_image_model", _imageModelCtrl.text.trim());
  }

  Future<void> _saveVaultPathAuto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("obsidian_vault_path", _vaultPathCtrl.text.trim());
    await prefs.setString("obsidian_sub_dir", _vaultSubDirCtrl.text.trim());
    if (mounted) setState(() {});
  }

  Future<void> _pickVaultFolder() async {
    final result = await FilePicker.platform.getDirectoryPath(dialogTitle: "Select Obsidian Vault");
    if (result != null && mounted) {
      setState(() {
        _vaultPathCtrl.text = result;
      });
      _saveVaultPathAuto();
    }
  }

  Future<String> _checkSyncStatus(int projectId) async {
    final prefs = await SharedPreferences.getInstance();
    final lastSyncMs = prefs.getInt("project_last_sync_$projectId");
    if (lastSyncMs == null) return "never";

    final lastSync = DateTime.fromMillisecondsSinceEpoch(lastSyncMs);
    final db = ref.read(databaseProvider);

    // Check if new images were added after last sync
    final images = await db.getImagesByProject(projectId);
    for (final img in images) {
      if (img.createdAt.isAfter(lastSync)) return "updated";
    }

    // Check if project was closed after last sync
    final projects = await db.getAllProjects();
    final project = projects.firstWhere((p) => p.id == projectId);
    if (project.closedAt != null && project.closedAt!.isAfter(lastSync)) {
      return "updated";
    }

    // Check if any associated inspirations were added after last sync
    final allIns = await db.getAllInspirations();
    for (final ins in allIns) {
      try {
        final List<int> pIds = (jsonDecode(ins.projectIdsJson) as List).cast<int>();
        if (pIds.contains(projectId) && ins.createdAt.isAfter(lastSync)) {
          return "updated";
        }
      } catch (_) {}
    }

    return "synced";
  }

  Future<void> _syncProject(int projectId, String projectName) async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final vaultPath = prefs.getString("obsidian_vault_path") ?? "";
    if (vaultPath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please configure Obsidian Vault path first"), backgroundColor: Colors.orange));
      return;
    }

    final vaultDir = Directory(vaultPath);
    final exists = await vaultDir.exists();
    if (!mounted) return;
    if (!exists) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vault directory does not exist"), backgroundColor: Colors.redAccent));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Syncing project to Obsidian..."), duration: Duration(seconds: 1)));

    try {
      final db = ref.read(databaseProvider);

      // 1. Get project
      final projects = await db.getAllProjects();
      final project = projects.firstWhere((p) => p.id == projectId);

      // 2. Get images
      final images = await db.getImagesByProject(projectId);

      // 3. Get associated inspirations
      final allIns = await db.getAllInspirations();
      final List<Inspiration> associatedInspirations = [];
      final Map<int, List<PromptChip>> insChips = {};
      for (final ins in allIns) {
        try {
          final List<int> pIds = (jsonDecode(ins.projectIdsJson) as List).cast<int>();
          if (pIds.contains(projectId)) {
            associatedInspirations.add(ins);
            final chips = await db.getChipsByInspiration(ins.id);
            insChips[ins.id] = chips;
          }
        } catch (_) {}
      }

      // 4. Create folders
      final subDir = prefs.getString("obsidian_sub_dir") ?? "4-成果/AI生图";
      final projectDir = Directory(p.join(vaultPath, subDir, "项目_${project.name}"));
      await projectDir.create(recursive: true);

      final finalDir = Directory(p.join(projectDir.path, "成品"));
      await finalDir.create();

      final draftDir = Directory(p.join(projectDir.path, "过程草稿"));
      await draftDir.create();

      // 5. Copy files
      for (final img in images) {
        final srcFile = File(img.imagePath);
        if (await srcFile.exists()) {
          final targetFolder = img.starRating >= 4 ? finalDir : draftDir;
          final targetPath = p.join(targetFolder.path, p.basename(img.imagePath));
          await srcFile.copy(targetPath);
        }
      }

      // 6. Load retrospective & feedback
      final retrospective = prefs.getString("project_retro_$projectId") ?? "未填写复盘";
      final feedback = prefs.getString("project_feedback_$projectId") ?? "无外部反馈";

      // 7. Find best image
      GeneratedImage? bestImage;
      for (final img in images) {
        if (img.starRating >= 4) {
          if (bestImage == null || img.starRating > bestImage.starRating) {
            bestImage = img;
          }
        }
      }

      // 8. Format MD content
      final dateStr = project.closedAt != null
          ? DateFormat("yyyy-MM-dd").format(project.closedAt!)
          : DateFormat("yyyy-MM-dd").format(DateTime.now());

      final mdContent = """---
title: 项目复盘 - ${project.name}
tags: [AI生图/项目复盘, 成果沉淀]
status: ${project.status}
cost_total: "${project.totalCost.toStringAsFixed(2)}"
date: $dateStr
---
# 🏆 项目沉淀：${project.name}

> **项目目标**：${project.goal}

## 🎯 最终交付成品
${bestImage != null ? "![[成品/${p.basename(bestImage.imagePath)}|450]]\n* **最终配方**: `${bestImage.prompt}`\n* **画质星级**: ${'★' * bestImage.starRating} | **单张成本**: ¥${bestImage.cost.toStringAsFixed(2)}" : "*(无符合要求的 4~5 星交付成品)*"}

## 🛠️ 素材与元素来源 (调用溯源)
${associatedInspirations.isEmpty ? "*(无关联素材)*" : associatedInspirations.map((ins) {
        final chipsStr = insChips[ins.id]?.map((c) => "`${c.namespace}${c.content}`").join(', ') ?? '';
        return "- 关联灵感文章：[[${ins.title}]]\n  - 调用的高价值芯片：$chipsStr";
      }).join('\n')}

## 📈 迭代思考日志 (思考过程)
${images.isEmpty ? "*(无生成草稿)*" : images.asMap().entries.map((entry) {
        final idx = entry.key + 1;
        final img = entry.value;
        return "- **V$idx 草稿**：`${img.prompt}` -> *思考：${img.thinkingLog.isEmpty ? '无' : img.thinkingLog}*";
      }).join('\n')}

## 📝 最终复盘与反馈 (吸收)
* **避坑总结**：$retrospective
* **外部反馈**：$feedback
""";

      final mdFile = File(p.join(projectDir.path, "项目复盘笔记.md"));
      await mdFile.writeAsString(mdContent);

      // Save sync time
      await prefs.setInt("project_last_sync_$projectId", DateTime.now().millisecondsSinceEpoch);

      if (mounted) {
        setState(() {}); // refresh status labels
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Project '$projectName' synced successfully!"), backgroundColor: AppTheme.syncDone));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sync failed: $e"), backgroundColor: Colors.redAccent));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(allProjectsProvider);
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text(
          "个人中心",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.onSurface),
        ),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.notifications_none_rounded, size: 18, color: Color(0xFF1A1D20)),
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100), // added space at bottom for floating capsule bottom nav
        children: [
          const SizedBox(height: 12),
          const _SectionHeader("同步看板"),
          const SizedBox(height: 12),
          projectsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
            error: (e, _) => Text("Error: $e"),
            data: (projects) {
              if (projects.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text("暂无项目可同步", style: TextStyle(color: AppTheme.onSurfaceMuted, fontSize: 13)),
                );
              }
              return Column(
                children: projects.map((p) => _ProjectSyncTile(
                  project: p,
                  onSync: () => _syncProject(p.id, p.name),
                  checkStatus: _checkSyncStatus,
                )).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          const _SectionHeader("模型 API 配置"),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel("接口提供商 (Provider)"),
                DropdownButtonFormField<ApiProvider>(
                  key: ValueKey(_selectedProvider),
                  initialValue: _selectedProvider,
                  dropdownColor: AppTheme.cardColor,
                  style: const TextStyle(color: AppTheme.onSurface, fontSize: 14, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    fillColor: const Color(0xFFF7F9FC),
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                    ),
                  ),
                  items: ApiProvider.values.map((p) => DropdownMenuItem(value: p, child: Text(p.label))).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _selectedProvider = v;
                        _baseUrlCtrl.text = v.defaultBaseUrl;
                        if (v == ApiProvider.openai) {
                          _llmModelCtrl.text = "gpt-4o-mini";
                          _imageModelCtrl.text = "dall-e-3";
                        } else if (v == ApiProvider.stability) {
                          _llmModelCtrl.text = "";
                          _imageModelCtrl.text = "core";
                        } else {
                          _llmModelCtrl.text = "gemini-2.5-flash";
                          _imageModelCtrl.text = "imagen-3.0-generate-002";
                        }
                      });
                      _saveApiConfigAuto();
                    }
                  },
                ),
                const SizedBox(height: 16),
                _buildFieldLabel("Base URL"),
                TextField(
                  controller: _baseUrlCtrl,
                  focusNode: _baseUrlFocus,
                  style: const TextStyle(color: AppTheme.onSurface, fontSize: 14),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    fillColor: const Color(0xFFF7F9FC),
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel("LLM 提取模型 (LLM Model)"),
                TextField(
                  controller: _llmModelCtrl,
                  focusNode: _llmModelFocus,
                  style: const TextStyle(color: AppTheme.onSurface, fontSize: 14),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    fillColor: const Color(0xFFF7F9FC),
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel("图片生成模型 (Image Generation Model)"),
                TextField(
                  controller: _imageModelCtrl,
                  focusNode: _imageModelFocus,
                  style: const TextStyle(color: AppTheme.onSurface, fontSize: 14),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    fillColor: const Color(0xFFF7F9FC),
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel("API Key"),
                TextField(
                  controller: _apiKeyCtrl,
                  focusNode: _apiKeyFocus,
                  obscureText: true,
                  style: const TextStyle(color: AppTheme.onSurface, fontSize: 14),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    fillColor: const Color(0xFFF7F9FC),
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionHeader("本地知识库配置"),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel("Obsidian Vault 绝对路径"),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _vaultPathCtrl,
                        focusNode: _vaultPathFocus,
                        style: const TextStyle(color: AppTheme.onSurface, fontSize: 14),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          fillColor: const Color(0xFFF7F9FC),
                          filled: true,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9FC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: IconButton(
                        onPressed: _pickVaultFolder,
                        icon: const Icon(Icons.folder_open_rounded, color: AppTheme.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildFieldLabel("同步目标子目录 (Sync Sub-directory)"),
                TextField(
                  controller: _vaultSubDirCtrl,
                  focusNode: _vaultSubDirFocus,
                  style: const TextStyle(color: AppTheme.onSurface, fontSize: 14),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    fillColor: const Color(0xFFF7F9FC),
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF4B5563),
        ),
      ),
    );
  }
}

class _ProjectSyncTile extends StatefulWidget {
  final Project project;
  final VoidCallback onSync;
  final Future<String> Function(int) checkStatus;

  const _ProjectSyncTile({
    required this.project,
    required this.onSync,
    required this.checkStatus,
  });

  @override
  State<_ProjectSyncTile> createState() => _ProjectSyncTileState();
}

class _ProjectSyncTileState extends State<_ProjectSyncTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: widget.checkStatus(widget.project.id),
      builder: (ctx, snap) {
        final status = snap.data ?? "never";
        Color statusColor;
        Color statusBg;
        String statusLabel;
        if (status == "synced") {
          statusColor = AppTheme.syncDone;
          statusBg = const Color(0xFFEEFBF3);
          statusLabel = "● 已同步";
        } else if (status == "updated") {
          statusColor = AppTheme.syncUpdated;
          statusBg = const Color(0xFFFFF7ED);
          statusLabel = "● 有内容更新";
        } else {
          statusColor = AppTheme.syncNone;
          statusBg = const Color(0xFFF3F4F6);
          statusLabel = "● 未同步";
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FC),
                    borderRadius: _isExpanded
                        ? const BorderRadius.vertical(top: Radius.circular(16))
                        : BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.folder_open_rounded, size: 18, color: AppTheme.onSurfaceMuted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.project.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.onSurface,
                          ),
                        ),
                      ),
                      Icon(
                        _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: AppTheme.onSurfaceMuted,
                      ),
                    ],
                  ),
                ),
              ),
              if (_isExpanded)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 11,
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: widget.onSync,
                        icon: const Icon(Icons.sync_rounded, size: 14, color: Colors.white),
                        label: const Text(
                          "同步至 Obsidian",
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF211F26),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.onSurface)),
  );
}
