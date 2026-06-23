import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/features/onboarding/data/onboarding_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('isCompleted is false until markCompleted', () async {
    final store = OnboardingStore();
    expect(await store.isCompleted(), isFalse);
    await store.markCompleted();
    expect(await store.isCompleted(), isTrue);
  });

  test('reset clears completed flag', () async {
    final store = OnboardingStore();
    await store.markCompleted();
    await store.reset();
    expect(await store.isCompleted(), isFalse);
  });
}
