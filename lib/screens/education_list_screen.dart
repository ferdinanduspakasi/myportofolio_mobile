import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});

  @override
  State<EducationListScreen> createState() => _EducationListScreenState();
}

class _EducationListScreenState extends State<EducationListScreen> {
  late Future<List<Education>> _educations;

  @override
  void initState() {
    super.initState();
    _educations = context.read<ApiClient>().getEducations();
  }

  Future<void> _reload() async {
    final request = context.read<ApiClient>().getEducations();
    setState(() => _educations = request);
    try {
      await request;
    } catch (_) {
      // FutureBuilder displays the error and offers another retry.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Education')),
      drawer: const LeftDrawer(),
      body: FutureBuilder<List<Education>>(
        future: _educations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is ApiException
                ? 'Gagal memuat pendidikan (HTTP ${error.statusCode}).'
                : 'Gagal memuat pendidikan.';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final educations = snapshot.data ?? const <Education>[];
          return RefreshIndicator(
            onRefresh: _reload,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (educations.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text('Belum ada data pendidikan.')),
                  )
                else
                  SliverList.builder(
                    itemCount: educations.length,
                    itemBuilder: (context, index) {
                      final education = educations[index];
                      final degree =
                          education.degreeDisplay ?? education.degree.label;
                      return Card(
                        child: ListTile(
                          title: Text(education.institutionName),
                          subtitle: Text('$degree · ${education.fieldOfStudy}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (context) =>
                                  EducationDetailScreen(education: education),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
