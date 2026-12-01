// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'week_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeekEntry {
  String get id;
  DateTime get startDate;
  DateTime get endDate;

  /// Мапа: (ID ExpenseCategory) -> Сумма фактических трат
  Map<String, double> get expenses;

  /// Снимок лимитов на эту неделю: (ID ExpenseCategory) -> Сумма лимита,
  /// чтобы логика не ломалась при изменении лимитов в будущем
  Map<String, double> get limitsSnapshot;

  /// Снимок привязок к накоплениям: (ID ExpenseCategory) -> ID AccumulationCategory
  Map<String, String> get linksSnapshot;

  /// Снимок дохода за период; 0 — доход не был указан.
  double get incomeSnapshot;

  /// Снимок копилки, куда уходит доход, не распределённый по лимитам.
  String? get remainderLinkSnapshot;

  /// Отдельные траты периода в порядке добавления. Суммы по категориям
  /// в [expenses] их уже включают; итоги, введённые вручную, — без детализации.
  List<ExpenseRecord> get records;

  /// Create a copy of WeekEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WeekEntryCopyWith<WeekEntry> get copyWith => _$WeekEntryCopyWithImpl<WeekEntry>(this as WeekEntry, _$identity);

  /// Serializes this WeekEntry to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as WeekEntry;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WeekEntry &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.startDate, _this.startDate) || other.startDate == _this.startDate) &&
            (identical(other.endDate, _this.endDate) || other.endDate == _this.endDate) &&
            const DeepCollectionEquality().equals(other.expenses, _this.expenses) &&
            const DeepCollectionEquality().equals(other.limitsSnapshot, _this.limitsSnapshot) &&
            const DeepCollectionEquality().equals(other.linksSnapshot, _this.linksSnapshot) &&
            (identical(other.incomeSnapshot, _this.incomeSnapshot) || other.incomeSnapshot == _this.incomeSnapshot) &&
            (identical(other.remainderLinkSnapshot, _this.remainderLinkSnapshot) ||
                other.remainderLinkSnapshot == _this.remainderLinkSnapshot) &&
            const DeepCollectionEquality().equals(other.records, _this.records));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as WeekEntry;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.startDate,
        _this.endDate,
        const DeepCollectionEquality().hash(_this.expenses),
        const DeepCollectionEquality().hash(_this.limitsSnapshot),
        const DeepCollectionEquality().hash(_this.linksSnapshot),
        _this.incomeSnapshot,
        _this.remainderLinkSnapshot,
        const DeepCollectionEquality().hash(_this.records));
  }

  @override
  String toString() {
    final _this = this as WeekEntry;
    return 'WeekEntry(id: ${_this.id}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, expenses: ${_this.expenses}, limitsSnapshot: ${_this.limitsSnapshot}, linksSnapshot: ${_this.linksSnapshot}, incomeSnapshot: ${_this.incomeSnapshot}, remainderLinkSnapshot: ${_this.remainderLinkSnapshot}, records: ${_this.records})';
  }
}

/// @nodoc
abstract mixin class $WeekEntryCopyWith<$Res> {
  factory $WeekEntryCopyWith(WeekEntry value, $Res Function(WeekEntry) _then) = _$WeekEntryCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      DateTime startDate,
      DateTime endDate,
      Map<String, double> expenses,
      Map<String, double> limitsSnapshot,
      Map<String, String> linksSnapshot,
      double incomeSnapshot,
      String? remainderLinkSnapshot,
      List<ExpenseRecord> records});
}

/// @nodoc
class _$WeekEntryCopyWithImpl<$Res> implements $WeekEntryCopyWith<$Res> {
  _$WeekEntryCopyWithImpl(this._self, this._then);

  final WeekEntry _self;
  final $Res Function(WeekEntry) _then;

  /// Create a copy of WeekEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? expenses = null,
    Object? limitsSnapshot = null,
    Object? linksSnapshot = null,
    Object? incomeSnapshot = null,
    Object? remainderLinkSnapshot = freezed,
    Object? records = null,
  }) {
    return _then(WeekEntry(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: null == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      expenses: null == expenses
          ? _self.expenses
          : expenses // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
      limitsSnapshot: null == limitsSnapshot
          ? _self.limitsSnapshot
          : limitsSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
      linksSnapshot: null == linksSnapshot
          ? _self.linksSnapshot
          : linksSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      incomeSnapshot: null == incomeSnapshot
          ? _self.incomeSnapshot
          : incomeSnapshot // ignore: cast_nullable_to_non_nullable
              as double,
      remainderLinkSnapshot: freezed == remainderLinkSnapshot
          ? _self.remainderLinkSnapshot
          : remainderLinkSnapshot // ignore: cast_nullable_to_non_nullable
              as String?,
      records: null == records
          ? _self.records
          : records // ignore: cast_nullable_to_non_nullable
              as List<ExpenseRecord>,
    ));
  }
}

