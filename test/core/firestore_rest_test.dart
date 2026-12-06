import 'dart:async';
import 'dart:convert';

import 'package:budget_app/core/cloud/firestore_rest_client.dart';
import 'package:budget_app/features/finance_tracker/data/repositories/rest_finance_repository.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/budget_settings.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_record.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/week_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _db = 'projects/demo/databases/(default)/documents';

/// Firestore в памяти, отвечающий как REST API v1 (ровно то, что использует клиент).
class FakeFirestore {
  final docs = <String, Map<String, dynamic>>{};
  final requests = <String>[];
  var expiredTokens = <String>{};

  late final client = MockClient((request) async {
    requests.add('${request.method} ${request.url.path}');
    final token = request.headers['Authorization']?.replaceFirst('Bearer ', '');
    if (token == null || expiredTokens.contains(token)) return http.Response('{"error":{"code":401}}', 401);

    final path = Uri.decodeComponent(request.url.path).replaceFirst('/v1/$_db', '').replaceFirst(RegExp('^/'), '');
    if (request.method == 'POST' && request.url.path.endsWith(':commit')) {
      final writes = (jsonDecode(request.body) as Map)['writes'] as List;
      for (final w in writes) {
        docs.remove((w['delete'] as String).replaceFirst('$_db/', ''));
      }
      return http.Response('{}', 200);
    }
    switch (request.method) {
      case 'GET':
        if (docs.containsKey(path)) return _json({'name': '$_db/$path', 'fields': docs[path]});
        final depth = path.split('/').length;
        final children = docs.keys.where((k) => k.startsWith('$path/') && k.split('/').length == depth + 1).toList()
          ..sort();
        if (children.isEmpty && depth.isEven) return http.Response('{"error":{"code":404}}', 404);
        return _json({
          if (children.isNotEmpty)
            'documents': [
              for (final k in children) {'name': '$_db/$k', 'fields': docs[k]},
            ],
        });
      case 'PATCH':
        final fields = Map<String, dynamic>.from((jsonDecode(request.body) as Map)['fields'] as Map);
        final mask = request.url.queryParametersAll['updateMask.fieldPaths'];
        docs[path] = mask == null ? fields : {...?docs[path], for (final f in mask) f: fields[f]};
        return _json({'name': '$_db/$path', 'fields': docs[path]});
      case 'DELETE':
        docs.remove(path);
        return http.Response('{}', 200);
    }
    return http.Response('unsupported', 400);
  });

  static http.Response _json(Object body) =>
      http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json; charset=utf-8'});
}

