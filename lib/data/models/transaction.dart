import 'package:isar/isar.dart';

part 'transaction.g.dart';

@collection
class Transaction {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  @Index()
  late String bookId;

  @Index()
  late String categoryId;

  late double amount;

  late DateTime date;

  String? note;

  late List<String> tags;

  late DateTime createdAt;

  DateTime? updatedAt;

  Transaction();

  Transaction.create({
    required this.uuid,
    required this.bookId,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note,
    this.tags = const [],
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'bookId': bookId,
      'categoryId': categoryId,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static Transaction fromJson(Map<String, dynamic> json) {
    final transaction = Transaction()
      ..uuid = json['uuid'] as String
      ..bookId = json['bookId'] as String
      ..categoryId = json['categoryId'] as String
      ..amount = (json['amount'] as num).toDouble()
      ..date = DateTime.parse(json['date'] as String)
      ..note = json['note'] as String?
      ..tags = (json['tags'] as List<dynamic>?)?.cast<String>() ?? []
      ..createdAt = DateTime.parse(json['createdAt'] as String)
      ..updatedAt = json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null;
    return transaction;
  }

  String toCsvRow() {
    return [
      uuid,
      bookId,
      categoryId,
      amount.toString(),
      date.toIso8601String(),
      note ?? '',
      tags.join(';'),
      createdAt.toIso8601String(),
      updatedAt?.toIso8601String() ?? '',
    ].join(',');
  }

  static String csvHeader() {
    return 'uuid,bookId,categoryId,amount,date,note,tags,createdAt,updatedAt';
  }
}