/// Adds pattern-matching-related methods to [WeekEntry].
extension WeekEntryPatterns on WeekEntry {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_WeekEntry value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WeekEntry() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_WeekEntry value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeekEntry():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_WeekEntry value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeekEntry() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            DateTime startDate,
            DateTime endDate,
            Map<String, double> expenses,
            Map<String, double> limitsSnapshot,
            Map<String, String> linksSnapshot,
            double incomeSnapshot,
            String? remainderLinkSnapshot,
            List<ExpenseRecord> records)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WeekEntry() when $default != null:
        return $default(_that.id, _that.startDate, _that.endDate, _that.expenses, _that.limitsSnapshot,
            _that.linksSnapshot, _that.incomeSnapshot, _that.remainderLinkSnapshot, _that.records);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            DateTime startDate,
            DateTime endDate,
            Map<String, double> expenses,
            Map<String, double> limitsSnapshot,
            Map<String, String> linksSnapshot,
            double incomeSnapshot,
            String? remainderLinkSnapshot,
            List<ExpenseRecord> records)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeekEntry():
        return $default(_that.id, _that.startDate, _that.endDate, _that.expenses, _that.limitsSnapshot,
            _that.linksSnapshot, _that.incomeSnapshot, _that.remainderLinkSnapshot, _that.records);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            DateTime startDate,
            DateTime endDate,
            Map<String, double> expenses,
            Map<String, double> limitsSnapshot,
            Map<String, String> linksSnapshot,
            double incomeSnapshot,
            String? remainderLinkSnapshot,
            List<ExpenseRecord> records)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeekEntry() when $default != null:
        return $default(_that.id, _that.startDate, _that.endDate, _that.expenses, _that.limitsSnapshot,
            _that.linksSnapshot, _that.incomeSnapshot, _that.remainderLinkSnapshot, _that.records);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _WeekEntry implements WeekEntry {
  const _WeekEntry(
      {required this.id,
      required this.startDate,
      required this.endDate,
      Map<String, double> expenses = const {},
      Map<String, double> limitsSnapshot = const {},
      Map<String, String> linksSnapshot = const {},
      this.incomeSnapshot = 0.0,
      this.remainderLinkSnapshot,
      List<ExpenseRecord> records = const []})
      : _expenses = expenses,
        _limitsSnapshot = limitsSnapshot,
        _linksSnapshot = linksSnapshot,
        _records = records;
  factory _WeekEntry.fromJson(Map<String, dynamic> json) => _$WeekEntryFromJson(json);

  @override
  final String id;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;

  /// Мапа: (ID ExpenseCategory) -> Сумма фактических трат
  final Map<String, double> _expenses;

  /// Мапа: (ID ExpenseCategory) -> Сумма фактических трат
  @override
  @JsonKey()
  Map<String, double> get expenses {
    if (_expenses is EqualUnmodifiableMapView) return _expenses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_expenses);
  }

  /// Снимок лимитов на эту неделю: (ID ExpenseCategory) -> Сумма лимита,
  /// чтобы логика не ломалась при изменении лимитов в будущем
  final Map<String, double> _limitsSnapshot;

  /// Снимок лимитов на эту неделю: (ID ExpenseCategory) -> Сумма лимита,
  /// чтобы логика не ломалась при изменении лимитов в будущем
  @override
  @JsonKey()
  Map<String, double> get limitsSnapshot {
    if (_limitsSnapshot is EqualUnmodifiableMapView) return _limitsSnapshot;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_limitsSnapshot);
  }

  /// Снимок привязок к накоплениям: (ID ExpenseCategory) -> ID AccumulationCategory
  final Map<String, String> _linksSnapshot;

  /// Снимок привязок к накоплениям: (ID ExpenseCategory) -> ID AccumulationCategory
  @override
  @JsonKey()
  Map<String, String> get linksSnapshot {
    if (_linksSnapshot is EqualUnmodifiableMapView) return _linksSnapshot;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_linksSnapshot);
  }

  /// Снимок дохода за период; 0 — доход не был указан.
  @override
  @JsonKey()
  final double incomeSnapshot;

  /// Снимок копилки, куда уходит доход, не распределённый по лимитам.
  @override
  final String? remainderLinkSnapshot;

  /// Отдельные траты периода в порядке добавления. Суммы по категориям
  /// в [expenses] их уже включают; итоги, введённые вручную, — без детализации.
  final List<ExpenseRecord> _records;

  /// Отдельные траты периода в порядке добавления. Суммы по категориям
  /// в [expenses] их уже включают; итоги, введённые вручную, — без детализации.
  @override
  @JsonKey()
  List<ExpenseRecord> get records {
    if (_records is EqualUnmodifiableListView) return _records;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_records);
  }

  /// Create a copy of WeekEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$WeekEntryCopyWith<_WeekEntry> get copyWith => __$WeekEntryCopyWithImpl<_WeekEntry>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$WeekEntryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _WeekEntry &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.startDate, startDate) || other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            const DeepCollectionEquality().equals(other.expenses, _expenses) &&
            const DeepCollectionEquality().equals(other.limitsSnapshot, _limitsSnapshot) &&
            const DeepCollectionEquality().equals(other.linksSnapshot, _linksSnapshot) &&
            (identical(other.incomeSnapshot, incomeSnapshot) || other.incomeSnapshot == incomeSnapshot) &&
            (identical(other.remainderLinkSnapshot, remainderLinkSnapshot) ||
                other.remainderLinkSnapshot == remainderLinkSnapshot) &&
            const DeepCollectionEquality().equals(other.records, _records));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        startDate,
        endDate,
        const DeepCollectionEquality().hash(_expenses),
        const DeepCollectionEquality().hash(_limitsSnapshot),
        const DeepCollectionEquality().hash(_linksSnapshot),
        incomeSnapshot,
        remainderLinkSnapshot,
        const DeepCollectionEquality().hash(_records));
  }

  @override
  String toString() {
    return 'WeekEntry(id: $id, startDate: $startDate, endDate: $endDate, expenses: $expenses, limitsSnapshot: $limitsSnapshot, linksSnapshot: $linksSnapshot, incomeSnapshot: $incomeSnapshot, remainderLinkSnapshot: $remainderLinkSnapshot, records: $records)';
  }
}

