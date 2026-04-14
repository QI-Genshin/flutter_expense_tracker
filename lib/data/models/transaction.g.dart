// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

extension GetTransactionCollection on Isar {
  IsarCollection<Transaction> get transactions => this.collection();
}

const TransactionSchema = CollectionSchema(
  name: r'Transaction',
  id: -7042589692173800,
  properties: {
    r'amount': PropertySchema(id: 0, name: r'amount', type: IsarType.double),
    r'bookId': PropertySchema(id: 1, name: r'bookId', type: IsarType.string),
    r'categoryId': PropertySchema(id: 2, name: r'categoryId', type: IsarType.string),
    r'createdAt': PropertySchema(id: 3, name: r'createdAt', type: IsarType.dateTime),
    r'date': PropertySchema(id: 4, name: r'date', type: IsarType.dateTime),
    r'note': PropertySchema(id: 5, name: r'note', type: IsarType.string),
    r'tags': PropertySchema(id: 6, name: r'tags', type: IsarType.string),
    r'updatedAt': PropertySchema(id: 7, name: r'updatedAt', type: IsarType.dateTime),
    r'uuid': PropertySchema(id: 8, name: r'uuid', type: IsarType.string),
  },
  estimateSize: _transactionEstimateSize,
  serialize: _transactionSerialize,
  deserialize: _transactionDeserialize,
  deserializeProp: _transactionDeserializeProp,
  idName: r'id',
  indexes: {
    r'uuid': IndexSchema(id: 5874200827126105600, name: r'uuid', unique: true, replace: false, properties: [IndexPropertySchema(name: r'uuid', type: IndexType.hash, caseSensitive: true)]),
    r'bookId': IndexSchema(id: 5874200827126105601, name: r'bookId', unique: false, replace: false, properties: [IndexPropertySchema(name: r'bookId', type: IndexType.hash, caseSensitive: true)]),
    r'categoryId': IndexSchema(id: 5874200827126105602, name: r'categoryId', unique: false, replace: false, properties: [IndexPropertySchema(name: r'categoryId', type: IndexType.hash, caseSensitive: true)]),
    r'date': IndexSchema(id: 5874200827126105603, name: r'date', unique: false, replace: false, properties: [IndexPropertySchema(name: r'date', type: IndexType.value, caseSensitive: false)]),
  },
  links: {},
  embeddedSchemas: {},
  getId: _transactionGetId,
  getLinks: _transactionGetLinks,
  attach: _transactionAttach,
  version: '3.1.0+1',
);

int _transactionEstimateSize(Transaction object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.bookId.length * 3;
  bytesCount += 3 + object.categoryId.length * 3;
  if (object.note != null) bytesCount += 3 + object.note!.length * 3;
  bytesCount += 3 + object.tags.join(',').length * 3;
  if (object.updatedAt != null) bytesCount += 3 + 8;
  bytesCount += 3 + object.uuid.length * 3;
  return bytesCount;
}

void _transactionSerialize(Transaction object, IsarWriter writer, List<int> offsets, Map<Type, List<int>> allOffsets) {
  writer.writeDouble(offsets[0], object.amount);
  writer.writeString(offsets[1], object.bookId);
  writer.writeString(offsets[2], object.categoryId);
  writer.writeDateTime(offsets[3], object.createdAt);
  writer.writeDateTime(offsets[4], object.date);
  writer.writeString(offsets[5], object.note);
  writer.writeString(offsets[6], object.tags.join(','));
  writer.writeDateTime(offsets[7], object.updatedAt);
  writer.writeString(offsets[8], object.uuid);
}

Transaction _transactionDeserialize(Id id, IsarReader reader, List<int> offsets, Map<Type, List<int>> allOffsets) {
  final object = Transaction();
  object.amount = reader.readDouble(offsets[0]);
  object.bookId = reader.readString(offsets[1]);
  object.categoryId = reader.readString(offsets[2]);
  object.createdAt = reader.readDateTime(offsets[3]);
  object.date = reader.readDateTime(offsets[4]);
  object.id = id;
  object.note = reader.readStringOrNull(offsets[5]);
  final tagsStr = reader.readString(offsets[6]);
  object.tags = tagsStr.isEmpty ? [] : tagsStr.split(',');
  object.updatedAt = reader.readDateTimeOrNull(offsets[7]);
  object.uuid = reader.readString(offsets[8]);
  return object;
}

P _transactionDeserializeProp<P>(IsarReader reader, int propertyId, int offset, Map<Type, List<int>> allOffsets) {
  switch (propertyId) {
    case 0: return (reader.readDouble(offset)) as P;
    case 1: return (reader.readString(offset)) as P;
    case 2: return (reader.readString(offset)) as P;
    case 3: return (reader.readDateTime(offset)) as P;
    case 4: return (reader.readDateTime(offset)) as P;
    case 5: return (reader.readStringOrNull(offset)) as P;
    case 6: return (reader.readString(offset)) as P;
    case 7: return (reader.readDateTimeOrNull(offset)) as P;
    case 8: return (reader.readString(offset)) as P;
    default: throw IsarError('Unknown property with id $propertyId');
  }
}

