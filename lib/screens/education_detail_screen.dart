import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final logoUrl = education.logoUrl;
    final startedAt = education.startedAt;
    final endedAt = education.endedAt;
    final degree = education.degreeDisplay ?? education.degree.label;
    final fields = <String, String>{
      'Jenjang Pendidikan': degree,
      'Bidang Studi': education.fieldOfStudy,
      'Deskripsi': education.description.isEmpty ? '—' : education.description,
      'Tanggal Mulai': startedAt == null
          ? '—'
          : localizations.formatFullDate(startedAt.toLocal()),
      'Tanggal Selesai': endedAt == null
          ? '—'
          : localizations.formatFullDate(endedAt.toLocal()),
      'Status': education.isOngoing ? 'Sedang berlangsung' : 'Selesai',
      'Jumlah Bintang': education.starCount.toString(),
      'Ditandai Bintang': education.isStarred ? 'Ya' : 'Tidak',
      'URL Logo Institusi': logoUrl == null || logoUrl.isEmpty ? '—' : logoUrl,
      'ID': education.id ?? '—',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pendidikan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            education.institutionName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (logoUrl != null && logoUrl.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Image.network(
                logoUrl,
                height: 112,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Text('Logo institusi tidak dapat dimuat.'),
              ),
            ),
          for (final field in fields.entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(field.key),
              subtitle: SelectableText(field.value),
            ),
        ],
      ),
    );
  }
}