/// @nodoc
abstract mixin class _$WeekEntryCopyWith<$Res> implements $WeekEntryCopyWith<$Res> {
  factory _$WeekEntryCopyWith(_WeekEntry value, $Res Function(_WeekEntry) _then) = __$WeekEntryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      DateTime startDate,
      DateTime endDate,
      Map<String, double> expenses,
      Map<String, double> limitsSnapshot,
      Map<String, String> linksSnapshot,
      double incomeSnapshot,
      String? remainderLinkSnapshot,
      List<ExpenseRecord> records});
}

/// @nodoc
class __$WeekEntryCopyWithImpl<$Res> implements _$WeekEntryCopyWith<$Res> {
  __$WeekEntryCopyWithImpl(this._self, this._then);

  final _WeekEntry _self;
  final $Res Function(_WeekEntry) _then;

  /// Create a copy of WeekEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? expenses = null,
    Object? limitsSnapshot = null,
    Object? linksSnapshot = null,
    Object? incomeSnapshot = null,
    Object? remainderLinkSnapshot = freezed,
    Object? records = null,
  }) {
    return _then(_WeekEntry(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: null == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      expenses: null == expenses
          ? _self._expenses
          : expenses // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
      limitsSnapshot: null == limitsSnapshot
          ? _self._limitsSnapshot
          : limitsSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
      linksSnapshot: null == linksSnapshot
          ? _self._linksSnapshot
          : linksSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      incomeSnapshot: null == incomeSnapshot
          ? _self.incomeSnapshot
          : incomeSnapshot // ignore: cast_nullable_to_non_nullable
              as double,
      remainderLinkSnapshot: freezed == remainderLinkSnapshot
          ? _self.remainderLinkSnapshot
          : remainderLinkSnapshot // ignore: cast_nullable_to_non_nullable
              as String?,
      records: null == records
          ? _self._records
          : records // ignore: cast_nullable_to_non_nullable
              as List<ExpenseRecord>,
    ));
  }
}

// dart format on
