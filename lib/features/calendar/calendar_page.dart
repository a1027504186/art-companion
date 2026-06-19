import "dart:io";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:table_calendar/table_calendar.dart";
import "package:intl/intl.dart";
import "../../shared/providers/database_provider.dart";
import "../../core/database/app_database.dart";

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});
  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _TimelineEvent {
  final String time;
  final String title;
  final Widget? titleWidget;
  final String description;
  final Color circleColor;
  final Widget? extraWidget;
  final DateTime dateTime;

  _TimelineEvent({
    required this.time,
    required this.title,
    this.titleWidget,
    required this.description,
    required this.circleColor,
    this.extraWidget,
    required this.dateTime,
  });
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<GeneratedImage> _allImages = [];
  List<Inspiration> _allInspirations = [];
  List<Project> _allProjects = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = ref.read(databaseProvider);
    final imgs = await db.getAllImages();
    final ins = await db.getAllInspirations();
    final projs = await db.getAllProjects();
    if (mounted) {
      setState(() {
        _allImages = imgs;
        _allInspirations = ins;
        _allProjects = projs;
      });
    }
  }

  List<GeneratedImage> _eventsForDay(DateTime day) => _allImages.where((img) {
    final d = img.createdAt;
    return d.year == day.year && d.month == day.month && d.day == day.day;
  }).toList();

  Color _getDensityColor(int count) {
    if (count == 0) return Colors.transparent;
    if (count == 1) return const Color(0xFFF3F4F6);
    if (count <= 3) return const Color(0xFFE5E7EB);
    return const Color(0xFF9CA3AF);
  }

  Widget _buildCalendarDayCell(
    String label,
    Color bgColor,
    bool hasEvents, {
    bool isSelected = false,
    bool isToday = false,
    bool isOutside = false,
  }) {
    return Container(
      width: 38,
      height: 38,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: const Color(0xFF1A1D2D), width: 1.5)
            : null,
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: (isSelected || isToday) ? FontWeight.w700 : FontWeight.w500,
              color: isOutside
                  ? const Color(0xFFD1D5DB)
                  : (isSelected || isToday)
                      ? const Color(0xFF1A1D2D)
                      : const Color(0xFF4B5563),
            ),
          ),
          if (hasEvents) ...[
            const SizedBox(height: 2),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: Color(0xFF6B7280),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<_TimelineEvent> _buildTimelineEvents(DateTime day) {
    final List<_TimelineEvent> list = [];
    final df = DateFormat("HH:mm");

    // 1. Inspirations on this day
    final dayInspirations = _allInspirations.where((ins) => isSameDay(ins.createdAt, day)).toList();
    for (final ins in dayInspirations) {
      list.add(_TimelineEvent(
        time: df.format(ins.createdAt),
        title: ins.type == 'article' ? "剪藏灵感文章" : "收集灵感素材",
        description: ins.title,
        circleColor: const Color(0xFFEFF6FF), // blue
        dateTime: ins.createdAt,
      ));
    }

    // 2. Generated images on this day - Grouped by minute to show separate events if times differ
    final dayImages = _allImages.where((img) => isSameDay(img.createdAt, day)).toList();
    final Map<String, List<GeneratedImage>> groupedImages = {};
    for (final img in dayImages) {
      final key = df.format(img.createdAt);
      groupedImages.putIfAbsent(key, () => []).add(img);
    }

    groupedImages.forEach((timeKey, imgs) {
      final pId = imgs.first.projectId;
      Widget? titleWidget;
      
      if (pId != 0) {
        final proj = _allProjects.firstWhere((p) => p.id == pId, orElse: () => _allProjects.first);
        titleWidget = Row(
          children: [
            Text(
              "生成了 ${imgs.length} 张图",
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1D2D),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFFF6B00).withValues(alpha: 0.3)),
              ),
              child: Text(
                proj.name,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6B00),
                ),
              ),
            ),
          ],
        );
      }

      list.add(_TimelineEvent(
        time: timeKey,
        title: pId != 0 ? "" : "生成了 ${imgs.length} 张图",
        titleWidget: titleWidget,
        description: "",
        circleColor: const Color(0xFFFFF7ED), // orange
        extraWidget: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: imgs.map((img) {
              return GestureDetector(
                onTap: () => _showImagePreview(img.imagePath),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(img.imagePath),
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        dateTime: imgs.first.createdAt,
      ));
    });

    // 3. Projects STARTED on this day (Separate from images)
    final dayStartedProjects = _allProjects.where((p) => isSameDay(p.createdAt, day)).toList();
    for (final p in dayStartedProjects) {
      list.add(_TimelineEvent(
        time: df.format(p.createdAt),
        title: "启动新项目",
        description: "项目《${p.name}》已开启",
        circleColor: const Color(0xFFF0FDF4), // green
        dateTime: p.createdAt,
      ));
    }

    // 4. Projects closed/completed on this day
    final dayClosedProjects = _allProjects.where((p) => p.closedAt != null && isSameDay(p.closedAt!, day)).toList();
    for (final p in dayClosedProjects) {
      list.add(_TimelineEvent(
        time: df.format(p.closedAt!),
        title: "项目结案同步",
        description: "项目《${p.name}》已结案并同步至知识库",
        circleColor: const Color(0xFFFEF2F2), // red
        dateTime: p.closedAt!,
      ));
    }

    list.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return list;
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
    final selected = _selectedDay ?? _focusedDay;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildCustomHeader(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                children: [
                  // Calendar Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 16,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: TableCalendar(
                      firstDay: DateTime.utc(2024, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (d) => isSameDay(selected, d),
                      eventLoader: _eventsForDay,
                      locale: 'zh_CN',
                      headerVisible: false, // Hidden since we use custom header
                      onDaySelected: (sel, foc) => setState(() {
                        _selectedDay = sel;
                        _focusedDay = foc;
                      }),
                      calendarStyle: const CalendarStyle(
                        todayDecoration: BoxDecoration(color: Colors.transparent),
                        selectedDecoration: BoxDecoration(color: Colors.transparent),
                        markerDecoration: BoxDecoration(color: Colors.transparent),
                      ),
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                      ),
                      daysOfWeekStyle: const DaysOfWeekStyle(
                        weekdayStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w600),
                        weekendStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (context, day, focusedDay) {
                          final events = _eventsForDay(day);
                          final densityColor = _getDensityColor(events.length);
                          return _buildCalendarDayCell(day.day.toString(), densityColor, events.isNotEmpty);
                        },
                        outsideBuilder: (context, day, focusedDay) {
                          return _buildCalendarDayCell(day.day.toString(), Colors.transparent, false, isOutside: true);
                        },
                        selectedBuilder: (context, day, focusedDay) {
                          return _buildCalendarDayCell(
                            day.day.toString(),
                            const Color(0xFFD1D5DB),
                            _eventsForDay(day).isNotEmpty,
                            isSelected: true,
                          );
                        },
                        todayBuilder: (context, day, focusedDay) {
                          final events = _eventsForDay(day);
                          return _buildCalendarDayCell(
                            day.day.toString(),
                            const Color(0xFFF3F4F6),
                            events.isNotEmpty,
                            isToday: true,
                          );
                        },
                      ),
                    ),
                  ),

                  // Timeline Section
                  _buildTimelineSection(selected),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomHeader(BuildContext context) {
    final yearMonthStr = DateFormat("yyyy年M月", "zh_CN").format(_focusedDay);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {},
            child: Row(
              children: [
                Text(
                  yearMonthStr,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1D2D),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 24, color: Color(0xFF1A1D2D)),
              ],
            ),
          ),
          Row(
            children: [
              _buildHeaderButton(
                icon: Icons.search_rounded,
                onPressed: () {},
              ),
              const SizedBox(width: 12),
              _buildHeaderButton(
                icon: Icons.calendar_month_rounded,
                onPressed: () {},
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
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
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

  Widget _buildTimelineSection(DateTime selectedDay) {
    final events = _buildTimelineEvents(selectedDay);
    final dayStr = DateFormat("M月d日").format(selectedDay);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      margin: const EdgeInsets.only(top: 20, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    "$dayStr 纪要",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1D2D),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "${events.length} 项事件",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "收起详情",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.keyboard_arrow_up_rounded, size: 16, color: Color(0xFF4B5563)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Timeline Items
          if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  "当天暂无学习纪要。",
                  style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                ),
              ),
            )
          else
            Column(
              children: List.generate(events.length, (index) {
                final e = events[index];
                final isLast = index == events.length - 1;
                final dotMainColor = e.circleColor == const Color(0xFFEFF6FF)
                    ? const Color(0xFF3B82F6) // Blue
                    : e.circleColor == const Color(0xFFFFF7ED)
                        ? const Color(0xFFFF6B00) // Orange
                        : e.circleColor == const Color(0xFFFEF2F2)
                            ? const Color(0xFFEF4444) // Red
                            : e.circleColor == const Color(0xFFF0FDF4)
                                ? const Color(0xFF22C55E) // Green
                                : const Color(0xFF9CA3AF); // Grey

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left time
                      SizedBox(
                        width: 52,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            e.time,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ),
                      // Middle connector line and dot
                      SizedBox(
                        width: 32,
                        child: Column(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: e.circleColor,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: dotMainColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Right content
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            e.titleWidget ?? Text(
                              e.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1D2D),
                              ),
                            ),
                            if (e.description.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                e.description,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                            if (e.extraWidget != null) e.extraWidget!,
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}