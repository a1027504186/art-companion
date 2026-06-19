import "dart:io";
import "dart:convert";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:drift/drift.dart" show Value;
import "../../core/database/app_database.dart";
import "../../core/services/api_service.dart";
import "../../core/services/share_service.dart";
import "../../core/theme/app_theme.dart";
import "../../shared/providers/database_provider.dart";
import "package:go_router/go_router.dart";
import "package:file_picker/file_picker.dart";
import "widgets/rating_dialog.dart";
import "widgets/chip_drawer.dart";

final _projectProvider = FutureProvider.family<Project?, int>((ref, projectId) async {
  final db = ref.read(databaseProvider);
  final list = await db.getAllProjects();
  try {
    return list.firstWhere((p) => p.id == projectId);
  } catch (_) {
    return null;
  }
});

final _projectInspirationsCountProvider = FutureProvider.family<int, int>((ref, projectId) async {
  final db = ref.read(databaseProvider);
  final all = await db.getAllInspirations();
  int count = 0;
  for (final ins in all) {
    try {
      final List<int> pIds = (jsonDecode(ins.projectIdsJson) as List).cast<int>();
      if (pIds.contains(projectId)) {
        count++;
      }
    } catch (_) {}
  }
  return count;
});

final _projectChipsProvider = FutureProvider.family<List<PromptChip>, int>((ref, projectId) async {
  final db = ref.read(databaseProvider);
  final allIns = await db.getAllInspirations();
  final List<PromptChip> chips = [];
  for (final ins in allIns) {
    try {
      final List<int> pIds = (jsonDecode(ins.projectIdsJson) as List).cast<int>();
      if (pIds.contains(projectId)) {
        final insChips = await db.getChipsByInspiration(ins.id);
        chips.addAll(insChips);
      }
    } catch (_) {}
  }
  return chips;
});

class GeneratingState {
  final String prompt;
  final String? referenceImagePath;
  GeneratingState({required this.prompt, this.referenceImagePath});
}

final _isGeneratingProvider = StateProvider<bool>((ref) => false);
final _generatingStateProvider = StateProvider<GeneratingState?>((ref) => null);

