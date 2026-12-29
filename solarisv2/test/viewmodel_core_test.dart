import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:solarisv2/home/home_viewmodel.dart';
import 'package:solarisv2/login/login_viewmodel.dart';
import 'package:solarisv2/new_booking/api_cache_ttl_5min/new_booking_cache.dart';
import 'package:solarisv2/new_booking/new_booking_model.dart';
import 'package:solarisv2/new_booking/new_booking_viewmodel.dart';
import 'package:solarisv2/services/token_storage.dart';
import 'package:solarisv2/task/task_viewmodel.dart';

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

  test('LoginViewModel saves token on 200 and surfaces error on 401', () async {
    final okClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'data': {'token': 'jwt_123', 'user': {'name': 'Admin'}},
        }),
        200,
      );
    });
    final vm = LoginViewModel(companyCode: 'SOL', client: okClient);
    final success = await vm.login(username: 'admin', password: 'secret');
    expect(success, isTrue);
    expect(await TokenStorage.instance.getToken(), 'jwt_123');

    final failClient = MockClient((_) async {
      return http.Response(jsonEncode({'message': 'Invalid credentials'}), 401);
    });
    final failVm = LoginViewModel(companyCode: 'SOL', client: failClient);
    final failed = await failVm.login(username: 'admin', password: 'wrong');
    expect(failed, isFalse);
    expect(failVm.generalError, 'Invalid credentials');
  });

  test('HomeViewModel loads leads on 200 and clears token on 401', () async {
    await TokenStorage.instance.saveToken('expired_jwt');

    final client200 = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'data': [
            {
              'id': 1,
              'leadName': 'Alice',
              'phone': '9876543210',
              'statusName': 'New',
            },
          ],
          'pagination': {'page': 1, 'limit': 10, 'total': 1, 'totalPages': 1},
        }),
        200,
      );
    });
    final vm = HomeViewModel(client: client200);
    await vm.loadLeads();
    expect(vm.filteredLeads.length, 1);
    expect(vm.filteredLeads.first.leadName, 'Alice');

    final client401 = MockClient((_) async {
      return http.Response(jsonEncode({'message': 'Unauthorized'}), 401);
    });
    final expiredVm = HomeViewModel(client: client401);
    await expiredVm.loadLeads();
    expect(expiredVm.errorMessage, 'Unauthorized');
    expect(await TokenStorage.instance.getToken(), isNull);
  });

  test('NewBookingViewModel validates and submits lead on 201', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      return http.Response(jsonEncode({'success': true}), 201);
    });

    final vm = NewBookingViewModel(client: client);
    final invalid = await vm.saveLead(
      name: '',
      phone: '123',
      email: '',
      address: '',
    );
    expect(invalid, isNull);
    expect(vm.errorMessage, isNotNull);

    await vm.setEnquiryForList([const DropdownOption(id: '1', name: 'Solar')]);
    final created = await vm.saveLead(
      name: 'Bob',
      phone: '9876543210',
      email: 'bob@example.com',
      address: 'Kochi',
    );
    expect(created, isNotNull);
    expect(created!.name, 'Bob');
    expect(vm.errorMessage, isNull);
  });

  test('TaskViewModel loads, creates, and deletes tasks', () async {
    final client = MockClient((request) async {
      if (request.method == 'GET' && request.url.path.endsWith('/tasks')) {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 10,
                'taskName': 'Follow Up Call',
                'taskStatusName': 'Pending',
              },
            ],
          }),
          200,
        );
      }
      if (request.method == 'POST') {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 11,
              'taskName': 'Site Visit',
              'taskStatusName': 'Pending',
            },
          }),
          201,
        );
      }
      if (request.method == 'DELETE') {
        return http.Response(jsonEncode({'success': true}), 200);
      }
      return http.Response(jsonEncode({'data': []}), 200);
    });

    final vm = TaskViewModel(client: client);
    await vm.loadTasks();
    expect(vm.filteredTasks.length, 1);
    expect(vm.filteredTasks.first.taskName, 'Follow Up Call');

    final createErr = await vm.createTask(taskName: 'Site Visit');
    expect(createErr, isNull);
    expect(vm.filteredTasks.length, 2);

    final deleteErr = await vm.deleteTask(11);
    expect(deleteErr, isNull);
    expect(vm.filteredTasks.length, 1);
  });
}