Id _transactionGetId(Transaction object) => object.id;
List<IsarLinkBase<dynamic>> _transactionGetLinks(Transaction object) => [];
void _transactionAttach(IsarCollection<dynamic> col, Id id, Transaction object) => object.id = id;

extension TransactionQueryWhereSort on QueryBuilder<Transaction, Transaction, QWhere> {
  QueryBuilder<Transaction, Transaction, QAfterWhere> anyId() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IdWhereClause.any()));
  QueryBuilder<Transaction, Transaction, QAfterWhere> anyUuid() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IndexWhereClause.any(indexName: r'uuid')));
  QueryBuilder<Transaction, Transaction, QAfterWhere> anyDate() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IndexWhereClause.any(indexName: r'date')));
}

extension TransactionQueryWhere on QueryBuilder<Transaction, Transaction, QWhereClause> {
  QueryBuilder<Transaction, Transaction, QAfterWhereClause> uuidEqualTo(String uuid) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'uuid', value: [uuid])));
  QueryBuilder<Transaction, Transaction, QAfterWhereClause> bookIdEqualTo(String bookId) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'bookId', value: [bookId])));
  QueryBuilder<Transaction, Transaction, QAfterWhereClause> categoryIdEqualTo(String categoryId) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'categoryId', value: [categoryId])));
  QueryBuilder<Transaction, Transaction, QAfterWhereClause> dateEqualTo(DateTime date) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'date', value: [date])));
  QueryBuilder<Transaction, Transaction, QAfterWhereClause> dateGreaterThan(DateTime date) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.between(indexName: r'date', lower: [date], includeLower: false, upper: [])));
  QueryBuilder<Transaction, Transaction, QAfterWhereClause> dateLessThan(DateTime date) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.between(indexName: r'date', lower: [], upper: [date], includeUpper: false)));
  QueryBuilder<Transaction, Transaction, QAfterWhereClause> idEqualTo(Id id) => QueryBuilder.apply(this, (q) => q.addWhereClause(IdWhereClause.between(lower: id, upper: id)));
}

extension TransactionQueryFilter on QueryBuilder<Transaction, Transaction, QFilterCondition> {
  QueryBuilder<Transaction, Transaction, QAfterFilterCondition> uuidEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'uuid', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Transaction, Transaction, QAfterFilterCondition> bookIdEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'bookId', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Transaction, Transaction, QAfterFilterCondition> categoryIdEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'categoryId', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Transaction, Transaction, QAfterFilterCondition> dateBetween(DateTime lower, DateTime upper, {bool includeLower = true, bool includeUpper = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.between(property: r'date', lower: lower, upper: upper, includeLower: includeLower, includeUpper: includeUpper)));
  QueryBuilder<Transaction, Transaction, QAfterFilterCondition> amountGreaterThan(double value, {bool include = false}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'amount', value: value)));
  QueryBuilder<Transaction, Transaction, QAfterFilterCondition> amountLessThan(double value, {bool include = false}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.lessThan(include: include, property: r'amount', value: value)));
}

extension TransactionQuerySortBy on QueryBuilder<Transaction, Transaction, QSortBy> {
  QueryBuilder<Transaction, Transaction, QAfterSortBy> sortByDate() => QueryBuilder.apply(this, (q) => q.addSortBy(r'date', Sort.asc));
  QueryBuilder<Transaction, Transaction, QAfterSortBy> sortByDateDesc() => QueryBuilder.apply(this, (q) => q.addSortBy(r'date', Sort.desc));
  QueryBuilder<Transaction, Transaction, QAfterSortBy> sortByAmount() => QueryBuilder.apply(this, (q) => q.addSortBy(r'amount', Sort.asc));
  QueryBuilder<Transaction, Transaction, QAfterSortBy> sortByCreatedAt() => QueryBuilder.apply(this, (q) => q.addSortBy(r'createdAt', Sort.asc));
}

extension TransactionQuerySortThenBy on QueryBuilder<Transaction, Transaction, QSortThenBy> {
  QueryBuilder<Transaction, Transaction, QAfterSortBy> thenById() => QueryBuilder.apply(this, (q) => q.addSortBy(r'id', Sort.asc));
  QueryBuilder<Transaction, Transaction, QAfterSortBy> thenByDate() => QueryBuilder.apply(this, (q) => q.addSortBy(r'date', Sort.asc));
  QueryBuilder<Transaction, Transaction, QAfterSortBy> thenByAmount() => QueryBuilder.apply(this, (q) => q.addSortBy(r'amount', Sort.asc));
}

extension TransactionQueryProperty on QueryBuilder<Transaction, Transaction, QQueryProperty> {
  QueryBuilder<Transaction, int, QQueryOperations> idProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'id'));
  QueryBuilder<Transaction, String, QQueryOperations> uuidProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'uuid'));
  QueryBuilder<Transaction, String, QQueryOperations> bookIdProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'bookId'));
  QueryBuilder<Transaction, String, QQueryOperations> categoryIdProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'categoryId'));
  QueryBuilder<Transaction, double, QQueryOperations> amountProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'amount'));
  QueryBuilder<Transaction, DateTime, QQueryOperations> dateProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'date'));
  QueryBuilder<Transaction, DateTime, QQueryOperations> createdAtProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'createdAt'));
}
