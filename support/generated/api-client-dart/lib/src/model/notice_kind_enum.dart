//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// * `live` - live * `breaking` - breaking * `story` - story * `notice` - notice
enum NoticeKindEnum {
  @JsonValue(r'live')
  live(r'live'),
  @JsonValue(r'breaking')
  breaking(r'breaking'),
  @JsonValue(r'story')
  story(r'story'),
  @JsonValue(r'notice')
  notice(r'notice');

  const NoticeKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
