import 'package:material_ui/material_ui.dart';

import '../models/profile_record.dart';
import '../services/app_services.dart';
import '../widgets/error_banner.dart';
import '../widgets/profile_tile.dart';

/// The display page: every record in the collection, read from Firestore.
class ProfilesListScreen extends StatefulWidget {
  const ProfilesListScreen({required this.services, super.key});

  final AppServices services;

  @override
  State<ProfilesListScreen> createState() => _ProfilesListScreenState();
}

class _ProfilesListScreenState extends State<ProfilesListScreen> {
  late Future<List<ProfileRecord>> _recordsFuture;

  @override
  void initState() {
    super.initState();
    _recordsFuture = widget.services.profiles.fetchAll();
  }

  void _reload() {
    setState(() {
      _recordsFuture = widget.services.profiles.fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved profiles'),
        actions: <Widget>[
          IconButton(
            onPressed: _reload,
            tooltip: 'Reload',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<ProfileRecord>>(
          future: _recordsFuture,
          builder:
              (
                BuildContext context,
                AsyncSnapshot<List<ProfileRecord>> snapshot,
              ) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: ErrorBanner(
                      message: 'The saved profiles could not be loaded. Check the connection.',
                    ),
                  );
                }
                final List<ProfileRecord> records =
                    snapshot.data ?? const <ProfileRecord>[];
                if (records.isEmpty) {
                  return const Center(child: Text('No profiles saved yet.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: records.length,
                  itemBuilder: (BuildContext context, int index) =>
                      ProfileTile(record: records[index]),
                );
              },
        ),
      ),
    );
  }
}