void main() {
  group('FirestoreValueCodec', () {
    test('round-trips the JSON the models produce', () {
      final data = {
        'name': 'Продукты',
        'limit': 5000.0,
        'count': 3,
        'flag': true,
        'none': null,
        'map': {'a': 1.5, 'b': 'x'},
        'list': [
          {'id': 'r1', 'amount': 450.0},
        ],
      };
      final decoded = FirestoreValueCodec.decodeFields(jsonDecode(jsonEncode(FirestoreValueCodec.encodeFields(data))));
      expect(decoded, data);
    });

    test('integers come back as int, doubles as double', () {
      final encoded = FirestoreValueCodec.encodeFields({'i': 1000, 'd': 1000.0});
      expect(encoded['i'], {'integerValue': '1000'});
      expect(encoded['d'], {'doubleValue': 1000.0});
    });
  });

  group('RestFinanceRepository', () {
    late FakeFirestore server;
    late RestFinanceRepository repo;
    var token = 'token-1';
    var refreshes = 0;

    setUp(() {
      server = FakeFirestore();
      token = 'token-1';
      refreshes = 0;
      final client = FirestoreRestClient(
        projectId: 'demo',
        client: server.client,
        idToken: ({bool forceRefresh = false}) async {
          if (forceRefresh) {
            refreshes++;
            token = 'token-${refreshes + 1}';
          }
          return token;
        },
      );
      repo = RestFinanceRepository(client, uid: () => 'u1', pollInterval: const Duration(hours: 1));
    });

    test('stores data in the same layout as cloud_firestore', () async {
      await repo.saveExpenseCategory(const ExpenseCategory(id: 'food', name: 'Продукты', limit: 5000));
      await repo.saveBudgetSettings(const BudgetSettings(income: 90000));

      expect(server.docs['users/u1/expense_categories/food']?['limit'], {'doubleValue': 5000.0});
      expect(server.docs['users/u1']?.keys, ['budget']);

      final categories = (await repo.getExpenseCategories()).getOrElse((_) => const []);
      expect(categories.single.name, 'Продукты');
    });

    test('budget settings merge into the user document without erasing the currency', () async {
      server.docs['users/u1'] = {
        'currency': {'stringValue': 'RUB'}
      };
      await repo.saveBudgetSettings(const BudgetSettings(income: 1000));
      expect(server.docs['users/u1']!.keys, containsAll(['currency', 'budget']));
    });

    test('watchFinanceSnapshot loads everything and reloads after a write', () async {
      await repo.saveExpenseCategory(const ExpenseCategory(id: 'food', name: 'Продукты', limit: 5000));
      final snapshots = StreamIterator(repo.watchFinanceSnapshot());

      expect(await snapshots.moveNext(), isTrue);
      expect(snapshots.current.expenseCategories.single.id, 'food');
      expect(snapshots.current.weekEntries, isEmpty);
      expect(snapshots.current.budgetSettings, BudgetSettings.defaults);

      final entry = WeekEntry(
        id: 'w1',
        startDate: DateTime(2026, 11, 30),
        endDate: DateTime(2026, 12, 6),
        expenses: const {'food': 450},
        records: [ExpenseRecord(id: 'r1', categoryId: 'food', amount: 450, date: DateTime(2026, 12, 2, 9))],
      );
      await repo.addWeekEntry(entry);

      expect(await snapshots.moveNext(), isTrue);
      expect(snapshots.current.weekEntries.single, entry);
      await snapshots.cancel();
    });

    test('deleting savings also deletes its operations in one commit', () async {
      server.docs['users/u1/accumulation_categories/a1'] = {
        'id': {'stringValue': 'a1'}
      };
      server.docs['users/u1/accumulation_operations/o1'] = {
        'accumulationId': {'stringValue': 'a1'}
      };
      server.docs['users/u1/accumulation_operations/o2'] = {
        'accumulationId': {'stringValue': 'other'}
      };

      await repo.deleteAccumulationCategory('a1');

      expect(server.docs.keys, ['users/u1/accumulation_operations/o2']);
    });

    test('an expired token is refreshed once and the request retried', () async {
      server.expiredTokens = {'token-1'};
      final result = await repo.saveExpenseCategory(const ExpenseCategory(id: 'food', name: 'Food'));
      expect(result.isRight(), isTrue);
      expect(refreshes, 1);
    });

    group('polling', () {
      /// Каждый опрос заканчивается чтением документа пользователя.
      int polls() => server.requests.where((r) => r == 'GET /v1/$_db/users/u1').length;

      RestFinanceRepository pollingRepo({required bool Function() isActive, Stream<bool>? activityChanges}) =>
          RestFinanceRepository(
            FirestoreRestClient(
                projectId: 'demo', client: server.client, idToken: ({bool forceRefresh = false}) async => token),
            uid: () => 'u1',
            pollInterval: const Duration(milliseconds: 40),
            isActive: isActive,
            activityChanges: activityChanges,
          );

      test('polls often while the window is active', () async {
        final sub = pollingRepo(isActive: () => true).watchFinanceSnapshot().listen((_) {});
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await sub.cancel();
        expect(polls(), greaterThanOrEqualTo(4));
      });

      test('unfocused or minimized: only the first load, no polling', () async {
        final sub = pollingRepo(isActive: () => false).watchFinanceSnapshot().listen((_) {});
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await sub.cancel();
        expect(polls(), 1);
      });

      test('focusing the window reloads at once and starts polling; leaving it stops polling', () async {
        var active = false;
        final activity = StreamController<bool>.broadcast();
        final sub =
            pollingRepo(isActive: () => active, activityChanges: activity.stream).watchFinanceSnapshot().listen((_) {});
        await Future<void>.delayed(const Duration(milliseconds: 150));
        expect(polls(), 1);

        active = true;
        activity.add(true);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(polls(), 2, reason: 'reload right away, not after the interval');
        await Future<void>.delayed(const Duration(milliseconds: 250));
        final whileActive = polls();
        expect(whileActive, greaterThanOrEqualTo(5));

        active = false;
        activity.add(false);
        await Future<void>.delayed(const Duration(milliseconds: 50));
        final afterLeaving = polls();
        await Future<void>.delayed(const Duration(milliseconds: 250));
        expect(polls(), afterLeaving, reason: 'no polling in the background');

        await sub.cancel();
        await activity.close();
      });
    });

    test('signed out: no requests, empty snapshot', () async {
      final signedOut = RestFinanceRepository(
        FirestoreRestClient(
            projectId: 'demo', client: server.client, idToken: ({bool forceRefresh = false}) async => 't'),
        uid: () => null,
      );
      expect((await signedOut.getExpenseCategories()).isLeft(), isTrue);
      expect((await signedOut.watchFinanceSnapshot().first).expenseCategories, isEmpty);
      expect(server.requests, isEmpty);
    });
  });
}
