// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'accumulation_operation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AccumulationOperation {
  String get id;
  String get accumulationId;
  double get amount;
  DateTime get date;
  String? get comment;

  /// Create a copy of AccumulationOperation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AccumulationOperationCopyWith<AccumulationOperation> get copyWith =>
      _$AccumulationOperationCopyWithImpl<AccumulationOperation>(
          this as AccumulationOperation, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as AccumulationOperation;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AccumulationOperation &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.accumulationId, _this.accumulationId) ||
                other.accumulationId == _this.accumulationId) &&
            (identical(other.amount, _this.amount) ||
                other.amount == _this.amount) &&
            (identical(other.date, _this.date) || other.date == _this.date) &&
            (identical(other.comment, _this.comment) ||
                other.comment == _this.comment));
  }

  @override
  int get hashCode {
    final _this = this as AccumulationOperation;
    return Object.hash(runtimeType, _this.id, _this.accumulationId,
        _this.amount, _this.date, _this.comment);
  }

  @override
  String toString() {
    final _this = this as AccumulationOperation;
    return 'AccumulationOperation(id: ${_this.id}, accumulationId: ${_this.accumulationId}, amount: ${_this.amount}, date: ${_this.date}, comment: ${_this.comment})';
  }
}

/// @nodoc
abstract mixin class $AccumulationOperationCopyWith<$Res> {
  factory $AccumulationOperationCopyWith(AccumulationOperation value,
          $Res Function(AccumulationOperation) _then) =
      _$AccumulationOperationCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String accumulationId,
      double amount,
      DateTime date,
      String? comment});
}

/// @nodoc
class _$AccumulationOperationCopyWithImpl<$Res>
    implements $AccumulationOperationCopyWith<$Res> {
  _$AccumulationOperationCopyWithImpl(this._self, this._then);

  final AccumulationOperation _self;
  final $Res Function(AccumulationOperation) _then;

  /// Create a copy of AccumulationOperation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? accumulationId = null,
    Object? amount = null,
    Object? date = null,
    Object? comment = freezed,
  }) {
    return _then(AccumulationOperation(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      accumulationId: null == accumulationId
          ? _self.accumulationId
          : accumulationId // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      comment: freezed == comment
          ? _self.comment
          : comment // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [AccumulationOperation].
extension AccumulationOperationPatterns on AccumulationOperation {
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
    TResult Function(_AccumulationOperation value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AccumulationOperation() when $default != null:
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
    TResult Function(_AccumulationOperation value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AccumulationOperation():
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
    TResult? Function(_AccumulationOperation value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AccumulationOperation() when $default != null:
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
    TResult Function(String id, String accumulationId, double amount,
            DateTime date, String? comment)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AccumulationOperation() when $default != null:
        return $default(_that.id, _that.accumulationId, _that.amount,
            _that.date, _that.comment);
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
    TResult Function(String id, String accumulationId, double amount,
            DateTime date, String? comment)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AccumulationOperation():
        return $default(_that.id, _that.accumulationId, _that.amount,
            _that.date, _that.comment);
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
    TResult? Function(String id, String accumulationId, double amount,
            DateTime date, String? comment)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AccumulationOperation() when $default != null:
        return $default(_that.id, _that.accumulationId, _that.amount,
            _that.date, _that.comment);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _AccumulationOperation implements AccumulationOperation {
  const _AccumulationOperation(
      {required this.id,
      required this.accumulationId,
      required this.amount,
      required this.date,
      this.comment});

  @override
  final String id;
  @override
  final String accumulationId;
  @override
  final double amount;
  @override
  final DateTime date;
  @override
  final String? comment;

  /// Create a copy of AccumulationOperation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AccumulationOperationCopyWith<_AccumulationOperation> get copyWith =>
      __$AccumulationOperationCopyWithImpl<_AccumulationOperation>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AccumulationOperation &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.accumulationId, accumulationId) ||
                other.accumulationId == accumulationId) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.comment, comment) || other.comment == comment));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, accumulationId, amount, date, comment);
  }

  @override
  String toString() {
    return 'AccumulationOperation(id: $id, accumulationId: $accumulationId, amount: $amount, date: $date, comment: $comment)';
  }
}

/// @nodoc
abstract mixin class _$AccumulationOperationCopyWith<$Res>
    implements $AccumulationOperationCopyWith<$Res> {
  factory _$AccumulationOperationCopyWith(_AccumulationOperation value,
          $Res Function(_AccumulationOperation) _then) =
      __$AccumulationOperationCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String accumulationId,
      double amount,
      DateTime date,
      String? comment});
}

/// @nodoc
class __$AccumulationOperationCopyWithImpl<$Res>
    implements _$AccumulationOperationCopyWith<$Res> {
  __$AccumulationOperationCopyWithImpl(this._self, this._then);

  final _AccumulationOperation _self;
  final $Res Function(_AccumulationOperation) _then;

  /// Create a copy of AccumulationOperation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? accumulationId = null,
    Object? amount = null,
    Object? date = null,
    Object? comment = freezed,
  }) {
    return _then(_AccumulationOperation(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      accumulationId: null == accumulationId
          ? _self.accumulationId
          : accumulationId // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      comment: freezed == comment
          ? _self.comment
          : comment // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
