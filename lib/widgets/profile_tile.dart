import 'package:material_ui/material_ui.dart';

import '../models/profile_record.dart';

/// One saved record on the display page.
class ProfileTile extends StatelessWidget {
  const ProfileTile({required this.record, super.key});

  final ProfileRecord record;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            record.name.isEmpty
                ? '?'
                : record.name.characters.first.toUpperCase(),
          ),
        ),
        title: Text(record.name.isEmpty ? 'Unnamed' : record.name),
        subtitle: Text('Age ${record.age}  ·  ${record.hobby}'),
      ),
    );
  }
}
