import 'package:go_router/go_router.dart';
import '../../features/home/home_page.dart';
import '../../features/chat/chat_page.dart';
import '../../features/analytics/analytics_page.dart';
import '../../features/calendar/calendar_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/gallery/gallery_page.dart';
import '../../features/gallery/image_detail_page.dart';
import '../../features/gallery/project_detail_page.dart';
import '../../shared/widgets/main_scaffold.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainScaffold(child: child),
      routes: [
        GoRoute(path: '/home', builder: (c, s) => const HomePage()),
        GoRoute(
          path: '/gallery',
          builder: (c, s) => const GalleryPage(),
          routes: [
            GoRoute(
              path: 'image/:imageId',
              builder: (c, s) => ImageDetailPage(
                imageId: int.parse(s.pathParameters['imageId']!),
              ),
            ),
            GoRoute(
              path: 'project/:projectId',
              builder: (c, s) => ProjectDetailPage(
                projectId: int.parse(s.pathParameters['projectId']!),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/chat',
          builder: (c, s) => ChatPage(
            initialPrompt: s.uri.queryParameters['prompt'],
          ),
          routes: [
            GoRoute(
              path: ':projectId',
              builder: (c, s) => ChatPage(
                projectId: int.tryParse(s.pathParameters['projectId'] ?? ''),
                initialPrompt: s.uri.queryParameters['prompt'],
              ),
            ),
          ],
        ),
        GoRoute(path: '/analytics', builder: (c, s) => const AnalyticsPage()),
        GoRoute(path: '/calendar', builder: (c, s) => const CalendarPage()),
        GoRoute(path: '/profile', builder: (c, s) => const ProfilePage()),
      ],
    ),
  ],
);
