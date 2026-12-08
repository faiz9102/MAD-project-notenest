import 'package:flutter_test/flutter_test.dart';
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

  test('rejects duplicate accounts and incorrect passwords', () async {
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
      throwsA(isA<AuthException>()),
    );
  });
}
