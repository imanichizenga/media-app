//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:news_api_client/src/model/notice.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notice_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NoticeList {
  /// Returns a new [NoticeList] instance.
  NoticeList({required this.results});

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<Notice> results;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is NoticeList && other.results == results;

  @override
  int get hashCode => results.hashCode;

  factory NoticeList.fromJson(Map<String, dynamic> json) =>
      _$NoticeListFromJson(json);

  Map<String, dynamic> toJson() => _$NoticeListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
