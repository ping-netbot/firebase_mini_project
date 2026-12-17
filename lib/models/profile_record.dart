/// One saved profile: the three fields the form collects.
///
/// Kept as plain Dart so it can be tested, cached and rendered without Firebase.
class ProfileRecord {
  const ProfileRecord({
    required this.id,
    required this.name,
    required this.age,
    required this.hobby,
  });

  /// Builds a record from a Firestore document.
  factory ProfileRecord.fromMap(String id, Map<String, dynamic> data) {
    return ProfileRecord(
      id: id,
      name: (data['name'] as String?)?.trim() ?? '',
      age: (data['age'] as num?)?.toInt() ?? 0,
      hobby: (data['hobby'] as String?)?.trim() ?? '',
    );
  }

  /// The Firestore document id, or an empty string before the record is saved.
  final String id;

  /// The person's name.
  final String name;

  /// The person's age.
  final int age;

  /// The person's favourite hobby.
  final String hobby;

  /// The document body written to Firestore. The id is the document key, not a field.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{'name': name, 'age': age, 'hobby': hobby};
  }
}
