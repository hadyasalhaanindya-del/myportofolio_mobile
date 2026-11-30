import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key});

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _title = "";
  String _description = "";
  String _techStack = "";
  String _projectUrl = "";
  String _projectImageUrl = "";
  bool _isSubmitting = false;
  bool _isOpening = true;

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

  bool _isValidUrl(String value) {
    if (value.trim().isEmpty) return true;
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.isScheme("http") || uri.isScheme("https")) &&
        uri.host.isNotEmpty;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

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

    setState(() {
      _isSubmitting = true;
    });

    final newProject = Project(
      title: _title.trim(),
      description: _description.trim(),
      techStack: _techStack.trim(),
      projectUrl: _projectUrl.trim(),
      projectImageUrl: _projectImageUrl.trim(),
    );

    try {
      final created = await context.read<ApiClient>().createProject(
        newProject,
        token: token,
      );

      if (!mounted) return;

      final navigator = Navigator.of(context);
      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Proyek Berhasil Disimpan'),
              ],
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: [
                  _buildSummaryRow('Nama Proyek', created.title),
                  _buildSummaryRow('Teknologi', created.techStack),
                  _buildSummaryRow('Deskripsi', created.description),
                  _buildSummaryRow(
                    'Tautan Proyek',
                    created.projectUrl.isEmpty
                        ? '(Tidak diisi)'
                        : created.projectUrl,
                  ),
                  _buildSummaryRow(
                    'URL Gambar',
                    created.projectImageUrl.isEmpty
                        ? '(Tidak diisi)'
                        : created.projectImageUrl,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  navigator.pop();
                  navigator.push(
                    MaterialPageRoute(
                      builder: (_) => const ProjectListScreen(),
                    ),
                  );
                },
                child: const Text('Lihat daftar'),
              ),
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _formKey.currentState!.reset();
                  setState(() {
                    _title = "";
                    _description = "";
                    _techStack = "";
                    _projectUrl = "";
                    _projectImageUrl = "";
                  });
                },
              ),
            ],
          );
        },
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
              'Gagal membuat proyek (${e.statusCode}): ${e.message}',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tambah Proyek Baru',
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
                      color: Colors.indigo.shade50,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        side: BorderSide(color: Colors.indigo.shade200),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.indigo),
                            SizedBox(width: 12.0),
                            Expanded(
                              child: Text(
                                "Formulir ini disinkronkan dengan backend DRF melalui endpoint /api/v1/projects/.",
                                style: TextStyle(
                                  fontSize: 13.0,
                                  color: Colors.indigo,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // === Project Name ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextFormField(
                        decoration: InputDecoration(
                          hintText: "Contoh: MyPortfolio Website",
                          labelText: "Nama Proyek (Title) *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          prefixIcon: const Icon(Icons.title),
                        ),
                        onChanged: (String? value) {
                          setState(() {
                            _title = value ?? "";
                          });
                        },
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Nama proyek wajib diisi!";
                          }
                          if (value.trim().length > 255) {
                            return "Nama proyek maksimal 255 karakter!";
                          }
                          return null;
                        },
                      ),
                    ),

                    // === Technology Used (Tech Stack) ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextFormField(
                        decoration: InputDecoration(
                          hintText: "Contoh: Flutter, Django, PostgreSQL",
                          labelText: "Teknologi yang Digunakan (Tech Stack) *",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          prefixIcon: const Icon(Icons.code),
                        ),
                        onChanged: (String? value) {
                          setState(() {
                            _techStack = value ?? "";
                          });
                        },
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Teknologi yang digunakan wajib diisi!";
                          }
                          if (value.trim().length > 255) {
                            return "Maksimal 255 karakter!";
                          }
                          return null;
                        },
                      ),
                    ),

                    // === Project Description ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextFormField(
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText:
                              "Deskripsikan detail proyek yang Anda buat...",
                          labelText: "Deskripsi Proyek *",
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
                            return "Deskripsi proyek wajib diisi!";
                          }
                          return null;
                        },
                      ),
                    ),

                    // === Project Link / URL ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextFormField(
                        decoration: InputDecoration(
                          hintText:
                              "Contoh: https://github.com/username/project",
                          labelText: "Tautan Proyek (URL, Opsional)",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          prefixIcon: const Icon(Icons.link),
                        ),
                        onChanged: (String? value) {
                          setState(() {
                            _projectUrl = value ?? "";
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

                    // === Project Image URL ===
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextFormField(
                        decoration: InputDecoration(
                          hintText: "Contoh: https://example.com/image.png",
                          labelText: "URL Gambar Proyek (Opsional)",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          prefixIcon: const Icon(Icons.image),
                        ),
                        onChanged: (String? value) {
                          setState(() {
                            _projectImageUrl = value ?? "";
                          });
                        },
                        validator: (String? value) {
                          if (value != null && value.trim().isNotEmpty) {
                            if (value.trim().length > 500) {
                              return "URL gambar maksimal 500 karakter!";
                            }
                            if (!_isValidUrl(value)) {
                              return "Format URL tidak valid! Harus diawali http:// atau https://";
                            }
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
                            _isSubmitting ? "Menyimpan..." : "Simpan Proyek",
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
