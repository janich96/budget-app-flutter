import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/accumulation_category.dart';
import '../../domain/entities/accumulation_operation.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/week_entry.dart';
import '../../domain/repositories/i_finance_repository.dart';
import '../models/accumulation_category_model.dart';
import '../models/accumulation_operation_model.dart';
import '../models/expense_category_model.dart';
import '../models/week_entry_model.dart';

/// Firebase реализация репозитория (Для авторизованных пользователей)
class FirebaseFinanceRepository implements IFinanceRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirebaseFinanceRepository(this._firestore, this._auth);

  static const _operationsCollection = 'accumulation_operations';

  /// Поле документа `users/{uid}` с настройками бюджета.
  static const _budgetField = 'budget';

  /// Получаем путь до данных текущего пользователя
  DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _firestore.collection('users').doc(uid);
  }

  // ================= EXPENSES =================

  @override
  Future<Either<Failure, List<ExpenseCategory>>> getExpenseCategories() async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      final snapshot = await doc.collection('expense_categories').get();
      final models = snapshot.docs
          .map((d) => ExpenseCategoryModel.fromJson(d.data()))
          .toList();

      return right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(
          ServerFailure('Failed to load expense categories from Firebase: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveExpenseCategory(
      ExpenseCategory category) async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      final model = ExpenseCategoryModel.fromEntity(category);
      await doc
          .collection('expense_categories')
          .doc(model.id)
          .set(model.toJson());

      return right(unit);
    } catch (e) {
      return left(
          ServerFailure('Failed to save expense category to Firebase: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteExpenseCategory(String id) async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      await doc.collection('expense_categories').doc(id).delete();
      return right(unit);
    } catch (e) {
      return left(
          ServerFailure('Failed to delete expense category from Firebase: $e'));
    }
  }

  // ================= ACCUMULATIONS =================

  @override
  Future<Either<Failure, List<AccumulationCategory>>>
      getAccumulationCategories() async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      final snapshot = await doc.collection('accumulation_categories').get();
      final models = snapshot.docs
          .map((d) => AccumulationCategoryModel.fromJson(d.data()))
          .toList();

      return right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(ServerFailure('Failed to load accumulation categories: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveAccumulationCategory(
      AccumulationCategory category) async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      final model = AccumulationCategoryModel.fromEntity(category);
      await doc
          .collection('accumulation_categories')
          .doc(model.id)
          .set(model.toJson());

      return right(unit);
    } catch (e) {
      return left(ServerFailure('Failed to save accumulation category: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAccumulationCategory(String id) async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      final operations = await doc
          .collection(_operationsCollection)
          .where('accumulationId', isEqualTo: id)
          .get();
      final batch = _firestore.batch();
      batch.delete(doc.collection('accumulation_categories').doc(id));
      for (final op in operations.docs) {
        batch.delete(op.reference);
      }
      await batch.commit();
      return right(unit);
    } catch (e) {
      return left(ServerFailure('Failed to delete accumulation category: $e'));
    }
  }

  // ================= WEEK ENTRIES =================

  @override
  Future<Either<Failure, List<WeekEntry>>> getAllWeekEntries() async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      final snapshot = await doc.collection('week_entries').get();
      final models = snapshot.docs.map((d) =>
          // Firestore timestamps usually need special handling if you serialize DateTime directly,
          // but json_serializable handles string ISO 8601 automatically if configured.
          // Assuming string dates in DTO for simplicity.
          WeekEntryModel.fromJson(d.data())).toList();

      return right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(ServerFailure('Failed to load week entries: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addWeekEntry(WeekEntry entry) async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      final model = WeekEntryModel.fromEntity(entry);

      // Merge json for safety although set overwrites.
      await doc.collection('week_entries').doc(model.id).set(model.toJson());

      return right(unit);
    } catch (e) {
      return left(ServerFailure('Failed to save week entry: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteWeekEntry(String id) async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      await doc.collection('week_entries').doc(id).delete();
      return right(unit);
    } catch (e) {
      return left(ServerFailure('Failed to delete week entry: $e'));
    }
  }

  // ================= ACCUMULATION OPERATIONS =================

  @override
  Future<Either<Failure, List<AccumulationOperation>>> getAccumulationOperations() async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      final snapshot = await doc.collection(_operationsCollection).get();
      return right(snapshot.docs.map((d) => AccumulationOperationModel.fromJson(d.data()).toEntity()).toList());
    } catch (e) {
      return left(ServerFailure('Failed to load savings operations: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addAccumulationOperation(AccumulationOperation operation) async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      final model = AccumulationOperationModel.fromEntity(operation);
      await doc.collection(_operationsCollection).doc(model.id).set(model.toJson());
      return right(unit);
    } catch (e) {
      return left(ServerFailure('Failed to save savings operation: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAccumulationOperation(String id) async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }

      await doc.collection(_operationsCollection).doc(id).delete();
      return right(unit);
    } catch (e) {
      return left(ServerFailure('Failed to delete savings operation: $e'));
    }
  }

  // ================= BUDGET SETTINGS =================

  @override
  Future<Either<Failure, Unit>> saveBudgetSettings(BudgetSettings settings) async {
    try {
      final doc = _userDoc;
      if (doc == null) {
        return left(const ServerFailure('User not authenticated'));
      }
      await doc.set({_budgetField: settings.toJson()}, SetOptions(merge: true));
      return right(unit);
    } catch (e) {
      return left(ServerFailure('Failed to save budget settings: $e'));
    }
  }

  static BudgetSettings _parseBudget(Map<String, dynamic>? data) {
    final raw = data?[_budgetField];
    return raw is Map ? BudgetSettings.fromJson(Map<String, dynamic>.from(raw)) : BudgetSettings.defaults;
  }

  @override
  Stream<FinanceSnapshot> watchFinanceSnapshot() async* {
    final doc = _userDoc;
    if (doc == null) {
      yield FinanceSnapshot.empty;
      return;
    }

    final controller = StreamController<FinanceSnapshot>();
    List<ExpenseCategory>? expenses;
    List<AccumulationCategory>? accumulations;
    List<WeekEntry>? entries;
    List<AccumulationOperation>? operations;
    BudgetSettings? budget;

    // Ждём первый ответ от всех коллекций, чтобы не показывать
    // промежуточное состояние (например, "нет копилок", пока они ещё грузятся).
    void emitIfReady() {
      if (expenses == null || accumulations == null || entries == null || operations == null || budget == null) {
        return;
      }
      controller.add(
        FinanceSnapshot(
          expenseCategories: expenses!,
          accumulationCategories: accumulations!,
          weekEntries: entries!,
          accumulationOperations: operations!,
          budgetSettings: budget!,
        ),
      );
    }

    StreamSubscription<QuerySnapshot<Map<String, dynamic>>> listen<T>(
      String collection,
      T Function(Map<String, dynamic> json) parse,
      void Function(List<T> items) assign,
    ) {
      return doc.collection(collection).snapshots().listen(
        (snapshot) {
          try {
            assign(snapshot.docs.map((d) => parse(d.data())).toList());
            emitIfReady();
          } catch (e, st) {
            controller.addError(e, st);
          }
        },
        onError: controller.addError,
      );
    }

    final subscriptions = [
      listen('expense_categories', (json) => ExpenseCategoryModel.fromJson(json).toEntity(), (v) => expenses = v),
      listen('accumulation_categories', (json) => AccumulationCategoryModel.fromJson(json).toEntity(), (v) => accumulations = v),
      listen('week_entries', (json) => WeekEntryModel.fromJson(json).toEntity(), (v) => entries = v),
      listen(_operationsCollection, (json) => AccumulationOperationModel.fromJson(json).toEntity(), (v) => operations = v),
    ];
    final userDocSubscription = doc.snapshots().listen(
      (snapshot) {
        try {
          budget = _parseBudget(snapshot.data());
          emitIfReady();
        } catch (e, st) {
          controller.addError(e, st);
        }
      },
      onError: controller.addError,
    );

    controller.onCancel = () async {
      for (final sub in subscriptions) {
        await sub.cancel();
      }
      await userDocSubscription.cancel();
      await controller.close();
    };

    yield* controller.stream;
  }
}
