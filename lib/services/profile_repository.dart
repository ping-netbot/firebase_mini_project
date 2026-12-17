import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/profile_record.dart';

/// The storage contract for the saved profiles.
abstract class ProfileRepository {
  /// Saves one profile and returns it with the id the store assigned.
  Future<ProfileRecord> save(ProfileRecord record);

  /// The saved profiles, newest first.
  Future<List<ProfileRecord>> fetchAll();
}

/// The real implementation: one Firestore collection, one document per profile.
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// The collection name. Keeping it in one constant means the rules and the code
  /// cannot drift apart.
  static const String collectionName = 'profiles';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(collectionName);

  @override
  Future<ProfileRecord> save(ProfileRecord record) async {
    final DocumentReference<Map<String, dynamic>> document = await _collection
        .add(record.toMap());
    return ProfileRecord(
      id: document.id,
      name: record.name,
      age: record.age,
      hobby: record.hobby,
    );
  }

  @override
  Future<List<ProfileRecord>> fetchAll() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _collection
        .orderBy('name')
        .get();
    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> document) =>
              ProfileRecord.fromMap(document.id, document.data()),
        )
        .toList(growable: false);
  }
}

/// The in-memory implementation used in demo mode and in the tests.
class InMemoryProfileRepository implements ProfileRepository {
  InMemoryProfileRepository([List<ProfileRecord>? seed])
    : _records = <ProfileRecord>[...?seed];

  final List<ProfileRecord> _records;
  int _nextId = 1;

  @override
  Future<ProfileRecord> save(ProfileRecord record) async {
    final ProfileRecord stored = ProfileRecord(
      id: 'demo-${_nextId++}',
      name: record.name,
      age: record.age,
      hobby: record.hobby,
    );
    _records.add(stored);
    return stored;
  }

  @override
  Future<List<ProfileRecord>> fetchAll() async {
    final List<ProfileRecord> sorted = <ProfileRecord>[..._records]
      ..sort((ProfileRecord a, ProfileRecord b) => a.name.compareTo(b.name));
    return sorted;
  }
}
