// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category.dart';

extension GetCategoryCollection on Isar {
  IsarCollection<Category> get categorys => this.collection();
}

const CategorySchema = CollectionSchema(
  name: r'Category',
  id: 5043156879270700,
  properties: {
    r'bookId': PropertySchema(id: 0, name: r'bookId', type: IsarType.string),
    r'color': PropertySchema(id: 1, name: r'color', type: IsarType.long),
    r'createdAt': PropertySchema(id: 2, name: r'createdAt', type: IsarType.dateTime),
    r'iconCode': PropertySchema(id: 3, name: r'iconCode', type: IsarType.string),
    r'name': PropertySchema(id: 4, name: r'name', type: IsarType.string),
    r'sortOrder': PropertySchema(id: 5, name: r'sortOrder', type: IsarType.long),
    r'type': PropertySchema(id: 6, name: r'type', type: IsarType.string),
    r'updatedAt': PropertySchema(id: 7, name: r'updatedAt', type: IsarType.dateTime),
    r'uuid': PropertySchema(id: 8, name: r'uuid', type: IsarType.string),
  },
  estimateSize: _categoryEstimateSize,
  serialize: _categorySerialize,
  deserialize: _categoryDeserialize,
  deserializeProp: _categoryDeserializeProp,
  idName: r'id',
  indexes: {
    r'uuid': IndexSchema(id: 5874200827126105600, name: r'uuid', unique: true, replace: false, properties: [IndexPropertySchema(name: r'uuid', type: IndexType.hash, caseSensitive: true)]),
    r'bookId': IndexSchema(id: 5874200827126105601, name: r'bookId', unique: false, replace: false, properties: [IndexPropertySchema(name: r'bookId', type: IndexType.hash, caseSensitive: true)]),
    r'type': IndexSchema(id: 5874200827126105602, name: r'type', unique: false, replace: false, properties: [IndexPropertySchema(name: r'type', type: IndexType.hash, caseSensitive: true)]),
  },
  links: {},
  embeddedSchemas: {},
  getId: _categoryGetId,
  getLinks: _categoryGetLinks,
  attach: _categoryAttach,
  version: '3.1.0+1',
);

int _categoryEstimateSize(Category object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.bookId.length * 3;
  bytesCount += 3 + object.iconCode.length * 3;
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.type.name.length * 3;
  if (object.updatedAt != null) bytesCount += 3 + 8;
  bytesCount += 3 + object.uuid.length * 3;
  return bytesCount;
}

void _categorySerialize(Category object, IsarWriter writer, List<int> offsets, Map<Type, List<int>> allOffsets) {
  writer.writeString(offsets[0], object.bookId);
  writer.writeLong(offsets[1], object.color);
  writer.writeDateTime(offsets[2], object.createdAt);
  writer.writeString(offsets[3], object.iconCode);
  writer.writeString(offsets[4], object.name);
  writer.writeLong(offsets[5], object.sortOrder);
  writer.writeString(offsets[6], object.type.name);
  writer.writeDateTime(offsets[7], object.updatedAt);
  writer.writeString(offsets[8], object.uuid);
}

Category _categoryDeserialize(Id id, IsarReader reader, List<int> offsets, Map<Type, List<int>> allOffsets) {
  final object = Category();
  object.bookId = reader.readString(offsets[0]);
  object.color = reader.readLong(offsets[1]);
  object.createdAt = reader.readDateTime(offsets[2]);
  object.iconCode = reader.readString(offsets[3]);
  object.id = id;
  object.name = reader.readString(offsets[4]);
  object.sortOrder = reader.readLong(offsets[5]);
  object.type = TransactionType.values.byName(reader.readString(offsets[6]));
  object.updatedAt = reader.readDateTimeOrNull(offsets[7]);
  object.uuid = reader.readString(offsets[8]);
  return object;
}

