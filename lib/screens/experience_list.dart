import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/providers/auth_state.dart';
import 'package:myportofolio_mobile/screens/experience_detail.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/portfolio_theme.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceListScreen extends StatefulWidget {
  const ExperienceListScreen({super.key});

  @override
  State<ExperienceListScreen> createState() => _ExperienceListScreenState();
}

class _ExperienceListScreenState extends State<ExperienceListScreen> {
  late Future<List<Experience>> _experiencesFuture;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _experiencesFuture = _loadExperiences();
    }
  }

  Future<List<Experience>> _loadExperiences() {
    final String? token = context.read<AuthState>().token;
    return context.read<ApiClient>().getExperiences(token: token);
  }

  Future<void> _refresh() async {
    setState(() {
      _experiencesFuture = _loadExperiences();
    });
    await _experiencesFuture;
  }

  Future<void> _openCreateForm() async {
    final bool ok = await ensureLoggedIn(context);
    if (!ok || !mounted) return;

    final bool? created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => const ExperienceFormPage()),
    );
    if (created == true && mounted) {
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Experiences')),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        backgroundColor: PortfolioTheme.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Experience',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: RefreshIndicator(
        color: PortfolioTheme.accent,
        onRefresh: _refresh,
        child: FutureBuilder<List<Experience>>(
          future: _experiencesFuture,
          builder:
              (BuildContext context, AsyncSnapshot<List<Experience>> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: PortfolioTheme.accent,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: <Widget>[
                      const SizedBox(height: 60),
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 48,
                        color: PortfolioTheme.accentHot,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Gagal memuat daftar experience:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: PortfolioTheme.ink),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ),
                    ],
                  );
                }

                final List<Experience> experiences =
                    snapshot.data ?? <Experience>[];
                if (experiences.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: const <Widget>[
                      SizedBox(height: 80),
                      Icon(
                        Icons.work_history_outlined,
                        size: 52,
                        color: PortfolioTheme.muted,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Belum ada riwayat experience yang tersimpan.\nTekan "+ Add Experience" untuk menambahkan entri baru.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: PortfolioTheme.muted,
                          height: 1.5,
                        ),
                      ),
                    ],
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 96),
                  itemCount: experiences.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final Experience exp = experiences[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () async {
                        final bool? changed = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute<bool>(
                            builder: (_) =>
                                ExperienceDetailScreen(experience: exp),
                          ),
                        );
                        if (changed == true && mounted) {
                          await _refresh();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: PortfolioTheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: PortfolioTheme.border),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: PortfolioTheme.shadow,
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: PortfolioTheme.accentSoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    exp.resolvedCategoryDisplay,
                                    style: const TextStyle(
                                      color: PortfolioTheme.accentHot,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (exp.period.isNotEmpty)
                                  Text(
                                    exp.period,
                                    style: const TextStyle(
                                      color: PortfolioTheme.muted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              exp.title,
                              style: const TextStyle(
                                color: PortfolioTheme.ink,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (exp.organization.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                exp.organization,
                                style: const TextStyle(
                                  color: PortfolioTheme.plum,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              exp.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: PortfolioTheme.muted,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
        ),
      ),
    );
  }
}
