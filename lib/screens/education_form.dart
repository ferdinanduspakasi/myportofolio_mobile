import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key, this.openListOnSave = true});

  final bool openListOnSave;

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _endDateController = TextEditingController();
  Timer? _logoPreviewDebounce;
  String _institutionName = '';
  EducationDegree _degree = EducationDegree.bachelor;
  String _fieldOfStudy = '';
  String _logoUrl = '';
  String _previewLogoUrl = '';
  String _description = '';
  DateTime? _endedAt;
  bool _isSubmitting = false;

  Future<void> _selectEndDate() async {
    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (mounted && selectedDate != null) {
      setState(() {
        _endedAt = selectedDate;
        _endDateController.text = _formatDate(selectedDate);
      });
    }
  }

  bool _isValidLogoUrl(String value) {
    final Uri? uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  void _onLogoUrlChanged(String value) {
    _logoPreviewDebounce?.cancel();
    setState(() {
      _logoUrl = value;
      _previewLogoUrl = '';
    });

    final String url = value.trim();
    if (!_isValidLogoUrl(url)) return;

    _logoPreviewDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _previewLogoUrl = url;
      });
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    String? token;
    setState(() => _isSubmitting = true);
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      final currentToken = auth.token;
      if (currentToken == null) return;
      token = currentToken;

      final logoUrl = _logoUrl.trim();
      final saved = await api.createEducation(
        Education(
          institutionName: _institutionName.trim(),
          degree: _degree,
          fieldOfStudy: _fieldOfStudy.trim(),
          logoUrl: logoUrl.isEmpty ? null : logoUrl,
          description: _description.trim(),
          endedAt: _endedAt?.toUtc(),
        ),
        token: currentToken,
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      await _showSummary(saved);
      if (!mounted) return;
      if (widget.openListOnSave) {
        Navigator.of(context).pushReplacement<void, bool>(
          MaterialPageRoute(builder: (context) => const EducationListScreen()),
        );
      } else {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401 && token != null) {
        auth.clearSession(token);
        if (!mounted) return;
        _showError('Sesi berakhir. Login kembali, lalu tekan Simpan.');
        final loggedIn = await ensureLoggedIn(context);
        if (loggedIn && mounted) {
          ScaffoldMessenger.of(context).removeCurrentSnackBar();
        }
      } else if (mounted) {
        _showError(
          error.statusCode == 403
              ? 'Akun ini tidak memiliki izin untuk menambah pendidikan.'
              : 'Gagal menyimpan pendidikan (HTTP ${error.statusCode}).',
        );
      }
    } on http.ClientException {
      if (mounted) {
        _showError('Koneksi ke server terputus. Periksa daftar pendidikan.');
      }
    } on FormatException {
      if (mounted) {
        _showError(
          'Respons server tidak dapat dibaca. Periksa daftar pendidikan.',
        );
      }
    } finally {
      if (mounted && _isSubmitting) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showSummary(Education saved) {
    final degree = saved.degreeDisplay ?? saved.degree.label;
    final endDate = _formatDate(saved.endedAt?.toLocal());
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Education successfully added!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Institution: ${saved.institutionName}'),
                Text('Degree: $degree'),
                Text('Field of Study: ${saved.fieldOfStudy}'),
                Text('Logo URL: ${saved.logoUrl ?? '-'}'),
                Text('Description: ${saved.description}'),
                Text('End Date: $endDate'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime? date) =>
      date?.toIso8601String().split('T').first ?? '-';

  @override
  void dispose() {
    _logoPreviewDebounce?.cancel();
    _endDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Education Form')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: _isSubmitting ? null : const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLength: 255,
                  decoration: InputDecoration(
                    hintText: 'Nama sekolah/universitas',
                    labelText: 'Nama Institusi',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String value) {
                    setState(() {
                      _institutionName = value;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama institusi tidak boleh kosong!';
                    }
                    if (value.trim().length > 255) {
                      return 'Nama institusi maksimal 255 karakter.';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<EducationDegree>(
                  decoration: InputDecoration(
                    labelText: 'Jenjang Pendidikan',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  initialValue: _degree,
                  items: EducationDegree.values
                      .map(
                        (degree) => DropdownMenuItem(
                          value: degree,
                          child: Text(degree.label),
                        ),
                      )
                      .toList(),
                  onChanged: (EducationDegree? value) {
                    if (value == null) return;
                    setState(() {
                      _degree = value;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLength: 255,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Ilmu Komputer',
                    labelText: 'Bidang Studi',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String value) {
                    setState(() {
                      _fieldOfStudy = value;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Bidang studi tidak boleh kosong!';
                    }
                    if (value.trim().length > 255) {
                      return 'Bidang studi maksimal 255 karakter.';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: 'Opsional, gunakan URL http atau https',
                    labelText: 'URL Logo Institusi',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String value) {
                    _onLogoUrlChanged(value);
                  },
                  validator: (String? value) {
                    final String url = value?.trim() ?? '';
                    if (url.isNotEmpty && !_isValidLogoUrl(url)) {
                      return 'Masukkan URL logo valid dengan http atau https.';
                    }
                    return null;
                  },
                ),
              ),
              if (_previewLogoUrl.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pratinjau logo institusi',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8.0),
                      Container(
                        width: 120,
                        height: 120,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          borderRadius: BorderRadius.circular(5.0),
                        ),
                        child: Image.network(
                          _previewLogoUrl,
                          key: const ValueKey('education-logo-preview-image'),
                          width: 120,
                          height: 120,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.broken_image_outlined),
                                SizedBox(height: 4.0),
                                Text('Logo tidak dapat dimuat'),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Ceritakan pengalaman pendidikanmu',
                    labelText: 'Deskripsi (opsional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String value) {
                    setState(() {
                      _description = value;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  readOnly: true,
                  controller: _endDateController,
                  decoration: InputDecoration(
                    labelText: 'Tanggal Selesai (opsional)',
                    hintText: 'Pilih tanggal selesai',
                    suffixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onTap: _selectEndDate,
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.indigo),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Simpan',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
