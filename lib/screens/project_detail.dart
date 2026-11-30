import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/providers/auth_state.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/portfolio_theme.dart';
import 'package:provider/provider.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.project});

  final Project project;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  bool _deleting = false;

  Future<void> _editProject() async {
    final bool ok = await ensureLoggedIn(context);
    if (!ok || !mounted) return;

    final bool? updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ProjectFormPage(initialProject: widget.project),
      ),
    );
    if (updated == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteProject() async {
    final bool ok = await ensureLoggedIn(context);
    if (!ok || !mounted) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Hapus Proyek?'),
        content: Text(
          'Proyek "${widget.project.title}" akan dihapus permanen dari server.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: PortfolioTheme.accentHot,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await context.read<ApiClient>().deleteProject(
        widget.project.id,
        token: context.read<AuthState>().token!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Proyek berhasil dihapus.')));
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
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Project project = widget.project;
    final String imageUrl = project.displayImageUrl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Detail'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit Project',
            onPressed: _deleting ? null : _editProject,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete Project',
            onPressed: _deleting ? null : _deleteProject,
            icon: _deleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.delete_outline,
                    color: PortfolioTheme.accentHot,
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: PortfolioTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: PortfolioTheme.border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: PortfolioTheme.shadow,
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: PortfolioTheme.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      project.categoryLabel,
                      style: const TextStyle(
                        color: PortfolioTheme.accentHot,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: PortfolioTheme.canvas,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: PortfolioTheme.border),
                    ),
                    child: Text(
                      'Year: ${project.year}',
                      style: const TextStyle(
                        color: PortfolioTheme.ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                project.title,
                style: const TextStyle(
                  color: PortfolioTheme.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              if (imageUrl.isNotEmpty) ...<Widget>[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    imageUrl,
                    width: double.infinity,
                    height: 190,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: double.infinity,
                      height: 100,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: PortfolioTheme.canvas,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: PortfolioTheme.border),
                      ),
                      child: const Text(
                        'Preview gambar tidak tersedia',
                        style: TextStyle(
                          color: PortfolioTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Divider(color: PortfolioTheme.border),
              const SizedBox(height: 14),
              _MetaRow(label: 'Stars', value: '${project.starCount}'),
              if (project.starredByNames.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                _MetaRow(label: 'Starred By', value: project.starredByNames),
              ],
              const SizedBox(height: 12),
              const Text(
                'Photo (Color) URL',
                style: TextStyle(
                  color: PortfolioTheme.plum,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                project.photoColor,
                style: const TextStyle(
                  color: PortfolioTheme.muted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Photo (B&W) URL',
                style: TextStyle(
                  color: PortfolioTheme.plum,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                project.photoBw,
                style: const TextStyle(
                  color: PortfolioTheme.muted,
                  fontSize: 13,
                ),
              ),
              if (project.projectImageUrl.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                const Text(
                  'Project Image URL',
                  style: TextStyle(
                    color: PortfolioTheme.plum,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  project.projectImageUrl,
                  style: const TextStyle(
                    color: PortfolioTheme.accentHot,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: const TextStyle(
              color: PortfolioTheme.plum,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: PortfolioTheme.ink, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
