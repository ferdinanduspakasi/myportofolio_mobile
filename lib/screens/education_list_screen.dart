import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});

  @override
  State<EducationListScreen> createState() => _EducationListScreenState();
}

class _EducationListScreenState extends State<EducationListScreen> {
  late Future<List<Education>> _educations;
  EducationDegree? _selectedDegree;

  @override
  void initState() {
    super.initState();
    _educations = context.read<ApiClient>().getEducations();
  }

  Future<void> _reload() async {
    final request = context.read<ApiClient>().getEducations();
    setState(() {
      _educations = request;
    });
    try {
      await request;
    } catch (_) {
      // FutureBuilder displays the error and offers another retry.
    }
  }

  Future<void> _addEducation() async {
    if (!await ensureLoggedIn(context) || !mounted) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => const EducationFormPage(openListOnSave: false),
      ),
    );
    if (mounted && saved == true) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Education')),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEducation,
        tooltip: 'Tambah Pendidikan',
        child: const Icon(Icons.add),
      ),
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
          final matchingEducations = _selectedDegree == null
              ? educations
              : educations
                    .where((education) => education.degree == _selectedDegree)
                    .toList();
          return RefreshIndicator(
            onRefresh: _reload,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Filter jenjang',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<EducationDegree>(
                          value: _selectedDegree,
                          isExpanded: true,
                          hint: const Text('Semua jenjang'),
                          items: [
                            const DropdownMenuItem<EducationDegree>(
                              child: Text('Semua jenjang'),
                            ),
                            for (final degree in EducationDegree.values)
                              DropdownMenuItem(
                                value: degree,
                                child: Text(degree.label),
                              ),
                          ],
                          onChanged: (degree) {
                            setState(() => _selectedDegree = degree);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                if (matchingEducations.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        educations.isEmpty
                            ? 'Belum ada data pendidikan.'
                            : 'Tidak ada data untuk jenjang ini.',
                      ),
                    ),
                  )
                else
                  SliverList.builder(
                    itemCount: matchingEducations.length,
                    itemBuilder: (context, index) {
                      final education = matchingEducations[index];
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
