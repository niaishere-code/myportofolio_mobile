import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/providers/auth_state.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/portfolio_theme.dart';
import 'package:provider/provider.dart';

class ExperienceDetailScreen extends StatefulWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  @override
  State<ExperienceDetailScreen> createState() => _ExperienceDetailScreenState();
}

class _ExperienceDetailScreenState extends State<ExperienceDetailScreen> {
  bool _deleting = false;

  Future<void> _editExperience() async {
    final bool ok = await ensureLoggedIn(context);
    if (!ok || !mounted) return;

    final bool? updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) =>
            ExperienceFormPage(initialExperience: widget.experience),
      ),
    );
    if (updated == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteExperience() async {
    final bool ok = await ensureLoggedIn(context);
    if (!ok || !mounted) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Hapus Experience?'),
        content: Text(
          'Experience "${widget.experience.title}" akan dihapus permanen dari server.',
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
      await context.read<ApiClient>().deleteExperience(
        widget.experience.id,
        token: context.read<AuthState>().token!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Experience berhasil dihapus.')),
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
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Experience experience = widget.experience;
    final String? thumbnailUrl = experience.thumbnail;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Experience Detail'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit Experience',
            onPressed: _deleting ? null : _editExperience,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete Experience',
            onPressed: _deleting ? null : _deleteExperience,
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
                      experience.resolvedCategoryDisplay,
                      style: const TextStyle(
                        color: PortfolioTheme.accentHot,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (experience.isOngoing)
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
                      child: const Text(
                        'Ongoing',
                        style: TextStyle(
                          color: PortfolioTheme.plum,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                experience.title,
                style: const TextStyle(
                  color: PortfolioTheme.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              if (experience.organization.isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  experience.organization,
                  style: const TextStyle(
                    color: PortfolioTheme.plum,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (thumbnailUrl != null &&
                  thumbnailUrl.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    thumbnailUrl.trim(),
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Divider(color: PortfolioTheme.border),
              const SizedBox(height: 14),
              if (experience.period.isNotEmpty) ...<Widget>[
                _MetaRow(label: 'Period', value: experience.period),
                const SizedBox(height: 10),
              ],
              _MetaRow(label: 'Stars', value: '${experience.starCount}'),
              if (experience.starredByNames.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                _MetaRow(label: 'Starred By', value: experience.starredByNames),
              ],
              const SizedBox(height: 16),
              const Text(
                'Description',
                style: TextStyle(
                  color: PortfolioTheme.plum,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                experience.description,
                style: const TextStyle(
                  color: PortfolioTheme.ink,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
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
