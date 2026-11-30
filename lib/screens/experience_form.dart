import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/providers/auth_state.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/portfolio_theme.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key, this.initialExperience});

  final Experience? initialExperience;

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  static const Map<String, String> _categoryChoices = <String, String>{
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  String _title = '';
  String _organization = '';
  String _period = '';
  String _description = '';
  String _category = 'internship';
  String _thumbnail = '';
  bool _submitting = false;

  bool get _isEdit => widget.initialExperience != null;

  @override
  void initState() {
    super.initState();
    final Experience? existing = widget.initialExperience;
    if (existing != null) {
      _title = existing.title;
      _organization = existing.organization;
      _period = existing.period;
      _description = existing.description;
      _category = _categoryChoices.containsKey(existing.category)
          ? existing.category
          : 'internship';
      _thumbnail = existing.thumbnail ?? '';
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
      final String cleanedThumb = _thumbnail.trim();
      final Experience draft = Experience(
        title: _title.trim(),
        organization: _organization.trim(),
        period: _period.trim(),
        description: _description.trim(),
        category: _category,
        thumbnail: cleanedThumb.isEmpty ? null : cleanedThumb,
      );
      final ApiClient api = context.read<ApiClient>();
      final String token = context.read<AuthState>().token!;
      if (_isEdit) {
        await api.updateExperience(
          widget.initialExperience!.id,
          draft,
          token: token,
        );
      } else {
        await api.createExperience(draft, token: token);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Experience berhasil diperbarui!'
                : 'Experience berhasil disimpan ke server!',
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
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Experience' : 'Add New Experience'),
      ),
      drawer: _isEdit ? null : const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: PortfolioTheme.accentSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: PortfolioTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Text(
                          'LIVE PREVIEW',
                          style: TextStyle(
                            color: PortfolioTheme.accentHot,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: PortfolioTheme.surface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _categoryChoices[_category] ?? _category,
                            style: const TextStyle(
                              color: PortfolioTheme.plum,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _title.trim().isEmpty
                          ? 'Judul Role / Posisi'
                          : _title.trim(),
                      style: const TextStyle(
                        color: PortfolioTheme.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _organization.trim().isEmpty
                          ? 'Nama Organisasi / Perusahaan'
                          : _organization.trim(),
                      style: const TextStyle(
                        color: PortfolioTheme.plum,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_period.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        _period.trim(),
                        style: const TextStyle(
                          color: PortfolioTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(
                  labelText: 'Title / Role',
                  hintText: 'Contoh: Consulting Analyst',
                  prefixIcon: Icon(Icons.work_outline),
                ),
                onChanged: (String value) => setState(() => _title = value),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul experience tidak boleh kosong';
                  }
                  if (value.trim().length < 3) {
                    return 'Judul minimal 3 karakter';
                  }
                  return null;
                },
                onSaved: (String? value) => _title = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _organization,
                decoration: const InputDecoration(
                  labelText: 'Organization (Opsional)',
                  hintText: 'Contoh: 180 Degrees Consulting UI',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                onChanged: (String value) =>
                    setState(() => _organization = value),
                onSaved: (String? value) => _organization = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _period,
                decoration: const InputDecoration(
                  labelText: 'Period (Opsional)',
                  hintText: 'Contoh: May 2026 - Nov 2026',
                  prefixIcon: Icon(Icons.date_range_outlined),
                ),
                onChanged: (String value) => setState(() => _period = value),
                onSaved: (String? value) => _period = value ?? '',
              ),
              const SizedBox(height: 16),
              const Text(
                'Category',
                style: TextStyle(
                  color: PortfolioTheme.plum,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categoryChoices.entries.map((
                  MapEntry<String, String> entry,
                ) {
                  final bool selected = _category == entry.key;
                  return ChoiceChip(
                    label: Text(entry.value),
                    selected: selected,
                    selectedColor: PortfolioTheme.accentSoft,
                    labelStyle: TextStyle(
                      color: selected
                          ? PortfolioTheme.accentHot
                          : PortfolioTheme.ink,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _category = entry.key),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _description,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Jelaskan tanggung jawab dan pencapaianmu...',
                  alignLabelWithHint: true,
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Deskripsi experience tidak boleh kosong';
                  }
                  if (value.trim().length < 10) {
                    return 'Deskripsi minimal 10 karakter';
                  }
                  return null;
                },
                onSaved: (String? value) => _description = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _thumbnail,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Thumbnail URL (Opsional)',
                  hintText: 'https://example.com/logo.png',
                  prefixIcon: Icon(Icons.link),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) return null;
                  if (!_isValidHttpUrl(value)) {
                    return 'Masukkan URL valid (http:// atau https://)';
                  }
                  return null;
                },
                onSaved: (String? value) => _thumbnail = value ?? '',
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
                        _isEdit ? 'Update Experience' : 'Save Experience',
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
