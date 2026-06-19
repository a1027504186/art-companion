import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/database/app_database.dart";

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final allProjectsProvider = StreamProvider<List<Project>>((ref) {
  return ref.watch(databaseProvider).watchAllProjects();
});

final allInspirationsProvider = StreamProvider<List<Inspiration>>((ref) {
  return ref.watch(databaseProvider).watchAllInspirations();
});

final imagesByProjectProvider =
    StreamProvider.family<List<GeneratedImage>, int>((ref, projectId) {
  return ref.watch(databaseProvider).watchImagesByProject(projectId);
});