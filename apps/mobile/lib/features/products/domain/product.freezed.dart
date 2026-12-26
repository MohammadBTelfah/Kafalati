// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Product {

 String get id; String get name; ProductCategory get category; CalendarDate get purchaseDate; int get warrantyMonths; String get currency; DateTime get createdAt; String? get store;/// In the smallest unit of the currency, because fractions of money must be exact.
 int? get price; String? get serialNumber; String? get notes;/// The name of the image file on this phone.
 String? get receiptImage;/// The image is in the account, but not on this phone yet.
 bool get receiptWaiting;
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCopyWith<Product> get copyWith => _$ProductCopyWithImpl<Product>(this as Product, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Product;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Product&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.purchaseDate, _this.purchaseDate) || other.purchaseDate == _this.purchaseDate)&&(identical(other.warrantyMonths, _this.warrantyMonths) || other.warrantyMonths == _this.warrantyMonths)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.store, _this.store) || other.store == _this.store)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.serialNumber, _this.serialNumber) || other.serialNumber == _this.serialNumber)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.receiptImage, _this.receiptImage) || other.receiptImage == _this.receiptImage)&&(identical(other.receiptWaiting, _this.receiptWaiting) || other.receiptWaiting == _this.receiptWaiting));
}


@override
int get hashCode {
  final _this = this as Product;
  return Object.hash(runtimeType,_this.id,_this.name,_this.category,_this.purchaseDate,_this.warrantyMonths,_this.currency,_this.createdAt,_this.store,_this.price,_this.serialNumber,_this.notes,_this.receiptImage,_this.receiptWaiting);
}

@override
String toString() {
  final _this = this as Product;
  return 'Product(id: ${_this.id}, name: ${_this.name}, category: ${_this.category}, purchaseDate: ${_this.purchaseDate}, warrantyMonths: ${_this.warrantyMonths}, currency: ${_this.currency}, createdAt: ${_this.createdAt}, store: ${_this.store}, price: ${_this.price}, serialNumber: ${_this.serialNumber}, notes: ${_this.notes}, receiptImage: ${_this.receiptImage}, receiptWaiting: ${_this.receiptWaiting})';
}


}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res>  {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) = _$ProductCopyWithImpl;
@useResult
$Res call({
 String id, String name, ProductCategory category, CalendarDate purchaseDate, int warrantyMonths, String currency, DateTime createdAt, String? store, int? price, String? serialNumber, String? notes, String? receiptImage, bool receiptWaiting
});




}
/// @nodoc
class _$ProductCopyWithImpl<$Res>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? category = null,Object? purchaseDate = null,Object? warrantyMonths = null,Object? currency = null,Object? createdAt = null,Object? store = freezed,Object? price = freezed,Object? serialNumber = freezed,Object? notes = freezed,Object? receiptImage = freezed,Object? receiptWaiting = null,}) {
  return _then(Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ProductCategory,purchaseDate: null == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as CalendarDate,warrantyMonths: null == warrantyMonths ? _self.warrantyMonths : warrantyMonths // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,store: freezed == store ? _self.store : store // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,receiptImage: freezed == receiptImage ? _self.receiptImage : receiptImage // ignore: cast_nullable_to_non_nullable
as String?,receiptWaiting: null == receiptWaiting ? _self.receiptWaiting : receiptWaiting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Product value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Product value)  $default,){
final _that = this;
switch (_that) {
case _Product():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Product value)?  $default,){
final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  ProductCategory category,  CalendarDate purchaseDate,  int warrantyMonths,  String currency,  DateTime createdAt,  String? store,  int? price,  String? serialNumber,  String? notes,  String? receiptImage,  bool receiptWaiting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.purchaseDate,_that.warrantyMonths,_that.currency,_that.createdAt,_that.store,_that.price,_that.serialNumber,_that.notes,_that.receiptImage,_that.receiptWaiting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  ProductCategory category,  CalendarDate purchaseDate,  int warrantyMonths,  String currency,  DateTime createdAt,  String? store,  int? price,  String? serialNumber,  String? notes,  String? receiptImage,  bool receiptWaiting)  $default,) {final _that = this;
switch (_that) {
case _Product():
return $default(_that.id,_that.name,_that.category,_that.purchaseDate,_that.warrantyMonths,_that.currency,_that.createdAt,_that.store,_that.price,_that.serialNumber,_that.notes,_that.receiptImage,_that.receiptWaiting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  ProductCategory category,  CalendarDate purchaseDate,  int warrantyMonths,  String currency,  DateTime createdAt,  String? store,  int? price,  String? serialNumber,  String? notes,  String? receiptImage,  bool receiptWaiting)?  $default,) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.purchaseDate,_that.warrantyMonths,_that.currency,_that.createdAt,_that.store,_that.price,_that.serialNumber,_that.notes,_that.receiptImage,_that.receiptWaiting);case _:
  return null;

}
}

}

