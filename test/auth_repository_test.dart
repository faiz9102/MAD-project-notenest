import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notenest/core/constants/app_constants.dart';
import 'package:notenest/data/repositories/auth_repository.dart';

void main() {
  late LocalAuthRepository repository;

  setUp(() {
    repository = LocalAuthRepository();
  });

  test('registers a NUML account and restores its active session', () async {
    final user = await repository.register(
      fullName: 'Amina Khan',
      email: 'AMINA@NUML.EDU.PK',
      rollNumber: 'NUML-123',
      department: 'Computer Science',
      semester: 3,
      campus: 'Islamabad',
      password: 'study1234',
    );

    expect(user.email, 'amina@numl.edu.pk');
    expect(user.passwordHash, isNot('study1234'));
    expect((await repository.currentUser())?.id, user.id);
    expect(await repository.isLoggedIn(), isTrue);

    await repository.logout();
    expect(await repository.currentUser(), isNull);
  });

  test('rejects emails outside the NUML domain', () {
    expect(
      () => repository.register(
        fullName: 'Amina Khan',
        email: 'amina@example.com',
        rollNumber: 'NUML-123',
        department: 'Computer Science',
        semester: 3,
        campus: 'Islamabad',
        password: 'study1234',
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test(
    'rejects duplicate accounts, unknown email, and incorrect passwords',
    () async {
      await repository.register(
        fullName: 'Amina Khan',
        email: 'amina@numl.edu.pk',
        rollNumber: 'NUML-123',
        department: 'Computer Science',
        semester: 3,
        campus: 'Islamabad',
        password: 'study1234',
      );

      await expectLater(
        repository.register(
          fullName: 'Another Student',
          email: 'AMINA@NUML.EDU.PK',
          rollNumber: 'NUML-456',
          department: 'English',
          semester: 1,
          campus: 'Lahore',
          password: 'study1234',
        ),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        repository.login(email: 'amina@numl.edu.pk', password: 'incorrect123'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            'Incorrect password',
          ),
        ),
      );
      await expectLater(
        repository.login(email: 'unknown@numl.edu.pk', password: 'study1234'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            'No account found for this email',
          ),
        ),
      );
    },
  );

  group('Hive disk persistence', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('notenest_auth_test_');
      Hive.init(tempDir.path);
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('persists account and session across box close/reopen and preserves users on logout', () async {
      var usersBox = await Hive.openBox<dynamic>(AppConstants.usersBox);
      var sessionBox = await Hive.openBox<dynamic>(AppConstants.sessionBox);
      var repo = LocalAuthRepository(
        usersBox: usersBox,
        sessionBox: sessionBox,
      );

      await repo.register(
        fullName: 'Bilal Ahmed',
        email: '  BILAL@NUML.EDU.PK  ',
        rollNumber: 'NUML-789',
        department: 'Software Engineering',
        semester: 5,
        campus: 'Islamabad',
        password: '  pass1234  ',
      );

      await usersBox.close();
      await sessionBox.close();

      // Reopen boxes to simulate app restart
      usersBox = await Hive.openBox<dynamic>(AppConstants.usersBox);
      sessionBox = await Hive.openBox<dynamic>(AppConstants.sessionBox);
      repo = LocalAuthRepository(usersBox: usersBox, sessionBox: sessionBox);

      // Session is restored
      final restored = await repo.currentUser();
      expect(restored, isNotNull);
      expect(restored!.email, 'bilal@numl.edu.pk');
      expect(restored.fullName, 'Bilal Ahmed');

      // Logout clears session only, not users
      await repo.logout();
      expect(await repo.currentUser(), isNull);
      expect(usersBox.containsKey('bilal@numl.edu.pk'), isTrue);

      // Re-login after close/reopen succeeds with trimmed credentials
      await usersBox.close();
      await sessionBox.close();
      usersBox = await Hive.openBox<dynamic>(AppConstants.usersBox);
      sessionBox = await Hive.openBox<dynamic>(AppConstants.sessionBox);
      repo = LocalAuthRepository(usersBox: usersBox, sessionBox: sessionBox);

      final loggedIn = await repo.login(
        email: 'bilal@numl.edu.pk ',
        password: ' pass1234',
      );
      expect(loggedIn.id, 'bilal@numl.edu.pk');

      // Duplicate email rejected after reopen
      await expectLater(
        repo.register(
          fullName: 'Duplicate User',
          email: 'bilal@numl.edu.pk',
          rollNumber: 'NUML-000',
          department: 'Computer Science',
          semester: 1,
          campus: 'Islamabad',
          password: 'other1234',
        ),
        throwsA(isA<AuthException>()),
      );

      // Wrong password rejected after reopen
      await expectLater(
        repo.login(email: 'bilal@numl.edu.pk', password: 'wrongpass1'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            'Incorrect password',
          ),
        ),
      );
    });
  });
}
