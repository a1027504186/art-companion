import "dart:io";
import "package:drift/drift.dart";
import "package:drift/native.dart";
import "package:path_provider/path_provider.dart";
import "package:path/path.dart" as p;

part "app_database.g.dart";

class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get goal => text().withDefault(const Constant(""))();
  TextColumn get status => text().withDefault(const Constant("active"))();
  RealColumn get totalCost => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get closedAt => dateTime().nullable()();
  TextColumn get coverImagePath => text().nullable()();
}

class Inspirations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get url => text().nullable()();
  TextColumn get rawContent => text().withDefault(const Constant(""))();
  TextColumn get tagsJson => text().withDefault(const Constant("[]"))();
  TextColumn get thumbnailPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get projectIdsJson => text().withDefault(const Constant("[]"))();
}

class PromptChips extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get content => text()();
  TextColumn get namespace => text()();
  IntColumn get inspirationId => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class GeneratedImages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId => integer()();
  TextColumn get prompt => text()();
  TextColumn get imagePath => text()();
  TextColumn get referenceImagePath => text().nullable()(); // 新增参考图路径字段
  IntColumn get starRating => integer().withDefault(const Constant(0))();
  TextColumn get defectTagsJson => text().withDefault(const Constant("[]"))();
  TextColumn get thinkingLog => text().withDefault(const Constant(""))();
  RealColumn get cost => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [Projects, Inspirations, PromptChips, GeneratedImages])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) => m.createAll(),
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.addColumn(generatedImages, generatedImages.referenceImagePath);
        }
      },
    );
  }

  Future<List<Project>> getAllProjects() => select(projects).get();
  Stream<List<Project>> watchAllProjects() => select(projects).watch();
  Stream<List<Project>> watchActiveProjects() =>
      (select(projects)..where((t) => t.status.equals("active"))).watch();
  Future<int> insertProject(ProjectsCompanion entry) =>
      into(projects).insert(entry);
  Future<bool> updateProject(Project project) =>
      update(projects).replace(project);
  Future<int> deleteProject(int id) =>
      (delete(projects)..where((t) => t.id.equals(id))).go();

  Future<List<Inspiration>> getAllInspirations() => select(inspirations).get();
  Stream<List<Inspiration>> watchAllInspirations() =>
      (select(inspirations)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  Future<int> insertInspiration(InspirationsCompanion entry) =>
      into(inspirations).insert(entry);
  Future<bool> updateInspiration(Inspiration inspiration) =>
      update(inspirations).replace(inspiration);

  Future<List<PromptChip>> getChipsByInspiration(int inspirationId) =>
      (select(promptChips)..where((t) => t.inspirationId.equals(inspirationId))).get();
  Future<List<PromptChip>> getAllChips() => select(promptChips).get();
  Future<int> insertChip(PromptChipsCompanion entry) =>
      into(promptChips).insert(entry);

  Stream<List<GeneratedImage>> watchImagesByProject(int projectId) =>
      (select(generatedImages)
        ..where((t) => t.projectId.equals(projectId))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  Future<List<GeneratedImage>> getImagesByProject(int projectId) =>
      (select(generatedImages)..where((t) => t.projectId.equals(projectId))).get();
  Future<List<GeneratedImage>> getAllImages() => select(generatedImages).get();
  Stream<List<GeneratedImage>> watchAllImages() =>
      (select(generatedImages)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  Future<int> insertGeneratedImage(GeneratedImagesCompanion entry) =>
      into(generatedImages).insert(entry);
  Future<bool> updateGeneratedImage(GeneratedImage image) =>
      update(generatedImages).replace(image);

  Future<Map<int, int>> getStarDistribution() async {
    final all = await getAllImages();
    final Map<int, int> dist = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final img in all) {
      if (img.starRating > 0) {
        dist[img.starRating] = (dist[img.starRating] ?? 0) + 1;
      }
    }
    return dist;
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, "art_companion.db"));
    return NativeDatabase.createInBackground(file);
  });
}