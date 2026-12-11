import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/token_storage.dart';
import 'package:codeatlas_mobile/features/auth/presentation/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  late MemoryTokenStorage storage;
  late FakeAdapter adapter;

  setUp(() {
    storage = MemoryTokenStorage();
    adapter = FakeAdapter((_) => ok(userJson));
  });

  Future<ProviderContainer> start() async {
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        httpAdapterProvider.overrideWithValue(adapter),
      ],
    );
    addTearDown(container.dispose);
    container.listen(authControllerProvider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  AuthState stateOf(ProviderContainer c) => c.read(authControllerProvider);

  test('token yoksa sunucuya sormadan çıkışlı başlar', () async {
    final container = await start();
    expect(stateOf(container), isA<SignedOut>());
    expect(adapter.requests, isEmpty);
  });

  test('geçerli token ile oturum açık başlar', () async {
    storage.token = 't1';
    final container = await start();
    expect((stateOf(container) as SignedIn).user.email, 'ada@example.com');
  });

  test('geçersiz token silinir', () async {
    storage.token = 'eski';
    adapter.handler = (_) => failure(401, 'Kimlik doğrulaması gerekli.');
    final container = await start();
    expect(stateOf(container), isA<SignedOut>());
    expect(storage.token, isNull);
  });

  test('sunucu kapalıysa token korunur ve yeniden denenebilir', () async {
    storage.token = 't1';
    adapter.handler = (_) => null;
    final container = await start();
    expect(stateOf(container), isA<AuthUnreachable>());
    expect(storage.token, 't1');

    adapter.handler = (_) => ok(userJson);
    await container.read(authControllerProvider.notifier).restore();
    expect(stateOf(container), isA<SignedIn>());
  });

  test('giriş token saklar, çıkış siler', () async {
    final container = await start();
    final controller = container.read(authControllerProvider.notifier);
    adapter.handler = (_) => session('abc');
    await controller.login(email: 'ada@example.com', password: 'x');
    expect(storage.token, 'abc');
    expect(stateOf(container), isA<SignedIn>());

    await controller.logout();
    expect(storage.token, isNull);
    expect(stateOf(container), isA<SignedOut>());
  });

  test('oturum sırasında 401 gelirse girişe düşülür', () async {
    storage.token = 't1';
    final container = await start();
    adapter.handler = (_) => failure(401, 'Kimlik doğrulaması gerekli.');
    await expectLater(
      container.read(apiClientProvider).get('/api/dashboard'),
      throwsA(anything),
    );
    await pumpEventQueue();
    expect((stateOf(container) as SignedOut).sessionExpired, isTrue);
    expect(storage.token, isNull);
  });
}
