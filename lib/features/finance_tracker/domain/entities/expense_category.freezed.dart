// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expense_category.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExpenseCategory {
  String get id;
  String get name;
  double get limit;

  /// ID категории накоплений, куда уходит остаток от лимита этой траты
  String? get linkedAccumulationId;
  String? get description;
  int get colorValue;

  /// Create a copy of ExpenseCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ExpenseCategoryCopyWith<ExpenseCategory> get copyWith =>
      _$ExpenseCategoryCopyWithImpl<ExpenseCategory>(
          this as ExpenseCategory, _$identity);

  /// Serializes this ExpenseCategory to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as ExpenseCategory;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ExpenseCategory &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.limit, _this.limit) ||
                other.limit == _this.limit) &&
            (identical(
                    other.linkedAccumulationId, _this.linkedAccumulationId) ||
                other.linkedAccumulationId == _this.linkedAccumulationId) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.colorValue, _this.colorValue) ||
                other.colorValue == _this.colorValue));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ExpenseCategory;
    return Object.hash(runtimeType, _this.id, _this.name, _this.limit,
        _this.linkedAccumulationId, _this.description, _this.colorValue);
  }

  @override
  String toString() {
    final _this = this as ExpenseCategory;
    return 'ExpenseCategory(id: ${_this.id}, name: ${_this.name}, limit: ${_this.limit}, linkedAccumulationId: ${_this.linkedAccumulationId}, description: ${_this.description}, colorValue: ${_this.colorValue})';
  }
}

/// @nodoc
abstract mixin class $ExpenseCategoryCopyWith<$Res> {
  factory $ExpenseCategoryCopyWith(
          ExpenseCategory value, $Res Function(ExpenseCategory) _then) =
      _$ExpenseCategoryCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      double limit,
      String? linkedAccumulationId,
      String? description,
      int colorValue});
}

/// @nodoc
class _$ExpenseCategoryCopyWithImpl<$Res>
    implements $ExpenseCategoryCopyWith<$Res> {
  _$ExpenseCategoryCopyWithImpl(this._self, this._then);

  final ExpenseCategory _self;
  final $Res Function(ExpenseCategory) _then;

  /// Create a copy of ExpenseCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? limit = null,
    Object? linkedAccumulationId = freezed,
    Object? description = freezed,
    Object? colorValue = null,
  }) {
    return _then(ExpenseCategory(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      limit: null == limit
          ? _self.limit
          : limit // ignore: cast_nullable_to_non_nullable
              as double,
      linkedAccumulationId: freezed == linkedAccumulationId
          ? _self.linkedAccumulationId
          : linkedAccumulationId // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      colorValue: null == colorValue
          ? _self.colorValue
          : colorValue // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [ExpenseCategory].
extension ExpenseCategoryPatterns on ExpenseCategory {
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
    TResult Function(_ExpenseCategory value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ExpenseCategory() when $default != null:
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
    TResult Function(_ExpenseCategory value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ExpenseCategory():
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
    TResult? Function(_ExpenseCategory value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ExpenseCategory() when $default != null:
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
    TResult Function(String id, String name, double limit,
            String? linkedAccumulationId, String? description, int colorValue)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ExpenseCategory() when $default != null:
        return $default(_that.id, _that.name, _that.limit,
            _that.linkedAccumulationId, _that.description, _that.colorValue);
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
    TResult Function(String id, String name, double limit,
            String? linkedAccumulationId, String? description, int colorValue)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ExpenseCategory():
        return $default(_that.id, _that.name, _that.limit,
            _that.linkedAccumulationId, _that.description, _that.colorValue);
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
    TResult? Function(String id, String name, double limit,
            String? linkedAccumulationId, String? description, int colorValue)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ExpenseCategory() when $default != null:
        return $default(_that.id, _that.name, _that.limit,
            _that.linkedAccumulationId, _that.description, _that.colorValue);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _ExpenseCategory implements ExpenseCategory {
  const _ExpenseCategory(
      {required this.id,
      required this.name,
      this.limit = 0.0,
      this.linkedAccumulationId,
      this.description,
      this.colorValue = 0xFF2196F3});
  factory _ExpenseCategory.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  @JsonKey()
  final double limit;

  /// ID категории накоплений, куда уходит остаток от лимита этой траты
  @override
  final String? linkedAccumulationId;
  @override
  final String? description;
  @override
  @JsonKey()
  final int colorValue;

  /// Create a copy of ExpenseCategory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ExpenseCategoryCopyWith<_ExpenseCategory> get copyWith =>
      __$ExpenseCategoryCopyWithImpl<_ExpenseCategory>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ExpenseCategoryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ExpenseCategory &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.limit, limit) || other.limit == limit) &&
            (identical(other.linkedAccumulationId, linkedAccumulationId) ||
                other.linkedAccumulationId == linkedAccumulationId) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.colorValue, colorValue) ||
                other.colorValue == colorValue));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, limit, linkedAccumulationId,
        description, colorValue);
  }

  @override
  String toString() {
    return 'ExpenseCategory(id: $id, name: $name, limit: $limit, linkedAccumulationId: $linkedAccumulationId, description: $description, colorValue: $colorValue)';
  }
}

/// @nodoc
abstract mixin class _$ExpenseCategoryCopyWith<$Res>
    implements $ExpenseCategoryCopyWith<$Res> {
  factory _$ExpenseCategoryCopyWith(
          _ExpenseCategory value, $Res Function(_ExpenseCategory) _then) =
      __$ExpenseCategoryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      double limit,
      String? linkedAccumulationId,
      String? description,
      int colorValue});
}

/// @nodoc
class __$ExpenseCategoryCopyWithImpl<$Res>
    implements _$ExpenseCategoryCopyWith<$Res> {
  __$ExpenseCategoryCopyWithImpl(this._self, this._then);

  final _ExpenseCategory _self;
  final $Res Function(_ExpenseCategory) _then;

  /// Create a copy of ExpenseCategory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? limit = null,
    Object? linkedAccumulationId = freezed,
    Object? description = freezed,
    Object? colorValue = null,
  }) {
    return _then(_ExpenseCategory(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      limit: null == limit
          ? _self.limit
          : limit // ignore: cast_nullable_to_non_nullable
              as double,
      linkedAccumulationId: freezed == linkedAccumulationId
          ? _self.linkedAccumulationId
          : linkedAccumulationId // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      colorValue: null == colorValue
          ? _self.colorValue
          : colorValue // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
