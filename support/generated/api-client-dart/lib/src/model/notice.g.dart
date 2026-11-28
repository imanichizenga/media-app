// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NoticeCWProxy {
  Notice id(String id);

  Notice kind(NoticeKindEnum kind);

  Notice title(String title);

  Notice body(String body);

  Notice url(String url);

  Notice image(String image);

  Notice createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Notice(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Notice(...).copyWith(id: 12, name: "My name")
  /// ````
  Notice call({
    String id,
    NoticeKindEnum kind,
    String title,
    String body,
    String url,
    String image,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotice.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotice.copyWith.fieldName(...)`
class _$NoticeCWProxyImpl implements _$NoticeCWProxy {
  const _$NoticeCWProxyImpl(this._value);

  final Notice _value;

  @override
  Notice id(String id) => this(id: id);

  @override
  Notice kind(NoticeKindEnum kind) => this(kind: kind);

  @override
  Notice title(String title) => this(title: title);

  @override
  Notice body(String body) => this(body: body);

  @override
  Notice url(String url) => this(url: url);

  @override
  Notice image(String image) => this(image: image);

  @override
  Notice createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Notice(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Notice(...).copyWith(id: 12, name: "My name")
  /// ````
  Notice call({
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? body = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
    Object? image = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return Notice(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as NoticeKindEnum,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      body: body == const $CopyWithPlaceholder()
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as String,
      url: url == const $CopyWithPlaceholder()
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String,
      image: image == const $CopyWithPlaceholder()
          ? _value.image
          // ignore: cast_nullable_to_non_nullable
          : image as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $NoticeCopyWith on Notice {
  /// Returns a callable class that can be used as follows: `instanceOfNotice.copyWith(...)` or like so:`instanceOfNotice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NoticeCWProxy get copyWith => _$NoticeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Notice _$NoticeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Notice', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'kind',
          'title',
          'body',
          'url',
          'image',
          'created_at',
        ],
      );
      final val = Notice(
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$NoticeKindEnumEnumMap, v),
        ),
        title: $checkedConvert('title', (v) => v as String),
        body: $checkedConvert('body', (v) => v as String),
        url: $checkedConvert('url', (v) => v as String),
        image: $checkedConvert('image', (v) => v as String),
        createdAt: $checkedConvert(
          'created_at',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    }, fieldKeyMap: const {'createdAt': 'created_at'});

Map<String, dynamic> _$NoticeToJson(Notice instance) => <String, dynamic>{
  'id': instance.id,
  'kind': _$NoticeKindEnumEnumMap[instance.kind]!,
  'title': instance.title,
  'body': instance.body,
  'url': instance.url,
  'image': instance.image,
  'created_at': instance.createdAt.toIso8601String(),
};

const _$NoticeKindEnumEnumMap = {
  NoticeKindEnum.live: 'live',
  NoticeKindEnum.breaking: 'breaking',
  NoticeKindEnum.story: 'story',
  NoticeKindEnum.notice: 'notice',
};
