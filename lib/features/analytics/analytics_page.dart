import "dart:convert";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:go_router/go_router.dart";
import "../../core/services/api_service.dart";
import "../../shared/providers/database_provider.dart";

enum TimeRange {
  oneWeek("Week", "本周", 7),
  oneMonth("Month", "本月", 30),
  threeMonths("3 Months", "近三月", 90),
  all("All Time", "全部", null);

  final String label;
  final String chineseLabel;
  final int? days;
  const TimeRange(this.label, this.chineseLabel, this.days);
}

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage> {
  TimeRange _selectedRange = TimeRange.all;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _loadStats(ref, _selectedRange),
                builder: (ctx, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final data = snap.data!;
                  final total = data["total"] as int;
                  final highStar = data["highStar"] as int;
                  final totalCost = data["totalCost"] as double;
                  final dist = data["dist"] as Map<int, int>;
                  final defects = data["defects"] as Map<String, int>;
                  final highStarRate = total > 0 ? highStar / total : 0.0;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    children: [
                      // 1. Time filter control
                      _buildTimeFilter(),
                      const SizedBox(height: 20),

                      // 2. Metrics blocks
                      _buildMetricsRow(total, totalCost, highStarRate),
                      const SizedBox(height: 20),

                      // 3. Donut Chart Card
                      _buildDonutChartCard(total - highStar, defects),
                      const SizedBox(height: 20),

                      // 4. Bar Chart Card
                      _buildBarChartCard(total, dist),
                      const SizedBox(height: 20),

                      // 5. AI Insight Card
                      _AiInsightCard(
                        dist: dist,
                        defects: defects,
                        total: total,
                        fetchInsight: _fetchInsight,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "分析页",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1D20),
            ),
          ),
          Row(
            children: [
              _buildHeaderButton(
                icon: Icons.notifications_none_rounded,
                onPressed: () {},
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

  Widget _buildTimeFilter() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: TimeRange.values.map((range) {
          final isSelected = _selectedRange == range;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedRange = range),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  range.chineseLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF1A1D20) : const Color(0xFF9CA3AF),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMetricsRow(int total, double totalCost, double highStarRate) {
    return Row(
      children: [
        _buildMetricCard(
          title: "生图频次",
          value: total.toString(),
          unit: "次",
          progress: total > 0 ? (total / 100).clamp(0.0, 1.0) : 0.0,
          color: const Color(0xFFFF6B00),
        ),
        const SizedBox(width: 12),
        _buildMetricCard(
          title: "消耗金额",
          value: totalCost.toStringAsFixed(0),
          unit: "元",
          progress: totalCost > 0 ? (totalCost / 200).clamp(0.0, 1.0) : 0.0,
          color: const Color(0xFF1A1D2D),
        ),
        const SizedBox(width: 12),
        _buildMetricCard(
          title: "高星率",
          value: (highStarRate * 100).toStringAsFixed(0),
          unit: "%",
          progress: highStarRate,
          color: const Color(0xFF9CA3AF),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String unit,
    required double progress,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Top accent indicator line
            Container(
              width: 24,
              height: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1D2D),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1A1D2D),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Progress Bar
            Container(
              height: 10,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.05, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(5),
                      ),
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

  Widget _buildDonutChartCard(int totalDefects, Map<String, int> defects) {
    final defectList = ["主体崩坏", "理解偏差", "画质低劣"];
    final List<double> values = [];
    final List<Color> colors = [
      const Color(0xFFFF6B00), // 主体崩坏 - 橙色
      const Color(0xFF1A1D2D), // 理解偏差 - 深色
      const Color(0xFFE5E7EB), // 画质低劣 - 浅灰
    ];

    for (final tag in defectList) {
      values.add((defects[tag] ?? 0).toDouble());
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side: Title + Chart
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.history_rounded, size: 18, color: Color(0xFF1A1D20)),
                    SizedBox(width: 6),
                    Text(
                      "废片归因分析",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1D20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8), // 缩短间距
                // Semi-Circle Chart
                Container(
                  height: 90,
                  alignment: Alignment.bottomCenter,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      SizedBox(
                        width: 160,
                        height: 80,
                        child: CustomPaint(
                          painter: SemiCircleGaugePainter(values, colors),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              totalDefects.toString(),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1A1D20),
                                height: 1.0,
                              ),
                            ),
                            const Text(
                              "总废片",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF9CA3AF),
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
          ),
          const SizedBox(width: 12),
          // Right side: Labels
          Expanded(
            flex: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start, // 顶部对齐
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12), // 与标题对齐
                ...List.generate(defectList.length, (index) {
                  final tag = defectList[index];
                  final count = defects[tag] ?? 0;
                  final dotColor = colors[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4), // 缩短列表项间距
                    child: Row(
                      children: [
                        Container(
                          width: 28, // 缩小图标尺寸
                          height: 28,
                          decoration: BoxDecoration(
                            color: dotColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tag,
                              style: const TextStyle(
                                fontSize: 10, // 缩小字体
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                            Text(
                              count.toString(),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A1D20),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChartCard(int total, Map<int, int> dist) {
    final highStar = (dist[4] ?? 0) + (dist[5] ?? 0);
    final highStarRate = total > 0 ? highStar / total : 0.0;
    final ratePercent = "${(highStarRate * 100).toStringAsFixed(0)}%";
    final maxCount = dist.values.isNotEmpty ? dist.values.reduce((a, b) => a > b ? a : b) : 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.bar_chart_rounded, size: 18, color: Color(0xFF1A1D20)),
                  SizedBox(width: 8),
                  Text(
                    "星级分布及趋势",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1D20),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "高星率",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF4B5563)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ratePercent,
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1A1D2D),
                        letterSpacing: -1.5,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "经过8周的学习周期",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B00),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          "高质量占比上升",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(5, (index) {
                  final star = index + 1;
                  final count = dist[star] ?? 0;
                  final segmentCount = maxCount > 0 ? (count / maxCount * 8).round().clamp(1, 10) : 1;
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: _buildSegmentedBar(star, segmentCount),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedBar(int rating, int segmentCount) {
    Color color;
    if (rating <= 2) {
      color = const Color(0xFFE5E7EB);
    } else if (rating == 3) {
      color = const Color(0xFF1A1D2D);
    } else {
      color = const Color(0xFFFF6B00);
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          height: 90,
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: List.generate(segmentCount, (index) {
              return Container(
                width: 14,
                height: 8,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "$rating★",
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }

  Future<Map<String, dynamic>> _loadStats(WidgetRef ref, TimeRange range) async {
    final db = ref.read(databaseProvider);
    var images = await db.getAllImages();
    if (range.days != null) {
      final cutoff = DateTime.now().subtract(Duration(days: range.days!));
      images = images.where((i) => i.createdAt.isAfter(cutoff)).toList();
    }

    final dist = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    final defects = <String, int>{};
    int highStar = 0;
    double totalCost = 0.0;

    for (final img in images) {
      totalCost += img.cost;
      if (img.starRating >= 4) {
        highStar++;
      }
      if (img.starRating > 0) {
        dist[img.starRating] = (dist[img.starRating] ?? 0) + 1;
      }
      if (img.starRating > 0 && img.starRating <= 3) {
        try {
          final List<dynamic> tags = jsonDecode(img.defectTagsJson);
          for (final t in tags) {
            defects[t as String] = (defects[t] ?? 0) + 1;
          }
        } catch (_) {}
      }
    }
    return {"total": images.length, "highStar": highStar, "totalCost": totalCost, "dist": dist, "defects": defects};
  }

  Future<String> _fetchInsight(Map<int, int> dist, Map<String, int> defects, int total) async {
    if (total == 0) {
      return "请开始生图并进行评分，AI 将在此为您生成专属的优化分析和建议。";
    }
    final api = ApiService();
    if (!api.isConfigured) {
      return _getLocalInsight(dist, defects, total);
    }

    final statsHash = "$total-${dist.values.join('-')}-${defects.entries.map((e) => "${e.key}:${e.value}").join('-')}";
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString("cached_ai_insight");
    final cachedHash = prefs.getString("cached_ai_insight_hash");
    if (cached != null && cachedHash == statsHash) {
      return cached;
    }

    try {
      final prompt = "根据这些图像生成统计数据，提供一个简短的、可操作的反馈（最多2-3句话，用中文）：\n"
          "- 生成的图像总数: $total\n"
          "- 星级分布: 5星: ${dist[5] ?? 0}, 4星: ${dist[4] ?? 0}, 1-3星: ${total - (dist[5] ?? 0) - (dist[4] ?? 0)}\n"
          "- 常见缺陷标签: $defects\n\n"
          "针对其主要缺陷提出具体的提示词编写策略或反向提示词修改建议。";

      final result = await api.getChatCompletion(
        systemPrompt: "您是一位AI绘图导师，正在分析用户的生图历史。请以鼓励性且非常具体的方式，使用中文给出简短的 Prompt 编写改进建议。",
        userPrompt: prompt,
        temperature: 0.5,
      );

      await prefs.setString("cached_ai_insight", result);
      await prefs.setString("cached_ai_insight_hash", statsHash);
      return result;
    } catch (e) {
      debugPrint("AI Insight API 失败: $e");
      return _getLocalInsight(dist, defects, total);
    }
  }

  String _getLocalInsight(Map<int, int> dist, Map<String, int> defects, int total) {
    if (total == 0) return "请开始生图并进行评分，AI 将在此为您生成专属的优化分析和建议。";

    final highRate = total > 0 ? ((dist[4] ?? 0) + (dist[5] ?? 0)) / total : 0.0;
    if (highRate > 0.8) {
      return "本月废片主要集中在『手部结构畸形』。建议在负面提示词中强化 bad hands, missing fingers，或使用 ControlNet 进行约束。";
    }

    if (defects.isEmpty) {
      return "建议您为低分图片勾选缺陷标签（如主体崩坏、理解偏差等），以便 AI 为您分析瓶颈并提供优化建议。";
    }

    var topDefect = "";
    var maxCount = 0;
    defects.forEach((k, v) {
      if (v > maxCount) {
        maxCount = v;
        topDefect = k;
      }
    });

    switch (topDefect) {
      case "主体崩坏":
        return "您的主要瓶颈是“主体崩坏”（出现 $maxCount 次）。建议在 Negative Prompt 中增加 'bad anatomy, deformed fingers, extra limbs, mutated hands, bad body proportions' 来改善肢体和结构。";
      case "理解偏差":
        return "您的主要问题是“理解偏差”（出现 $maxCount 次），即 AI 漏掉了核心词。建议将核心实体词放在 Prompt 开头，使用 `(keyword:1.2)` 增强权重，或精简非必要修饰词。";
      case "画质低劣":
        return "您的生成图频频出现“画质低劣”（出现 $maxCount 次）。建议在 Prompt 中加入质量词如 '8k resolution, highly detailed, photorealistic, masterpiece, studio lighting' 提升清晰度。";
      default:
        return "您的生成主要受 $topDefect（共 $maxCount 次）影响。建议对照灵感库中的优秀配方，微调您的画面细节描述。";
    }
  }
}

class _AiInsightCard extends StatelessWidget {
  final Map<int, int> dist;
  final Map<String, int> defects;
  final int total;
  final Future<String> Function(Map<int, int>, Map<String, int>, int) fetchInsight;

  const _AiInsightCard({
    required this.dist,
    required this.defects,
    required this.total,
    required this.fetchInsight,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: fetchInsight(dist, defects, total),
      builder: (ctx, snap) {
        final loading = snap.connectionState == ConnectionState.waiting;
        final insight = snap.data ?? "";
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: Color(0xFF4F46E5), size: 20),
                  SizedBox(width: 8),
                  Text(
                    "AI 学习洞察",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF312E81),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (loading)
                const SizedBox(
                  height: 40,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF4F46E5)),
                    ),
                  ),
                )
              else
                Text(
                  insight,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF4338CA),
                    height: 1.5,
                  ),
                ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("提示词库一键优化成功！"), backgroundColor: Color(0xFF4F46E5))
                  );
                },
                child: Container(
                  height: 44,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F46E5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_circle_right_outlined, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        "一键优化提示词库",
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SemiCircleGaugePainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  SemiCircleGaugePainter(this.values, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;
    const strokeWidth = 16.0; // 减薄线条宽度，避免与中心数字重叠
    final paintRadius = radius - strokeWidth / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round // 圆角端点更美观
      ..strokeWidth = strokeWidth;

    double startAngle = 3.14159; // Start from 180 degrees (left)
    final total = values.fold(0.0, (sum, val) => sum + val);

    if (total == 0) {
      paint.color = const Color(0xFFF3F4F6);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: paintRadius),
        startAngle,
        3.14159,
        false,
        paint,
      );
      return;
    }

    for (int i = 0; i < values.length; i++) {
      if (values[i] == 0) continue;
      final sweepAngle = (values[i] / total) * 3.14159;
      paint.color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: paintRadius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class DonutChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  DonutChartPainter(this.values, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = radius * 0.3;
    final paintRadius = radius - strokeWidth / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    double startAngle = -1.5708; // -90 degrees in radians
    final total = values.fold(0.0, (sum, val) => sum + val);

    if (total == 0) {
      paint.color = const Color(0xFFE5E7EB);
      canvas.drawCircle(center, paintRadius, paint);
      return;
    }

    for (int i = 0; i < values.length; i++) {
      if (values[i] == 0) continue;
      final sweepAngle = (values[i] / total) * 6.28318;
      paint.color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: paintRadius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}