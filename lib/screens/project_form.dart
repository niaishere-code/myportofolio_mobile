import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/providers/auth_state.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/portfolio_theme.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key, this.initialProject});

  final Project? initialProject;

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  static const Map<String, String> _categoryOptions = <String, String>{
    'event_management': 'Event Management',
    'writing': 'Writing',
    'business_case': 'Business Case',
    'product_management': 'Product Management',
  };

  String _title = '';
  String _category = 'product_management';
  int _year = DateTime.now().year;
  String _photoBw = '';
  String _photoColor = '';
  String _projectImageUrl = '';
  bool _submitting = false;

  bool get _isEdit => widget.initialProject != null;

  @override
  void initState() {
    super.initState();
    final Project? existing = widget.initialProject;
    if (existing != null) {
      _title = existing.title;
      _category = _categoryOptions.containsKey(existing.category)
          ? existing.category
          : 'product_management';
      _year = existing.year;
      _photoBw = existing.photoBw;
      _photoColor = existing.photoColor;
      _projectImageUrl = existing.projectImageUrl;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final bool ok = await ensureLoggedIn(context);
      if (!ok && mounted) {
        Navigator.pop(context, false);
      }
    });
  }

  bool _isValidHttpUrl(String value) {
    final Uri? uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final AuthState auth = context.read<AuthState>();
    if (!auth.isLoggedIn) {
      final bool ok = await ensureLoggedIn(context);
      if (!ok || !mounted) return;
    }

    setState(() => _submitting = true);
    try {
      final Project draft = Project(
        title: _title.trim(),
        category: _category,
        year: _year,
        photoBw: _photoBw.trim(),
        photoColor: _photoColor.trim(),
        projectImageUrl: _projectImageUrl.trim(),
      );
      final ApiClient api = context.read<ApiClient>();
      final String token = context.read<AuthState>().token!;
      if (_isEdit) {
        await api.updateProject(widget.initialProject!.id, draft, token: token);
      } else {
        await api.createProject(draft, token: token);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Proyek berhasil diperbarui!'
                : 'Proyek berhasil disimpan ke server!',
          ),
        ),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        context.read<AuthState>().clearSession();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sesi berakhir. Silakan login ulang.')),
        );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Terjadi kesalahan jaringan: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Project' : 'Add New Project')),
      drawer: _isEdit ? null : const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(
                  labelText: 'Project Title',
                  hintText: 'Contoh: ValuWaste Mobile Discovery',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul proyek tidak boleh kosong';
                  }
                  if (value.trim().length < 3) {
                    return 'Judul proyek minimal 3 karakter';
                  }
                  return null;
                },
                onSaved: (String? value) => _title = value ?? '',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _categoryOptions.entries
                    .map(
                      (MapEntry<String, String> entry) =>
                          DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                    )
                    .toList(),
                onChanged: (String? value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: '$_year',
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Year',
                  hintText: 'Contoh: 2026',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tahun proyek tidak boleh kosong';
                  }
                  final int? parsed = int.tryParse(value.trim());
                  if (parsed == null || parsed < 2000 || parsed > 2100) {
                    return 'Masukkan tahun yang valid (2000–2100)';
                  }
                  return null;
                },
                onSaved: (String? value) {
                  _year =
                      int.tryParse((value ?? '').trim()) ?? DateTime.now().year;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _photoBw,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Photo B&W URL',
                  hintText: 'https://example.com/project-bw.png',
                  prefixIcon: Icon(Icons.filter_b_and_w_outlined),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'URL foto B&W wajib diisi';
                  }
                  if (!_isValidHttpUrl(value)) {
                    return 'Masukkan URL valid (http:// atau https://)';
                  }
                  return null;
                },
                onSaved: (String? value) => _photoBw = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _photoColor,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Photo Color URL',
                  hintText: 'https://example.com/project-color.png',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'URL foto berwarna wajib diisi';
                  }
                  if (!_isValidHttpUrl(value)) {
                    return 'Masukkan URL valid (http:// atau https://)';
                  }
                  return null;
                },
                onSaved: (String? value) => _photoColor = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _projectImageUrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Project Image URL (Opsional)',
                  hintText: 'https://example.com/banner.png',
                  prefixIcon: Icon(Icons.link),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) return null;
                  if (!_isValidHttpUrl(value)) {
                    return 'Masukkan URL valid (http:// atau https://)';
                  }
                  return null;
                },
                onSaved: (String? value) => _projectImageUrl = value ?? '',
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: PortfolioTheme.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEdit ? 'Update Project' : 'Save Project',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
