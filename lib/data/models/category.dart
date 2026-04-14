import 'package:isar/isar.dart';

part 'category.g.dart';

enum TransactionType { income, expense }

@collection
class Category {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  @Index()
  late String bookId;

  late String name;

  late String iconCode;

  late int color;

  @enumerated
  @Index()
  late TransactionType type;

  int sortOrder = 0;

  late DateTime createdAt;

  DateTime? updatedAt;

  Category();

  Category.create({
    required this.uuid,
    required this.bookId,
    required this.name,
    required this.iconCode,
    required this.color,
    required this.type,
    this.sortOrder = 0,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'bookId': bookId,
      'name': name,
      'iconCode': iconCode,
      'color': color,
      'type': type.name,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static Category fromJson(Map<String, dynamic> json) {
    final category = Category()
      ..uuid = json['uuid'] as String
      ..bookId = json['bookId'] as String
      ..name = json['name'] as String
      ..iconCode = json['iconCode'] as String
      ..color = json['color'] as int
      ..type = TransactionType.values.byName(json['type'] as String)
      ..sortOrder = json['sortOrder'] as int? ?? 0
      ..createdAt = DateTime.parse(json['createdAt'] as String)
      ..updatedAt = json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null;
    return category;
  }

  String toCsvRow() {
    return [
      uuid,
      bookId,
      name,
      iconCode,
      color.toString(),
      type.name,
      sortOrder.toString(),
      createdAt.toIso8601String(),
      updatedAt?.toIso8601String() ?? '',
    ].join(',');
  }

  static String csvHeader() {
    return 'uuid,bookId,name,iconCode,color,type,sortOrder,createdAt,updatedAt';
  }
}
