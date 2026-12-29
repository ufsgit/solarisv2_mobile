import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solarisv2/new_booking/api_cache_ttl_5min/new_booking_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final store = <String, String>{};

  setUp(() {
    store.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      final args = (call.arguments as Map?)?.cast<String, dynamic>() ?? {};
      switch (call.method) {
        case 'read':
          return store[args['key']];
        case 'write':
          store[args['key'] as String] = args['value'] as String;
          return null;
        case 'readAll':
          return Map<String, String>.from(store);
        case 'delete':
          store.remove(args['key']);
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() async {
    await NewBookingCache.instance.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('stores, returns fresh entry within TTL, and clears on logout', () async {
    final cache = NewBookingCache.instance;
    const key = 'nb_v1_dd_source_';
    await cache.writeJson(key, [
      {'id': 1, 'name': 'Website'},
    ]);

    final fresh = await cache.readEntry(key, ttl: const Duration(minutes: 5));
    expect(fresh, isNotNull);
    expect(fresh!.isFresh, isTrue);
    expect((fresh.data as List).length, 1);

    final stale = await cache.readEntry(key, ttl: Duration.zero);
    expect(stale!.isFresh, isFalse);

    await cache.clear();
    expect(await cache.readEntry(key), isNull);
  });
}
