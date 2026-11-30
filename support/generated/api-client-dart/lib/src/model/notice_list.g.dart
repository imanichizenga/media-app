// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NoticeListCWProxy {
  NoticeList results(List<Notice> results);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NoticeList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NoticeList(...).copyWith(id: 12, name: "My name")
  /// ````
  NoticeList call({List<Notice> results});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNoticeList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNoticeList.copyWith.fieldName(...)`
class _$NoticeListCWProxyImpl implements _$NoticeListCWProxy {
  const _$NoticeListCWProxyImpl(this._value);

  final NoticeList _value;

  @override
  NoticeList results(List<Notice> results) => this(results: results);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NoticeList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NoticeList(...).copyWith(id: 12, name: "My name")
  /// ````
  NoticeList call({Object? results = const $CopyWithPlaceholder()}) {
    return NoticeList(
      results: results == const $CopyWithPlaceholder()
          ? _value.results
          // ignore: cast_nullable_to_non_nullable
          : results as List<Notice>,
    );
  }
}

extension $NoticeListCopyWith on NoticeList {
  /// Returns a callable class that can be used as follows: `instanceOfNoticeList.copyWith(...)` or like so:`instanceOfNoticeList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NoticeListCWProxy get copyWith => _$NoticeListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NoticeList _$NoticeListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('NoticeList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['results']);
      final val = NoticeList(
        results: $checkedConvert(
          'results',
          (v) => (v as List<dynamic>)
              .map((e) => Notice.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$NoticeListToJson(NoticeList instance) =>
    <String, dynamic>{
      'results': instance.results.map((e) => e.toJson()).toList(),
    };
