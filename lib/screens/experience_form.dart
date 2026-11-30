import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = "";
  String _category = "full-time";
  String _status = "on going";
  String _description = "";
  String _thumbnail = "";
  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isOpening = true;

  final List<Map<String, String>> _categories = [
    {'value': 'full-time', 'label': 'Full-Time'},
    {'value': 'part-time', 'label': 'Part-Time'},
    {'value': 'internship', 'label': 'Internship (Magang)'},
    {'value': 'freelance', 'label': 'Freelance'},
    {'value': 'volunteer', 'label': 'Volunteer (Sukarelawan)'},
    {'value': 'research', 'label': 'Research (Riset)'},
    {'value': 'organization', 'label': 'Organization (Organisasi)'},
  ];

  final List<Map<String, String>> _statusOptions = [
    {'value': 'on going', 'label': 'On Going (Sedang Berjalan)'},
    {'value': 'finished', 'label': 'Finished (Selesai)'},
  ];

  bool _isValidUrl(String value) {
    if (value.trim().isEmpty) return true;
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.isScheme("http") || uri.isScheme("https")) &&
        uri.host.isNotEmpty;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Belum dipilih";
    return "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Future<void> _pickStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startedAt ?? DateTime.now(),
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startedAt = picked;
      });
    }
  }

  Future<void> _pickEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? (_startedAt ?? DateTime.now()),
      firstDate: _startedAt ?? DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _endedAt = picked;
      });
    }
  }

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authenticated = await ensureLoggedIn(context);
      if (!mounted) return;
      if (!authenticated) {
        Navigator.of(context).maybePop();
        return;
      }
      setState(() => _isOpening = false);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startedAt != null &&
        _endedAt != null &&
        _endedAt!.isBefore(_startedAt!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Tanggal selesai tidak boleh mendahului tanggal mulai!",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final authenticated = await ensureLoggedIn(context);
    if (!mounted) return;
    if (!authenticated) return;

    final token = context.read<AuthState>().token;
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Token autentikasi tidak ditemukan. Silakan login kembali.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final experience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      thumbnail: _thumbnail.trim().isEmpty ? null : _thumbnail.trim(),
      startedAt: _startedAt,
      endedAt: _endedAt,
      status: _status,
    );

    try {
      final created = await context.read<ApiClient>().createExperience(
        experience,
        token: token,
      );
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text('Pengalaman Berhasil Disimpan'),
            ],
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                _buildSummaryRow('Judul Pengalaman', created.title),
                _buildSummaryRow('Kategori', created.category),
                _buildSummaryRow('Status', created.status),
                _buildSummaryRow('Deskripsi', created.description),
                _buildSummaryRow(
                  'Thumbnail URL',
                  created.thumbnail?.isEmpty ?? true
                      ? '(Tidak diisi)'
                      : created.thumbnail!,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _formKey.currentState!.reset();
                setState(() {
                  _title = "";
                  _category = "full-time";
                  _status = "on going";
                  _description = "";
                  _thumbnail = "";
                  _startedAt = null;
                  _endedAt = null;
                });
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi telah berakhir (401). Silakan login ulang.'),
          ),
        );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan pengalaman (${e.statusCode}): ${e.message}',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tambah Pengalaman Baru',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const LeftDrawer(),
      body: _isOpening
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      color: Colors.purple.shade50,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        side: BorderSide(color: Colors.purple.shade200),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Icon(Icons.work, color: Colors.purple),
                            SizedBox(width: 12.0),
                            Expanded(
                              child: Text(
                                "Formulir ini disesuaikan dengan model Experience pada backend Django.",
                                style: TextStyle(
                                  fontSize: 13.0,
                                  color: Colors.purple,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // === Judul Pengalaman / Posisi ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextFormField(
                        decoration: InputDecoration(
                          hintText: "Contoh: Software Engineer Intern",
                          labelText: "Judul Pengalaman / Posisi *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          prefixIcon: const Icon(Icons.badge),
                        ),
                        onChanged: (String? value) {
                          setState(() {
                            _title = value ?? "";
                          });
                        },
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Judul pengalaman wajib diisi!";
                          }
                          if (value.trim().length > 255) {
                            return "Judul pengalaman maksimal 255 karakter!";
                          }
                          return null;
                        },
                      ),
                    ),

                    // === Kategori Pengalaman (Dropdown) ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: "Kategori Pengalaman *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          prefixIcon: const Icon(Icons.work_outline),
                        ),
                        initialValue: _category,
                        items: _categories.map((cat) {
                          return DropdownMenuItem<String>(
                            value: cat['value'],
                            child: Text(cat['label']!),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _category = newValue;
                            });
                          }
                        },
                      ),
                    ),

                    // === Status Pengalaman (Dropdown) ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: "Status Pekerjaan/Aktivitas *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          prefixIcon: const Icon(Icons.access_time),
                        ),
                        initialValue: _status,
                        items: _statusOptions.map((st) {
                          return DropdownMenuItem<String>(
                            value: st['value'],
                            child: Text(st['label']!),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _status = newValue;
                            });
                          }
                        },
                      ),
                    ),

                    // === Deskripsi Pengalaman ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextFormField(
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: "Jelaskan peran, tanggung jawab, dan pencapaian Anda...",
                          labelText: "Deskripsi Pengalaman *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          prefixIcon: const Icon(Icons.description),
                        ),
                        onChanged: (String? value) {
                          setState(() {
                            _description = value ?? "";
                          });
                        },
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Deskripsi pengalaman wajib diisi!";
                          }
                          return null;
                        },
                      ),
                    ),

                    // === Tanggal Mulai & Tanggal Selesai (DatePicker) ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.calendar_today, size: 18),
                              label: Text(
                                _startedAt == null
                                    ? "Mulai: Pilih Tanggal"
                                    : "Mulai: ${_formatDate(_startedAt)}",
                                style: const TextStyle(fontSize: 12),
                              ),
                              onPressed: () => _pickStartDate(context),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.event_available, size: 18),
                              label: Text(
                                _endedAt == null
                                    ? "Selesai: Pilih Tanggal"
                                    : "Selesai: ${_formatDate(_endedAt)}",
                                style: const TextStyle(fontSize: 12),
                              ),
                              onPressed: () => _pickEndDate(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_startedAt != null &&
                        _endedAt != null &&
                        _endedAt!.isBefore(_startedAt!))
                      const Padding(
                        padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
                        child: Text(
                          "Peringatan: Tanggal selesai tidak boleh mendahului tanggal mulai!",
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),

                    // === URL Thumbnail / Foto (Opsional) ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextFormField(
                        decoration: InputDecoration(
                          hintText:
                              "Contoh: https://example.com/company-logo.png",
                          labelText: "URL Logo Perusahaan / Foto (Opsional)",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          prefixIcon: const Icon(Icons.image_outlined),
                        ),
                        onChanged: (String? value) {
                          setState(() {
                            _thumbnail = value ?? "";
                          });
                        },
                        validator: (String? value) {
                          if (value != null &&
                              value.trim().isNotEmpty &&
                              !_isValidUrl(value)) {
                            return "Format URL tidak valid! Harus diawali http:// atau https://";
                          }
                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: 16.0),

                    // === Tombol Simpan ===
                    Center(
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save, color: Colors.white),
                          label: Text(
                            _isSubmitting
                                ? "Menyimpan..."
                                : "Simpan Pengalaman",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                          onPressed: _isSubmitting ? null : _submit,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20.0),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14)),
          const Divider(),
        ],
      ),
    );
  }
}
