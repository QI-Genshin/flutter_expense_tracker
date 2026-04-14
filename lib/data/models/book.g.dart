// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book.dart';

extension GetBookCollection on Isar {
  IsarCollection<Book> get books => this.collection();
}

const BookSchema = CollectionSchema(
  name: r'Book',
  id: -7042589692173700,
  properties: {
    r'createdAt': PropertySchema(id: 0, name: r'createdAt', type: IsarType.dateTime),
    r'currency': PropertySchema(id: 1, name: r'currency', type: IsarType.string),
    r'description': PropertySchema(id: 2, name: r'description', type: IsarType.string),
    r'isDefault': PropertySchema(id: 3, name: r'isDefault', type: IsarType.bool),
    r'name': PropertySchema(id: 4, name: r'name', type: IsarType.string),
    r'updatedAt': PropertySchema(id: 5, name: r'updatedAt', type: IsarType.dateTime),
    r'uuid': PropertySchema(id: 6, name: r'uuid', type: IsarType.string),
  },
  estimateSize: _bookEstimateSize,
  serialize: _bookSerialize,
  deserialize: _bookDeserialize,
  deserializeProp: _bookDeserializeProp,
  idName: r'id',
  indexes: {
    r'uuid': IndexSchema(id: 5874200827126105600, name: r'uuid', unique: true, replace: false, properties: [IndexPropertySchema(name: r'uuid', type: IndexType.hash, caseSensitive: true)]),
    r'name': IndexSchema(id: 5874200827126105601, name: r'name', unique: false, replace: false, properties: [IndexPropertySchema(name: r'name', type: IndexType.hash, caseSensitive: true)]),
    r'isDefault': IndexSchema(id: 5874200827126105602, name: r'isDefault', unique: false, replace: false, properties: [IndexPropertySchema(name: r'isDefault', type: IndexType.value, caseSensitive: false)]),
  },
  links: {},
  embeddedSchemas: {},
  getId: _bookGetId,
  getLinks: _bookGetLinks,
  attach: _bookAttach,
  version: '3.1.0+1',
);

int _bookEstimateSize(Book object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.currency.length * 3;
  if (object.description != null) {
    bytesCount += 3 + object.description!.length * 3;
  }
  bytesCount += 3 + object.name.length * 3;
  if (object.updatedAt != null) bytesCount += 3 + 8;
  bytesCount += 3 + object.uuid.length * 3;
  return bytesCount;
}

void _bookSerialize(Book object, IsarWriter writer, List<int> offsets, Map<Type, List<int>> allOffsets) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeString(offsets[1], object.currency);
  writer.writeString(offsets[2], object.description);
  writer.writeBool(offsets[3], object.isDefault);
  writer.writeString(offsets[4], object.name);
  writer.writeDateTime(offsets[5], object.updatedAt);
  writer.writeString(offsets[6], object.uuid);
}

Book _bookDeserialize(Id id, IsarReader reader, List<int> offsets, Map<Type, List<int>> allOffsets) {
  final object = Book();
  object.createdAt = reader.readDateTime(offsets[0]);
  object.currency = reader.readString(offsets[1]);
  object.description = reader.readStringOrNull(offsets[2]);
  object.id = id;
  object.isDefault = reader.readBool(offsets[3]);
  object.name = reader.readString(offsets[4]);
  object.updatedAt = reader.readDateTimeOrNull(offsets[5]);
  object.uuid = reader.readString(offsets[6]);
  return object;
}

P _bookDeserializeProp<P>(IsarReader reader, int propertyId, int offset, Map<Type, List<int>> allOffsets) {
  switch (propertyId) {
    case 0: return (reader.readDateTime(offset)) as P;
    case 1: return (reader.readString(offset)) as P;
    case 2: return (reader.readStringOrNull(offset)) as P;
    case 3: return (reader.readBool(offset)) as P;
    case 4: return (reader.readString(offset)) as P;
    case 5: return (reader.readDateTimeOrNull(offset)) as P;
    case 6: return (reader.readString(offset)) as P;
    default: throw IsarError('Unknown property with id $propertyId');
  }
}

Id _bookGetId(Book object) => object.id;
List<IsarLinkBase<dynamic>> _bookGetLinks(Book object) => [];
void _bookAttach(IsarCollection<dynamic> col, Id id, Book object) => object.id = id;

extension BookQueryWhereSort on QueryBuilder<Book, Book, QWhere> {
  QueryBuilder<Book, Book, QAfterWhere> anyId() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IdWhereClause.any()));
  QueryBuilder<Book, Book, QAfterWhere> anyUuid() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IndexWhereClause.any(indexName: r'uuid')));
  QueryBuilder<Book, Book, QAfterWhere> anyIsDefault() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IndexWhereClause.any(indexName: r'isDefault')));
}

extension BookQueryWhere on QueryBuilder<Book, Book, QWhereClause> {
  QueryBuilder<Book, Book, QAfterWhereClause> uuidEqualTo(String uuid) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'uuid', value: [uuid])));
  QueryBuilder<Book, Book, QAfterWhereClause> uuidNotEqualTo(String uuid) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.between(indexName: r'uuid', lower: [], upper: [uuid], includeUpper: false)).addWhereClause(IndexWhereClause.between(indexName: r'uuid', lower: [uuid], includeLower: false, upper: [])));
  QueryBuilder<Book, Book, QAfterWhereClause> nameEqualTo(String name, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'name', value: [name])));
  QueryBuilder<Book, Book, QAfterWhereClause> isDefaultEqualTo(bool value) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'isDefault', value: [value])));
  QueryBuilder<Book, Book, QAfterWhereClause> idEqualTo(Id id) => QueryBuilder.apply(this, (q) => q.addWhereClause(IdWhereClause.between(lower: id, upper: id)));
}

extension BookQueryFilter on QueryBuilder<Book, Book, QFilterCondition> {
  QueryBuilder<Book, Book, QAfterFilterCondition> uuidEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'uuid', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Book, Book, QAfterFilterCondition> nameEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'name', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Book, Book, QAfterFilterCondition> isDefaultEqualTo(bool value) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'isDefault', value: value)));
  QueryBuilder<Book, Book, QAfterFilterCondition> createdAtGreaterThan(DateTime value, {bool include = false}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'createdAt', value: value)));
}

extension BookQuerySortBy on QueryBuilder<Book, Book, QSortBy> {
  QueryBuilder<Book, Book, QAfterSortBy> sortByName() => QueryBuilder.apply(this, (q) => q.addSortBy(r'name', Sort.asc));
  QueryBuilder<Book, Book, QAfterSortBy> sortByCreatedAt() => QueryBuilder.apply(this, (q) => q.addSortBy(r'createdAt', Sort.asc));
}

extension BookQuerySortThenBy on QueryBuilder<Book, Book, QSortThenBy> {
  QueryBuilder<Book, Book, QAfterSortBy> thenById() => QueryBuilder.apply(this, (q) => q.addSortBy(r'id', Sort.asc));
  QueryBuilder<Book, Book, QAfterSortBy> thenByName() => QueryBuilder.apply(this, (q) => q.addSortBy(r'name', Sort.asc));
}

extension BookQueryProperty on QueryBuilder<Book, Book, QQueryProperty> {
  QueryBuilder<Book, int, QQueryOperations> idProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'id'));
  QueryBuilder<Book, String, QQueryOperations> uuidProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'uuid'));
  QueryBuilder<Book, String, QQueryOperations> nameProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'name'));
  QueryBuilder<Book, String, QQueryOperations> currencyProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'currency'));
  QueryBuilder<Book, DateTime, QQueryOperations> createdAtProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'createdAt'));
}