class ChatPage extends ConsumerStatefulWidget {
  final int? projectId;
  const ChatPage({super.key, this.projectId});
  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _promptCtrl = TextEditingController();
  String? _errorMsg;
  final _api = ApiService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  String _selectedSize = "auto";
  String _selectedQuality = "auto";
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    _api.init();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedSize = prefs.getString("api_image_size") ?? "auto";
      _selectedQuality = prefs.getString("api_image_quality") ?? "auto";
    });
  }

  Future<void> _saveSettings(String size, String quality) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("api_image_size", size);
    await prefs.setString("api_image_quality", quality);
    await _api.updateConfig(
      baseUrl: _api.currentBaseUrl,
      apiKey: prefs.getString("api_key") ?? "",
      imageSize: size,
      imageQuality: quality,
    );
  }

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() => _selectedImagePath = result.files.single.path);
    }
  }

  Future<void> _generate() async {
    final prompt = _promptCtrl.text.trim();
    if (prompt.isEmpty) return;
    if (!_api.isConfigured) {
      setState(() => _errorMsg = "API not configured. Go to Profile to set up.");
      return;
    }

    final isGenerating = ref.read(_isGeneratingProvider);
    if (isGenerating) return;

    final String? refPath = _selectedImagePath; // 暂存参考图路径

    ref.read(_isGeneratingProvider.notifier).state = true;
    ref.read(_generatingStateProvider.notifier).state = GeneratingState(
      prompt: prompt,
      referenceImagePath: refPath,
    );
    
    setState(() {
      _errorMsg = null;
      _promptCtrl.clear();
      _selectedImagePath = null; // 立即清除对话框上的缩略图预览
    });

    try {
      final String? path;
      if (refPath != null) {
        path = await _api.editImage(
          prompt: prompt,
          imagePath: refPath,
          size: _selectedSize,
          quality: _selectedQuality,
        );
      } else {
        path = await _api.generateImage(
          prompt: prompt,
          size: _selectedSize,
          quality: _selectedQuality,
        );
      }

      if (path == null) throw const ApiException("No image returned");
      final db = ref.read(databaseProvider);
      
      // Determine cost based on model/settings (dall-e-3 defaults to 0.08, others 0.04)
      final double computedCost = _api.currentImageModel.contains("dall-e-3") ? 0.08 : 0.04;
      
      await db.insertGeneratedImage(GeneratedImagesCompanion.insert(
        projectId: widget.projectId ?? 0,
        prompt: prompt,
        imagePath: path,
        referenceImagePath: Value(refPath), // 存入数据库
        cost: Value(computedCost),
      ));

      // Update project total cost
      if (widget.projectId != null) {
        final projects = await db.getAllProjects();
        final project = projects.firstWhere((p) => p.id == widget.projectId);
        await db.updateProject(project.copyWith(
          totalCost: project.totalCost + computedCost,
        ));
      }

      ref.read(_isGeneratingProvider.notifier).state = false;
      ref.read(_generatingStateProvider.notifier).state = null;
    } on ApiException catch (e) {
      ref.read(_isGeneratingProvider.notifier).state = false;
      ref.read(_generatingStateProvider.notifier).state = null;
      if (mounted) {
        setState(() => _errorMsg = e.message);
      }
    } catch (e) {
      ref.read(_isGeneratingProvider.notifier).state = false;
      ref.read(_generatingStateProvider.notifier).state = null;
      if (mounted) {
        setState(() => _errorMsg = e.toString());
      }
    }
  }

  Future<void> _showCompleteProjectDialog(BuildContext context, int projectId) async {
    final db = ref.read(databaseProvider);
    final projects = await db.getAllProjects();
    final project = projects.firstWhere((p) => p.id == projectId);
    
    final prefs = await SharedPreferences.getInstance();
    final retroCtrl = TextEditingController(text: prefs.getString("project_retro_$projectId") ?? "");
    final feedbackCtrl = TextEditingController(text: prefs.getString("project_feedback_$projectId") ?? "");
    
    if (!context.mounted) return;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text("结题项目: ${project.name}"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "请在此记录您的避坑反思与外部反馈，以便归档至知识库。",
                style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceMuted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: retroCtrl,
                maxLines: 3,
                style: const TextStyle(color: AppTheme.onSurface),
                decoration: const InputDecoration(
                  labelText: "避坑反思 (Retrospective)",
                  hintText: "遇到了什么问题？下次如何避免？",
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: feedbackCtrl,
                maxLines: 2,
                style: const TextStyle(color: AppTheme.onSurface),
                decoration: const InputDecoration(
                  labelText: "外部反馈 (External Feedback)",
                  hintText: "客户或同行的反馈意见...",
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("取消", style: TextStyle(color: AppTheme.onSurfaceMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              await prefs.setString("project_retro_$projectId", retroCtrl.text.trim());
              await prefs.setString("project_feedback_$projectId", feedbackCtrl.text.trim());
              
              final updated = project.copyWith(
                status: "completed",
                closedAt: Value(DateTime.now()),
              );
              await db.updateProject(updated);
              
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("项目已成功结题并归档！"), backgroundColor: AppTheme.syncDone)
                );
                Navigator.of(context).pop(); // Back to home page since project is completed
              }
            },
            child: const Text("完成并归档"),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("提示词已成功复制到剪贴板！"),
          backgroundColor: AppTheme.syncDone,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    const SizedBox(height: 20),
                    const Text(
                      "生图配置",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "图片尺寸",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedSize,
                      dropdownColor: Colors.white,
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
                      items: const [
                        DropdownMenuItem(value: "auto", child: Text("自动 (Auto)")),
                        DropdownMenuItem(value: "1024x1024", child: Text("1:1 正方形 (1024x1024)")),
                        DropdownMenuItem(value: "1024x1792", child: Text("9:16 竖屏 (1024x1792)")),
                        DropdownMenuItem(value: "1792x1024", child: Text("16:9 横屏 (1792x1024)")),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _selectedSize = v);
                          setModalState(() {});
                          _saveSettings(v, _selectedQuality);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "图片质量",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedQuality,
                      dropdownColor: Colors.white,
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
                      items: const [
                        DropdownMenuItem(value: "auto", child: Text("自动 (Auto)")),
                        DropdownMenuItem(value: "standard", child: Text("标准 (Standard)")),
                        DropdownMenuItem(value: "hd", child: Text("高清 (HD)")),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _selectedQuality = v);
                          setModalState(() {});
                          _saveSettings(_selectedSize, v);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    if (widget.projectId != null) ...[
                      const Divider(color: Color(0xFFE5E7EB)),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.archive_outlined, color: Colors.orange),
                        title: const Text(
                          "结题并归档项目",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 15),
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          _showCompleteProjectDialog(context, widget.projectId!);
                        },
                      ),
                    ],
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showImagePreview(String path) {
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: Container(
                color: Colors.black.withValues(alpha: 0.9),
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.file(
                File(path),
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 32),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = ref.watch(imagesByProjectProvider(widget.projectId ?? 0));
    final isGenerating = ref.watch(_isGeneratingProvider);
    final generatingState = ref.watch(_generatingStateProvider);

    final projectAsync = widget.projectId != null
        ? ref.watch(_projectProvider(widget.projectId!))
        : null;

    final insCountAsync = widget.projectId != null
        ? ref.watch(_projectInspirationsCountProvider(widget.projectId!))
        : null;

    final chipsAsync = widget.projectId != null
        ? ref.watch(_projectChipsProvider(widget.projectId!))
        : null;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28, color: AppTheme.onSurface),
          onPressed: () => context.go("/home"),
        ),
        titleSpacing: 0,
        title: projectAsync != null
            ? projectAsync.when(
                loading: () => const Text("加载中...", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                error: (e, _) => const Text("AI 创作作战台"),
                data: (project) {
                  if (project == null) return const Text("AI 创作作战台");
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
                      ),
                      const SizedBox(height: 2),
                      insCountAsync != null
                          ? insCountAsync.when(
                              loading: () => Text("目标: ${project.goal}", style: const TextStyle(fontSize: 10, color: AppTheme.onSurfaceMuted)),
                              error: (e, s) => Text("目标: ${project.goal}", style: const TextStyle(fontSize: 10, color: AppTheme.onSurfaceMuted)),
                              data: (count) => Text(
                                "目标: ${project.goal} · 绑$count素材 · 累计成本: ￥${project.totalCost.toStringAsFixed(2)}",
                                style: const TextStyle(fontSize: 10, color: AppTheme.onSurfaceMuted, fontWeight: FontWeight.w500),
                              ),
                            )
                          : Text("目标: ${project.goal}", style: const TextStyle(fontSize: 10, color: AppTheme.onSurfaceMuted)),
                    ],
                  );
                },
              )
            : const Text("AI 创作作战台"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: AppTheme.onSurface),
            tooltip: "生图参数与归档配置",
            onPressed: _showSettingsSheet,
          ),
          IconButton(
            icon: const Icon(Icons.tips_and_updates_outlined, color: AppTheme.onSurface),
            tooltip: "查看全部灵感芯片",
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: ChipDrawer(
        inspirationId: null,
        onChipTapped: (chip) {
          final current = _promptCtrl.text;
          _promptCtrl.text = current.isEmpty ? chip : "$current, $chip";
          _scaffoldKey.currentState?.closeEndDrawer();
        },
      ),
      body: Stack(
        children: [
          // Message Flow List
          Positioned.fill(
            child: images.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
              error: (e, _) => Center(child: Text("Error: $e")),
              data: (imgs) {
                if (imgs.isEmpty && !isGenerating) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_search_rounded, size: 48, color: AppTheme.onSurfaceMuted),
                        SizedBox(height: 12),
                        Text(
                          "在下方输入提示词或点击灵感芯片来生成图像",
                          style: TextStyle(color: AppTheme.onSurfaceMuted, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }
                return _buildChatList(imgs, isGenerating, generatingState);
              },
            ),
          ),
          
          // Floating Bottom Input capsule bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomInputArea(chipsAsync, isGenerating),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInputArea(AsyncValue<List<PromptChip>>? chipsAsync, bool isGenerating) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          // Muted error display if any
          if (_errorMsg != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                _errorMsg!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),

          // Horizontal scroll row for Project Associated Inspirations Chips
          if (chipsAsync != null)
            chipsAsync.when(
              loading: () => const SizedBox(height: 8),
              error: (e, s) => const SizedBox(),
              data: (chips) {
                if (chips.isEmpty) return const SizedBox();
                return Container(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 16, right: 8),
                        child: Text(
                          "💡 灵感",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF6B00),
                          ),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 30,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: chips.length,
                            itemBuilder: (context, index) {
                              final chip = chips[index];
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ActionChip(
                                  label: Text(
                                    "${chip.namespace}${chip.content}",
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                  backgroundColor: const Color(0xFFF3F4F6),
                                  labelStyle: const TextStyle(color: Color(0xFF4B5563)),
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                                  onPressed: () {
                                    final current = _promptCtrl.text;
                                    _promptCtrl.text = current.isEmpty ? chip.content : "$current, ${chip.content}";
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          
          // Send inputs row (LLelf)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            child: Column(
              children: [
                if (_selectedImagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12, left: 48),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE5E7EB)),
                              image: DecorationImage(
                                image: FileImage(File(_selectedImagePath!)),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: -8,
                            right: -8,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedImagePath = null),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xFF6B7280),
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(2),
                                child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add_rounded, size: 26, color: Color(0xFF6B7280)),
                      onPressed: _pickImage,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F9FC),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.centerLeft,
                        child: TextField(
                          controller: _promptCtrl,
                          maxLines: 1,
                          style: const TextStyle(color: AppTheme.onSurface, fontSize: 13, fontWeight: FontWeight.w500),
                          decoration: const InputDecoration(
                            hintText: "输入指令或发送参考图...",
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          onSubmitted: (_) => _generate(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: isGenerating ? null : _generate,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: Color(0xFF211F26),
                          shape: BoxShape.circle,
                        ),
                        child: isGenerating 
                            ? const Padding(
                                padding: EdgeInsets.all(10),
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatList(List<GeneratedImage> imgs, bool isGenerating, GeneratingState? generatingState) {
    final hasActiveLoading = isGenerating && generatingState != null;
    final totalCount = imgs.length * 2 + (hasActiveLoading ? 2 : 0);

    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 160), // extra bottom padding for input bar
      itemCount: totalCount,
      itemBuilder: (context, index) {
        if (hasActiveLoading) {
          if (index == 0) {
            return _buildAiLoadingBubble();
          } else if (index == 1) {
            return _buildUserPromptBubble(generatingState.prompt, referenceImagePath: generatingState.referenceImagePath);
          } else {
            final historyIndex = index - 2;
            final imgIndex = historyIndex ~/ 2;
            final img = imgs[imgIndex];
            if (historyIndex.isEven) {
              return _buildAiImageBubble(img);
            } else {
              return _buildUserPromptBubble(img.prompt, referenceImagePath: img.referenceImagePath);
            }
          }
        } else {
          final imgIndex = index ~/ 2;
          final img = imgs[imgIndex];
          if (index.isEven) {
            return _buildAiImageBubble(img);
          } else {
            return _buildUserPromptBubble(img.prompt, referenceImagePath: img.referenceImagePath);
          }
        }
      },
    );
  }

  Widget _buildUserPromptBubble(String prompt, {String? referenceImagePath}) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(left: 60, right: 4, top: 8, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: Color(0xFF211F26),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (referenceImagePath != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(referenceImagePath),
                    width: 120,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            Text(
              prompt,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiLoadingBubble() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bot Icon
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFFE5E7EB),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.android_rounded, size: 18, color: Color(0xFF4B5563)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text bubble
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(4),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: const Text(
                    "正在分析提示词，构思并绘制中，请稍候...",
                    style: TextStyle(color: AppTheme.onSurface, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Loading Shimmer image card
                Container(
                  width: 280,
                  height: 220,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB), width: 0.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: AppTheme.primary),
                      ),
                      SizedBox(height: 12),
                      Text(
                        "AI 生图生成中...",
                        style: TextStyle(color: AppTheme.onSurfaceMuted, fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiImageBubble(GeneratedImage img) {
    final hasStar = img.starRating > 0;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bot Icon
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFFE5E7EB),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.android_rounded, size: 18, color: Color(0xFF4B5563)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text explanation bubble (sOIIY style)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(4),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Text(
                    img.thinkingLog.isNotEmpty ? img.thinkingLog : "没问题！我已经针对您的提示词进行了解析与风格优化，为您生成了如下画面：",
                    style: const TextStyle(color: AppTheme.onSurface, fontSize: 13, height: 1.5, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Generated image card (LCGX1 style)
                Container(
                  width: 280,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB), width: 0.5),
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Clip Image
                      GestureDetector(
                        onTap: () => _showImagePreview(img.imagePath),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          child: Image.file(
                            File(img.imagePath),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 200,
                          ),
                        ),
                      ),
                      
                      // Details section (H7PEP3 style)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "PROMPT",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.onSurfaceMuted,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              img.prompt,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.onSurface,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.copy_rounded, size: 16, color: AppTheme.onSurfaceMuted),
                                      tooltip: "复制提示词",
                                      onPressed: () => _copyToClipboard(img.prompt),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.refresh_rounded, size: 16, color: AppTheme.onSurfaceMuted),
                                      tooltip: "重新生成",
                                      onPressed: () {
                                        _promptCtrl.text = img.prompt;
                                        _generate();
                                      },
                                    ),
                                  ],
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    _promptCtrl.text = img.prompt;
                                  },
                                  icon: const Icon(Icons.tune_rounded, size: 14, color: Color(0xFFFF6B00)),
                                  label: const Text(
                                    "微调风格",
                                    style: TextStyle(color: Color(0xFFFF6B00), fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                  style: TextButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFF7ED),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const Divider(height: 1, color: Color(0xFFE5E7EB)),

                      // Rating and defect tags section
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: List.generate(5, (starIdx) {
                                    final ratingVal = starIdx + 1;
                                    final hasStar = img.starRating >= ratingVal;
                                    return GestureDetector(
                                      onTap: () => _rateDirectly(img, ratingVal),
                                      child: Padding(
                                        padding: const EdgeInsets.only(right: 4),
                                        child: Icon(
                                          hasStar ? Icons.star_rounded : Icons.star_outline_rounded,
                                          color: hasStar ? AppTheme.starColor : AppTheme.onSurfaceMuted,
                                          size: 24,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                                if (hasStar)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: (img.starRating >= 4 ? AppTheme.syncDone : AppTheme.syncUpdated).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      img.starRating >= 4 ? "HD" : "Draft",
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: img.starRating >= 4 ? AppTheme.syncDone : AppTheme.syncUpdated,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            
                            // Defect tags
                            if (hasStar && img.starRating <= 3) ...[
                              const SizedBox(height: 6),
                              Builder(builder: (ctx) {
                                try {
                                  final List<dynamic> defects = jsonDecode(img.defectTagsJson);
                                  if (defects.isNotEmpty) {
                                    return Wrap(
                                      spacing: 4,
                                      runSpacing: 4,
                                      children: defects.map((d) => Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.redAccent.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          d.toString(),
                                          style: const TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.w500),
                                        ),
                                      )).toList(),
                                    );
                                  }
                                } catch (_) {}
                                return const SizedBox();
                              }),
                            ],
                            
                            const SizedBox(height: 6),
                            const Divider(height: 1, color: Color(0xFFE5E7EB)),
                            const SizedBox(height: 4),
                            
                            // Save / share / more actions
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.download_rounded, size: 20),
                                  tooltip: "保存到相册",
                                  onPressed: () => _saveRawImageToGallery(img.imagePath),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.share_rounded, size: 20),
                                  tooltip: "导出拍立得卡片",
                                  onPressed: () => _exportPolaroid(img),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.more_vert_rounded, size: 20),
                                  tooltip: "更多操作",
                                  onPressed: () => _showImageOptions(context, img),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _rateDirectly(GeneratedImage img, int rating) async {
    final db = ref.read(databaseProvider);
    if (rating <= 3) {
      List<String> initialDefects = [];
      try {
        initialDefects = (jsonDecode(img.defectTagsJson) as List).cast<String>();
      } catch (_) {}

      await showDialog(
        context: context,
        builder: (_) => RatingDialog(
          initialStars: rating,
          initialDefects: initialDefects,
          onSaved: (stars, defects) async {
            await db.updateGeneratedImage(img.copyWith(
              starRating: stars,
              defectTagsJson: jsonEncode(defects),
            ));
          },
        ),
      );
    } else {
      await db.updateGeneratedImage(img.copyWith(
        starRating: rating,
        defectTagsJson: "[]",
      ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("已评分 $rating 星！已归档为交付成果"),
            backgroundColor: AppTheme.syncDone,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }

  Future<void> _saveRawImageToGallery(String imagePath) async {
    await ShareService.saveImageToGallery(context, imagePath);
  }

  Future<void> _exportPolaroid(GeneratedImage img) async {
    final db = ref.read(databaseProvider);
    final projects = await db.getAllProjects();
    final project = projects.firstWhere(
      (p) => p.id == img.projectId,
      orElse: () => Project(
        id: 0,
        name: "未分类项目",
        goal: "",
        status: "active",
        totalCost: 0,
        createdAt: DateTime.now(),
        closedAt: null,
        coverImagePath: null,
      ),
    );
    final prefs = await SharedPreferences.getInstance();
    final retrospective = prefs.getString("project_retro_${project.id}") ?? "";

    if (!mounted) return;
    await ShareService.exportWidgetToGallery(
      context,
      PolaroidShareCard(
        image: img,
        projectName: project.name,
        retrospective: retrospective,
      ),
      "polaroid_${img.id}.png",
    );
  }

  Future<void> _rateExisting(GeneratedImage img) async {
    List<String> initialDefects = [];
    try {
      initialDefects = (jsonDecode(img.defectTagsJson) as List).cast<String>();
    } catch (_) {}

    await showDialog(
      context: context,
      builder: (_) => RatingDialog(
        initialStars: img.starRating,
        initialDefects: initialDefects,
        onSaved: (stars, defects) async {
          final db = ref.read(databaseProvider);
          await db.updateGeneratedImage(img.copyWith(starRating: stars, defectTagsJson: jsonEncode(defects)));
        },
      ),
    );
  }

  Future<void> _showImageOptions(BuildContext context, GeneratedImage img) async {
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
            leading: const Icon(Icons.star_rounded, color: AppTheme.starColor),
            title: const Text("评价与反馈", style: TextStyle(color: AppTheme.onSurface)),
            onTap: () {
              Navigator.pop(ctx);
              _rateExisting(img);
            },
          ),
          ListTile(
            leading: const Icon(Icons.download_rounded, color: AppTheme.primary),
            title: const Text("保存原图至相册", style: TextStyle(color: AppTheme.onSurface)),
            onTap: () {
              Navigator.pop(ctx);
              _saveRawImageToGallery(img.imagePath);
            },
          ),
          ListTile(
            leading: const Icon(Icons.share_rounded, color: AppTheme.primary),
            title: const Text("导出拍立得卡片", style: TextStyle(color: AppTheme.onSurface)),
            onTap: () {
              Navigator.pop(ctx);
              _exportPolaroid(img);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}