P _categoryDeserializeProp<P>(IsarReader reader, int propertyId, int offset, Map<Type, List<int>> allOffsets) {
  switch (propertyId) {
    case 0: return (reader.readString(offset)) as P;
    case 1: return (reader.readLong(offset)) as P;
    case 2: return (reader.readDateTime(offset)) as P;
    case 3: return (reader.readString(offset)) as P;
    case 4: return (reader.readString(offset)) as P;
    case 5: return (reader.readLong(offset)) as P;
    case 6: return (TransactionType.values.byName(reader.readString(offset))) as P;
    case 7: return (reader.readDateTimeOrNull(offset)) as P;
    case 8: return (reader.readString(offset)) as P;
    default: throw IsarError('Unknown property with id $propertyId');
  }
}

Id _categoryGetId(Category object) => object.id;
List<IsarLinkBase<dynamic>> _categoryGetLinks(Category object) => [];
void _categoryAttach(IsarCollection<dynamic> col, Id id, Category object) => object.id = id;

extension CategoryQueryWhereSort on QueryBuilder<Category, Category, QWhere> {
  QueryBuilder<Category, Category, QAfterWhere> anyId() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IdWhereClause.any()));
  QueryBuilder<Category, Category, QAfterWhere> anyUuid() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IndexWhereClause.any(indexName: r'uuid')));
}

extension CategoryQueryWhere on QueryBuilder<Category, Category, QWhereClause> {
  QueryBuilder<Category, Category, QAfterWhereClause> uuidEqualTo(String uuid) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'uuid', value: [uuid])));
  QueryBuilder<Category, Category, QAfterWhereClause> bookIdEqualTo(String bookId) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'bookId', value: [bookId])));
  QueryBuilder<Category, Category, QAfterWhereClause> typeEqualTo(TransactionType type) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'type', value: [type.name])));
  QueryBuilder<Category, Category, QAfterWhereClause> idEqualTo(Id id) => QueryBuilder.apply(this, (q) => q.addWhereClause(IdWhereClause.between(lower: id, upper: id)));
}

extension CategoryQueryFilter on QueryBuilder<Category, Category, QFilterCondition> {
  QueryBuilder<Category, Category, QAfterFilterCondition> uuidEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'uuid', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Category, Category, QAfterFilterCondition> bookIdEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'bookId', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Category, Category, QAfterFilterCondition> typeEqualTo(TransactionType value) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'type', value: value.name)));
  QueryBuilder<Category, Category, QAfterFilterCondition> nameEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'name', value: value, caseSensitive: caseSensitive)));
}

extension CategoryQuerySortBy on QueryBuilder<Category, Category, QSortBy> {
  QueryBuilder<Category, Category, QAfterSortBy> sortBySortOrder() => QueryBuilder.apply(this, (q) => q.addSortBy(r'sortOrder', Sort.asc));
  QueryBuilder<Category, Category, QAfterSortBy> sortByName() => QueryBuilder.apply(this, (q) => q.addSortBy(r'name', Sort.asc));
  QueryBuilder<Category, Category, QAfterSortBy> sortByCreatedAt() => QueryBuilder.apply(this, (q) => q.addSortBy(r'createdAt', Sort.asc));
}

extension CategoryQuerySortThenBy on QueryBuilder<Category, Category, QSortThenBy> {
  QueryBuilder<Category, Category, QAfterSortBy> thenById() => QueryBuilder.apply(this, (q) => q.addSortBy(r'id', Sort.asc));
  QueryBuilder<Category, Category, QAfterSortBy> thenBySortOrder() => QueryBuilder.apply(this, (q) => q.addSortBy(r'sortOrder', Sort.asc));
}

extension CategoryQueryProperty on QueryBuilder<Category, Category, QQueryProperty> {
  QueryBuilder<Category, int, QQueryOperations> idProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'id'));
  QueryBuilder<Category, String, QQueryOperations> uuidProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'uuid'));
  QueryBuilder<Category, String, QQueryOperations> bookIdProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'bookId'));
  QueryBuilder<Category, TransactionType, QQueryOperations> typeProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'type'));
  QueryBuilder<Category, String, QQueryOperations> nameProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'name'));
  QueryBuilder<Category, int, QQueryOperations> sortOrderProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'sortOrder'));
  QueryBuilder<Category, DateTime, QQueryOperations> createdAtProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'createdAt'));
}
