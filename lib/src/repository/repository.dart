/// Generic repository contract. Any concrete storage backend (JSON file,
/// in-memory, database, ...) can implement this for a given entity type [T]
/// as long as it can produce a stable [String] id for each item.
abstract class Repository<T> {
  Future<List<T>> getAll();
  Future<T?> getById(String id);
  Future<void> add(T item);
  Future<void> update(T item);
  Future<void> remove(String id);
}
