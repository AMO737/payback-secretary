import 'package:json_annotation/json_annotation.dart';

part 'transaction.g.dart';

enum TransactionType {
  @JsonValue('lent')
  lent, // 貸した
  @JsonValue('borrowed')
  borrowed, // 借りた
}

enum TransactionStatus {
  @JsonValue('pending')
  pending, // 未返済
  @JsonValue('completed')
  completed, // 返済済み
}

@JsonSerializable()
class Transaction {
  final String id;
  final String userId;
  final String friendId;
  final TransactionType type;
  final int amount;
  final String? memo;
  final TransactionStatus status;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? dueDate;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime createdAt;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime updatedAt;

  static DateTime _dateTimeFromJson(dynamic value) {
    if (value is String) {
      return DateTime.parse(value);
    }
    return DateTime.fromMillisecondsSinceEpoch(value as int);
  }

  static DateTime? _dateTimeFromJsonNullable(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      return DateTime.parse(value);
    }
    return DateTime.fromMillisecondsSinceEpoch(value as int);
  }

  static dynamic _dateTimeToJson(DateTime date) => date.toIso8601String();
  static dynamic _dateTimeToJsonNullable(DateTime? date) =>
      date?.toIso8601String();

  Transaction({
    required this.id,
    required this.userId,
    required this.friendId,
    required this.type,
    required this.amount,
    this.memo,
    required this.status,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionToJson(this);
}
