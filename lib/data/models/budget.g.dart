// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget.dart';

extension GetBudgetCollection on Isar {
  IsarCollection<Budget> get budgets => this.collection();
}

const BudgetSchema = CollectionSchema(
  name: r'Budget',
  id: -7042589692173900,
  properties: {
    r'amount': PropertySchema(id: 0, name: r'amount', type: IsarType.double),
    r'bookId': PropertySchema(id: 1, name: r'bookId', type: IsarType.string),
    r'categoryId': PropertySchema(id: 2, name: r'categoryId', type: IsarType.string),
    r'createdAt': PropertySchema(id: 3, name: r'createdAt', type: IsarType.dateTime),
    r'month': PropertySchema(id: 4, name: r'month', type: IsarType.long),
    r'updatedAt': PropertySchema(id: 5, name: r'updatedAt', type: IsarType.dateTime),
    r'uuid': PropertySchema(id: 6, name: r'uuid', type: IsarType.string),
    r'year': PropertySchema(id: 7, name: r'year', type: IsarType.long),
  },
  estimateSize: _budgetEstimateSize,
  serialize: _budgetSerialize,
  deserialize: _budgetDeserialize,
  deserializeProp: _budgetDeserializeProp,
  idName: r'id',
  indexes: {
    r'uuid': IndexSchema(id: 5874200827126105600, name: r'uuid', unique: true, replace: false, properties: [IndexPropertySchema(name: r'uuid', type: IndexType.hash, caseSensitive: true)]),
    r'bookId': IndexSchema(id: 5874200827126105601, name: r'bookId', unique: false, replace: false, properties: [IndexPropertySchema(name: r'bookId', type: IndexType.hash, caseSensitive: true)]),
    r'categoryId': IndexSchema(id: 5874200827126105602, name: r'categoryId', unique: false, replace: false, properties: [IndexPropertySchema(name: r'categoryId', type: IndexType.hash, caseSensitive: true)]),
    r'month': IndexSchema(id: 5874200827126105603, name: r'month', unique: false, replace: false, properties: [IndexPropertySchema(name: r'month', type: IndexType.value, caseSensitive: false)]),
    r'year': IndexSchema(id: 5874200827126105604, name: r'year', unique: false, replace: false, properties: [IndexPropertySchema(name: r'year', type: IndexType.value, caseSensitive: false)]),
  },
  links: {},
  embeddedSchemas: {},
  getId: _budgetGetId,
  getLinks: _budgetGetLinks,
  attach: _budgetAttach,
  version: '3.1.0+1',
);

int _budgetEstimateSize(Budget object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.bookId.length * 3;
  bytesCount += 3 + object.categoryId.length * 3;
  if (object.updatedAt != null) bytesCount += 3 + 8;
  bytesCount += 3 + object.uuid.length * 3;
  return bytesCount;
}

void _budgetSerialize(Budget object, IsarWriter writer, List<int> offsets, Map<Type, List<int>> allOffsets) {
  writer.writeDouble(offsets[0], object.amount);
  writer.writeString(offsets[1], object.bookId);
  writer.writeString(offsets[2], object.categoryId);
  writer.writeDateTime(offsets[3], object.createdAt);
  writer.writeLong(offsets[4], object.month);
  writer.writeDateTime(offsets[5], object.updatedAt);
  writer.writeString(offsets[6], object.uuid);
  writer.writeLong(offsets[7], object.year);
}

Budget _budgetDeserialize(Id id, IsarReader reader, List<int> offsets, Map<Type, List<int>> allOffsets) {
  final object = Budget();
  object.amount = reader.readDouble(offsets[0]);
  object.bookId = reader.readString(offsets[1]);
  object.categoryId = reader.readString(offsets[2]);
  object.createdAt = reader.readDateTime(offsets[3]);
  object.id = id;
  object.month = reader.readLong(offsets[4]);
  object.updatedAt = reader.readDateTimeOrNull(offsets[5]);
  object.uuid = reader.readString(offsets[6]);
  object.year = reader.readLong(offsets[7]);
  return object;
}

P _budgetDeserializeProp<P>(IsarReader reader, int propertyId, int offset, Map<Type, List<int>> allOffsets) {
  switch (propertyId) {
    case 0: return (reader.readDouble(offset)) as P;
    case 1: return (reader.readString(offset)) as P;
    case 2: return (reader.readString(offset)) as P;
    case 3: return (reader.readDateTime(offset)) as P;
    case 4: return (reader.readLong(offset)) as P;
    case 5: return (reader.readDateTimeOrNull(offset)) as P;
    case 6: return (reader.readString(offset)) as P;
    case 7: return (reader.readLong(offset)) as P;
    default: throw IsarError('Unknown property with id $propertyId');
  }
}

