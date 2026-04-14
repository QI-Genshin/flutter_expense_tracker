import 'package:isar/isar.dart';

part 'budget.g.dart';

@collection
class Budget {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  @Index()
  late String bookId;

  @Index()
  late String categoryId;

  late double amount;

  @Index()
  late int month;

  @Index()
  late int year;

  late DateTime createdAt;

  DateTime? updatedAt;

  Budget();

  Budget.create({
    required this.uuid,
    required this.bookId,
    required this.categoryId,
    required this.amount,
    required this.month,
    required this.year,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'bookId': bookId,
      'categoryId': categoryId,
      'amount': amount,
      'month': month,
      'year': year,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static Budget fromJson(Map<String, dynamic> json) {
    final budget = Budget()
      ..uuid = json['uuid'] as String
      ..bookId = json['bookId'] as String
      ..categoryId = json['categoryId'] as String
      ..amount = (json['amount'] as num).toDouble()
      ..month = json['month'] as int
      ..year = json['year'] as int
      ..createdAt = DateTime.parse(json['createdAt'] as String)
      ..updatedAt = json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null;
    return budget;
  }

  String toCsvRow() {
    return [
      uuid,
      bookId,
      categoryId,
      amount.toString(),
      month.toString(),
      year.toString(),
      createdAt.toIso8601String(),
      updatedAt?.toIso8601String() ?? '',
    ].join(',');
  }

  static String csvHeader() {
    return 'uuid,bookId,categoryId,amount,month,year,createdAt,updatedAt';
  }
}
