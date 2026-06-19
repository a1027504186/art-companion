import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";
import "../../core/database/app_database.dart";
import "../../core/theme/app_theme.dart";
import "../../shared/providers/database_provider.dart";
import "widgets/project_card.dart";
import "widgets/inspiration_card.dart";
import "widgets/add_inspiration_sheet.dart";
import "widgets/add_project_dialog.dart";

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _activeTab = 0; // 0 for Projects, 1 for Inspirations

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildCustomHeader(context),
            Expanded(
              child: _activeTab == 0 ? const _ProjectsTab() : const _InspirationsTab(),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 84.0), // Shift up to avoid floating bottom nav bar
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFF211F26),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D211F26),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            onPressed: () => _activeTab == 0 ? _addProject(context) : _addInspiration(context),
            icon: const Icon(Icons.add, color: Colors.white, size: 20),
            label: Text(
              _activeTab == 0 ? "新建项目" : "添加灵感",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left Tabs
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () => setState(() => _activeTab = 0),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "项目大厅",
                      style: TextStyle(
                        fontSize: _activeTab == 0 ? 20 : 18,
                        fontWeight: _activeTab == 0 ? FontWeight.w700 : FontWeight.w500,
                        color: _activeTab == 0 ? const Color(0xFF1A1D20) : const Color(0xFF9CA3AF),
                      ),
                    ),
                    if (_activeTab == 0) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: 32,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1D20),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 24),
              GestureDetector(
                onTap: () => setState(() => _activeTab = 1),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "灵感收集箱",
                      style: TextStyle(
                        fontSize: _activeTab == 1 ? 20 : 18,
                        fontWeight: _activeTab == 1 ? FontWeight.w700 : FontWeight.w500,
                        color: _activeTab == 1 ? const Color(0xFF1A1D20) : const Color(0xFF9CA3AF),
                      ),
                    ),
                    if (_activeTab == 1) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: 32,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1D20),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          // Right Actions
          Row(
            children: [
              _buildHeaderButton(
                icon: _activeTab == 0 ? Icons.filter_list_rounded : Icons.notifications_none_rounded,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_activeTab == 0 ? "项目筛选功能开发中" : "消息中心暂无新通知"),
                      duration: const Duration(seconds: 1),
                    )
                  );
                },
              ),
              const SizedBox(width: 12),
              _buildHeaderButton(
                icon: Icons.tune_rounded,
                onPressed: () => context.go("/profile"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton({required IconData icon, required VoidCallback onPressed}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 18, color: const Color(0xFF1A1D20)),
        onPressed: onPressed,
      ),
    );
  }

  void _addProject(BuildContext context) =>
      showDialog(context: context, builder: (_) => const AddProjectDialog());

  void _addInspiration(BuildContext context) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.cardColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => const AddInspirationSheet(),
  );
}

class _ProjectsTab extends ConsumerWidget {
  const _ProjectsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(allProjectsProvider);
    return projectsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text("加载项目错误: $e")),
      data: (projects) {
        if (projects.isEmpty) {
          return const Center(child: Text("暂无项目。点击右下方按钮新建一个吧！", style: TextStyle(color: AppTheme.onSurfaceMuted)));
        }

        final active = projects.where((p) => p.status == 'active').toList();
        final completed = projects.where((p) => p.status == 'completed').toList();

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            if (active.isNotEmpty) ...[
              const _SectionHeader(icon: Icons.star_border_rounded, title: "进行中", color: Color(0xFFF59E0B)),
              const SizedBox(height: 12),
              ...active.map((p) => ProjectCard(
                project: p,
                onTap: () => context.go("/chat/${p.id}"),
              )),
              const SizedBox(height: 16),
            ],
            if (completed.isNotEmpty) ...[
              const _SectionHeader(icon: Icons.check_circle_outline_rounded, title: "已结题", color: Color(0xFF10B981)),
              const SizedBox(height: 12),
              ...completed.map((p) => ProjectCard(
                project: p,
                onTap: () => context.go("/chat/${p.id}"),
              )),
            ],
            const SizedBox(height: 100), // Spacing for floating bottom bar
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  const _SectionHeader({required this.icon, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF211F26),
          ),
        ),
      ],
    );
  }
}

class _InspirationsTab extends ConsumerWidget {
  const _InspirationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insAsync = ref.watch(allInspirationsProvider);
    return insAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text("加载灵感错误: $e")),
      data: (inspirations) {
        if (inspirations.isEmpty) {
          return const Center(child: Text("暂无收集的灵感素材。", style: TextStyle(color: AppTheme.onSurfaceMuted)));
        }

        // Group inspirations by date
        final List<Inspiration> today = [];
        final List<Inspiration> yesterday = [];
        final List<Inspiration> older = [];

        final now = DateTime.now();
        final yest = now.subtract(const Duration(days: 1));

        for (final ins in inspirations) {
          if (_isSameDay(ins.createdAt, now)) {
            today.add(ins);
          } else if (_isSameDay(ins.createdAt, yest)) {
            yesterday.add(ins);
          } else {
            older.add(ins);
          }
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            if (today.isNotEmpty) ...[
              const _DateHeader(title: "今天"),
              ...today.map((ins) => InspirationCard(inspiration: ins)),
              const SizedBox(height: 16),
            ],
            if (yesterday.isNotEmpty) ...[
              const _DateHeader(title: "昨天"),
              ...yesterday.map((ins) => InspirationCard(inspiration: ins)),
              const SizedBox(height: 16),
            ],
            if (older.isNotEmpty) ...[
              const _DateHeader(title: "更早以前"),
              ...older.map((ins) => InspirationCard(inspiration: ins)),
            ],
            const SizedBox(height: 100), // Spacing for floating bottom bar
          ],
        );
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _DateHeader extends StatelessWidget {
  final String title;
  const _DateHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A1D20),
        ),
      ),
    );
  }
}