Id _budgetGetId(Budget object) => object.id;
List<IsarLinkBase<dynamic>> _budgetGetLinks(Budget object) => [];
void _budgetAttach(IsarCollection<dynamic> col, Id id, Budget object) => object.id = id;

extension BudgetQueryWhereSort on QueryBuilder<Budget, Budget, QWhere> {
  QueryBuilder<Budget, Budget, QAfterWhere> anyId() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IdWhereClause.any()));
  QueryBuilder<Budget, Budget, QAfterWhere> anyUuid() => QueryBuilder.apply(this, (q) => q.addWhereClause(const IndexWhereClause.any(indexName: r'uuid')));
}

extension BudgetQueryWhere on QueryBuilder<Budget, Budget, QWhereClause> {
  QueryBuilder<Budget, Budget, QAfterWhereClause> uuidEqualTo(String uuid) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'uuid', value: [uuid])));
  QueryBuilder<Budget, Budget, QAfterWhereClause> bookIdEqualTo(String bookId) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'bookId', value: [bookId])));
  QueryBuilder<Budget, Budget, QAfterWhereClause> categoryIdEqualTo(String categoryId) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'categoryId', value: [categoryId])));
  QueryBuilder<Budget, Budget, QAfterWhereClause> monthEqualTo(int month) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'month', value: [month])));
  QueryBuilder<Budget, Budget, QAfterWhereClause> yearEqualTo(int year) => QueryBuilder.apply(this, (q) => q.addWhereClause(IndexWhereClause.equalTo(indexName: r'year', value: [year])));
  QueryBuilder<Budget, Budget, QAfterWhereClause> idEqualTo(Id id) => QueryBuilder.apply(this, (q) => q.addWhereClause(IdWhereClause.between(lower: id, upper: id)));
}

extension BudgetQueryFilter on QueryBuilder<Budget, Budget, QFilterCondition> {
  QueryBuilder<Budget, Budget, QAfterFilterCondition> uuidEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'uuid', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Budget, Budget, QAfterFilterCondition> bookIdEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'bookId', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryIdEqualTo(String value, {bool caseSensitive = true}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.equalTo(property: r'categoryId', value: value, caseSensitive: caseSensitive)));
  QueryBuilder<Budget, Budget, QAfterFilterCondition> amountGreaterThan(double value, {bool include = false}) => QueryBuilder.apply(this, (q) => q.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'amount', value: value)));
}

extension BudgetQuerySortBy on QueryBuilder<Budget, Budget, QSortBy> {
  QueryBuilder<Budget, Budget, QAfterSortBy> sortByYear() => QueryBuilder.apply(this, (q) => q.addSortBy(r'year', Sort.asc));
  QueryBuilder<Budget, Budget, QAfterSortBy> sortByMonth() => QueryBuilder.apply(this, (q) => q.addSortBy(r'month', Sort.asc));
  QueryBuilder<Budget, Budget, QAfterSortBy> sortByAmount() => QueryBuilder.apply(this, (q) => q.addSortBy(r'amount', Sort.asc));
  QueryBuilder<Budget, Budget, QAfterSortBy> sortByCreatedAt() => QueryBuilder.apply(this, (q) => q.addSortBy(r'createdAt', Sort.asc));
}

extension BudgetQuerySortThenBy on QueryBuilder<Budget, Budget, QSortThenBy> {
  QueryBuilder<Budget, Budget, QAfterSortBy> thenById() => QueryBuilder.apply(this, (q) => q.addSortBy(r'id', Sort.asc));
  QueryBuilder<Budget, Budget, QAfterSortBy> thenByYear() => QueryBuilder.apply(this, (q) => q.addSortBy(r'year', Sort.asc));
  QueryBuilder<Budget, Budget, QAfterSortBy> thenByMonth() => QueryBuilder.apply(this, (q) => q.addSortBy(r'month', Sort.asc));
}

extension BudgetQueryProperty on QueryBuilder<Budget, Budget, QQueryProperty> {
  QueryBuilder<Budget, int, QQueryOperations> idProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'id'));
  QueryBuilder<Budget, String, QQueryOperations> uuidProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'uuid'));
  QueryBuilder<Budget, String, QQueryOperations> bookIdProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'bookId'));
  QueryBuilder<Budget, String, QQueryOperations> categoryIdProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'categoryId'));
  QueryBuilder<Budget, double, QQueryOperations> amountProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'amount'));
  QueryBuilder<Budget, int, QQueryOperations> monthProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'month'));
  QueryBuilder<Budget, int, QQueryOperations> yearProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'year'));
  QueryBuilder<Budget, DateTime, QQueryOperations> createdAtProperty() => QueryBuilder.apply(this, (q) => q.addPropertyName(r'createdAt'));
}