/// @nodoc


class _Product extends Product {
  const _Product({required this.id, required this.name, required this.category, required this.purchaseDate, required this.warrantyMonths, required this.currency, required this.createdAt, this.store, this.price, this.serialNumber, this.notes, this.receiptImage, this.receiptWaiting = false}): super._();
  

@override final  String id;
@override final  String name;
@override final  ProductCategory category;
@override final  CalendarDate purchaseDate;
@override final  int warrantyMonths;
@override final  String currency;
@override final  DateTime createdAt;
@override final  String? store;
/// In the smallest unit of the currency, because fractions of money must be exact.
@override final  int? price;
@override final  String? serialNumber;
@override final  String? notes;
/// The name of the image file on this phone.
@override final  String? receiptImage;
/// The image is in the account, but not on this phone yet.
@override@JsonKey() final  bool receiptWaiting;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCopyWith<_Product> get copyWith => __$ProductCopyWithImpl<_Product>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Product&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.purchaseDate, purchaseDate) || other.purchaseDate == purchaseDate)&&(identical(other.warrantyMonths, warrantyMonths) || other.warrantyMonths == warrantyMonths)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.store, store) || other.store == store)&&(identical(other.price, price) || other.price == price)&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.receiptImage, receiptImage) || other.receiptImage == receiptImage)&&(identical(other.receiptWaiting, receiptWaiting) || other.receiptWaiting == receiptWaiting));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,category,purchaseDate,warrantyMonths,currency,createdAt,store,price,serialNumber,notes,receiptImage,receiptWaiting);
}

@override
String toString() {
    return 'Product(id: $id, name: $name, category: $category, purchaseDate: $purchaseDate, warrantyMonths: $warrantyMonths, currency: $currency, createdAt: $createdAt, store: $store, price: $price, serialNumber: $serialNumber, notes: $notes, receiptImage: $receiptImage, receiptWaiting: $receiptWaiting)';
}


}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) = __$ProductCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, ProductCategory category, CalendarDate purchaseDate, int warrantyMonths, String currency, DateTime createdAt, String? store, int? price, String? serialNumber, String? notes, String? receiptImage, bool receiptWaiting
});




}
/// @nodoc
class __$ProductCopyWithImpl<$Res>
    implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? category = null,Object? purchaseDate = null,Object? warrantyMonths = null,Object? currency = null,Object? createdAt = null,Object? store = freezed,Object? price = freezed,Object? serialNumber = freezed,Object? notes = freezed,Object? receiptImage = freezed,Object? receiptWaiting = null,}) {
  return _then(_Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ProductCategory,purchaseDate: null == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as CalendarDate,warrantyMonths: null == warrantyMonths ? _self.warrantyMonths : warrantyMonths // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,store: freezed == store ? _self.store : store // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,receiptImage: freezed == receiptImage ? _self.receiptImage : receiptImage // ignore: cast_nullable_to_non_nullable
as String?,receiptWaiting: null == receiptWaiting ? _self.receiptWaiting : receiptWaiting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
