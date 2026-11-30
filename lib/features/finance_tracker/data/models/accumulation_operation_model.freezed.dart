// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'accumulation_operation_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AccumulationOperationModel {
  String get id;
  String get accumulationId;
  double get amount;
  DateTime get date;
  String? get comment;

  /// Create a copy of AccumulationOperationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AccumulationOperationModelCopyWith<AccumulationOperationModel>
      get copyWith =>
          _$AccumulationOperationModelCopyWithImpl<AccumulationOperationModel>(
              this as AccumulationOperationModel, _$identity);

  /// Serializes this AccumulationOperationModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as AccumulationOperationModel;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AccumulationOperationModel &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.accumulationId, _this.accumulationId) ||
                other.accumulationId == _this.accumulationId) &&
            (identical(other.amount, _this.amount) ||
                other.amount == _this.amount) &&
            (identical(other.date, _this.date) || other.date == _this.date) &&
            (identical(other.comment, _this.comment) ||
                other.comment == _this.comment));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as AccumulationOperationModel;
    return Object.hash(runtimeType, _this.id, _this.accumulationId,
        _this.amount, _this.date, _this.comment);
  }

  @override
  String toString() {
    final _this = this as AccumulationOperationModel;
    return 'AccumulationOperationModel(id: ${_this.id}, accumulationId: ${_this.accumulationId}, amount: ${_this.amount}, date: ${_this.date}, comment: ${_this.comment})';
  }
}

/// @nodoc
abstract mixin class $AccumulationOperationModelCopyWith<$Res> {
  factory $AccumulationOperationModelCopyWith(AccumulationOperationModel value,
          $Res Function(AccumulationOperationModel) _then) =
      _$AccumulationOperationModelCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String accumulationId,
      double amount,
      DateTime date,
      String? comment});
}

/// @nodoc
class _$AccumulationOperationModelCopyWithImpl<$Res>
    implements $AccumulationOperationModelCopyWith<$Res> {
  _$AccumulationOperationModelCopyWithImpl(this._self, this._then);

  final AccumulationOperationModel _self;
  final $Res Function(AccumulationOperationModel) _then;

  /// Create a copy of AccumulationOperationModel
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
    return _then(AccumulationOperationModel(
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

/// Adds pattern-matching-related methods to [AccumulationOperationModel].
extension AccumulationOperationModelPatterns on AccumulationOperationModel {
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
    TResult Function(_AccumulationOperationModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AccumulationOperationModel() when $default != null:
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
    TResult Function(_AccumulationOperationModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AccumulationOperationModel():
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
    TResult? Function(_AccumulationOperationModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AccumulationOperationModel() when $default != null:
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
      case _AccumulationOperationModel() when $default != null:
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
      case _AccumulationOperationModel():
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
      case _AccumulationOperationModel() when $default != null:
        return $default(_that.id, _that.accumulationId, _that.amount,
            _that.date, _that.comment);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AccumulationOperationModel extends AccumulationOperationModel {
  const _AccumulationOperationModel(
      {required this.id,
      required this.accumulationId,
      required this.amount,
      required this.date,
      this.comment})
      : super._();
  factory _AccumulationOperationModel.fromJson(Map<String, dynamic> json) =>
      _$AccumulationOperationModelFromJson(json);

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

  /// Create a copy of AccumulationOperationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AccumulationOperationModelCopyWith<_AccumulationOperationModel>
      get copyWith => __$AccumulationOperationModelCopyWithImpl<
          _AccumulationOperationModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AccumulationOperationModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AccumulationOperationModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.accumulationId, accumulationId) ||
                other.accumulationId == accumulationId) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.comment, comment) || other.comment == comment));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, accumulationId, amount, date, comment);
  }

  @override
  String toString() {
    return 'AccumulationOperationModel(id: $id, accumulationId: $accumulationId, amount: $amount, date: $date, comment: $comment)';
  }
}

/// @nodoc
abstract mixin class _$AccumulationOperationModelCopyWith<$Res>
    implements $AccumulationOperationModelCopyWith<$Res> {
  factory _$AccumulationOperationModelCopyWith(
          _AccumulationOperationModel value,
          $Res Function(_AccumulationOperationModel) _then) =
      __$AccumulationOperationModelCopyWithImpl;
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
class __$AccumulationOperationModelCopyWithImpl<$Res>
    implements _$AccumulationOperationModelCopyWith<$Res> {
  __$AccumulationOperationModelCopyWithImpl(this._self, this._then);

  final _AccumulationOperationModel _self;
  final $Res Function(_AccumulationOperationModel) _then;

  /// Create a copy of AccumulationOperationModel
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
    return _then(_AccumulationOperationModel(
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
