import 'package:isar/isar.dart';

part 'book.g.dart';

@collection
class Book {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  @Index()
  late String name;

  String? description;

  late String currency;

  late DateTime createdAt;

  DateTime? updatedAt;

  @Index()
  late bool isDefault;

  Book();

  Book.create({
    required this.uuid,
    required this.name,
    this.description,
    required this.currency,
    required this.createdAt,
    this.updatedAt,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'name': name,
      'description': description,
      'currency': currency,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isDefault': isDefault,
    };
  }

  static Book fromJson(Map<String, dynamic> json) {
    final book = Book()
      ..uuid = json['uuid'] as String
      ..name = json['name'] as String
      ..description = json['description'] as String?
      ..currency = json['currency'] as String
      ..createdAt = DateTime.parse(json['createdAt'] as String)
      ..updatedAt = json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null
      ..isDefault = json['isDefault'] as bool? ?? false;
    return book;
  }

  String toCsvRow() {
    return [
      uuid,
      name,
      description ?? '',
      currency,
      createdAt.toIso8601String(),
      updatedAt?.toIso8601String() ?? '',
      isDefault.toString(),
    ].join(',');
  }

  static String csvHeader() {
    return 'uuid,name,description,currency,createdAt,updatedAt,isDefault';
  }
}
