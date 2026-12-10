import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notenest/core/constants/app_constants.dart';
import 'package:notenest/data/datasources/local_saved_datasource.dart';
import 'package:notenest/data/datasources/remote_note_datasource.dart';
import 'package:notenest/data/datasources/user_notes_datasource.dart';
import 'package:notenest/data/models/note_model.dart';
import 'package:notenest/data/models/notification_model.dart';
import 'package:notenest/data/repositories/note_repository.dart';
import 'package:notenest/data/repositories/notification_repository.dart';
import 'package:notenest/logic/notifications/notifications_cubit.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('notenest_v4_test_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'uploaded notes persist in Hive and merge into Recent, Course, and Search',
    () async {
      final savedBox = await Hive.openBox<dynamic>(AppConstants.savedNotesBox);
      final userNotesBox = await Hive.openBox<dynamic>(
        AppConstants.userNotesBox,
      );
      final filesBox = await Hive.openBox<dynamic>(AppConstants.filesBox);

      final repo = NoteRepository(
        remoteDataSource: MockRemoteNoteDataSource(),
        localSavedDataSource: LocalSavedDataSource(savedBox),
        userNotesDataSource: UserNotesDataSource(
          notesBox: userNotesBox,
          filesBox: filesBox,
        ),
      );

      final uploaded = NoteModel(
        id: 'user_note_1',
        courseId: 'c_cs101',
        semesterId: 'sem_1',
        courseCode: 'CS101',
        title: 'NUML Midterm Solved Guide',
        description: 'Complete solved questions for CS101.',
        fileName: 'cs101_midterm.pdf',
        fileType: NoteFileType.pdf,
        category: NoteCategory.pastPaper,
        fileSizeLabel: '12.0 KB',
        authorName: 'Amina Khan',
        uploadedAt: DateTime.now(),
        previewContent: 'Preview text',
        uploaderId: 'amina@numl.edu.pk',
        isUserUploaded: true,
        resourceType: 'Past Paper',
        year: 2025,
      );
      final rawBytes = Uint8List.fromList([37, 80, 68, 70, 45, 49, 46, 52]);

      await repo.uploadNote(uploaded, rawBytes);

      final recent = await repo.getRecentNotes();
      expect(recent.first.id, 'user_note_1');

      final byCourse = await repo.getNotesByCourse('c_cs101');
      expect(byCourse.any((n) => n.id == 'user_note_1'), isTrue);

      final search = await repo.searchNotes('Midterm Solved');
      expect(search.any((n) => n.id == 'user_note_1'), isTrue);

      final mine = await repo.getUserUploads('amina@numl.edu.pk');
      expect(mine.length, 1);

      final bytes = await repo.getUploadedFileBytes('user_note_1');
      expect(bytes, rawBytes);

      await repo.deleteUserNote('user_note_1');
      expect((await repo.getUserUploads('amina@numl.edu.pk')), isEmpty);
    },
  );

  test(
    'notifications are scoped per user, track unread count, and persist',
    () async {
      final notifBox = await Hive.openBox<dynamic>(
        AppConstants.notificationsBox,
      );
      final notifRepo = NotificationRepository(notificationsBox: notifBox);
      final cubit = NotificationsCubit(notifRepo);

      await cubit.ensureFirstLoginTips('amina@numl.edu.pk');
      expect(cubit.state.notifications.length, 2);
      expect(cubit.state.unreadCount, 2);

      await cubit.addNotification(
        userId: 'amina@numl.edu.pk',
        title: 'Note uploaded',
        body: 'Your CS101 note is live.',
        type: AppNotificationType.upload,
        noteId: 'user_note_1',
      );
      expect(cubit.state.unreadCount, 3);

      await cubit.markAllAsRead();
      expect(cubit.state.unreadCount, 0);

      // Guest has zero notifications
      cubit.clearForGuest();
      expect(cubit.state.notifications, isEmpty);
      expect(cubit.state.unreadCount, 0);

      await cubit.close();
    },
  );
}
