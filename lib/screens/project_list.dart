import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/providers/auth_state.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/screens/project_detail.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/portfolio_theme.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  late Future<List<Project>> _projectsFuture;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _projectsFuture = _loadProjects();
    }
  }

  Future<List<Project>> _loadProjects() {
    final String? token = context.read<AuthState>().token;
    return context.read<ApiClient>().getProjects(token: token);
  }

  Future<void> _refresh() async {
    setState(() {
      _projectsFuture = _loadProjects();
    });
    await _projectsFuture;
  }

  Future<void> _openCreateForm() async {
    final bool ok = await ensureLoggedIn(context);
    if (!ok || !mounted) return;

    final bool? created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => const ProjectFormPage()),
    );
    if (created == true && mounted) {
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Projects')),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        backgroundColor: PortfolioTheme.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Project',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: RefreshIndicator(
        color: PortfolioTheme.accent,
        onRefresh: _refresh,
        child: FutureBuilder<List<Project>>(
          future: _projectsFuture,
          builder:
              (BuildContext context, AsyncSnapshot<List<Project>> snapshot) {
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
                        'Gagal memuat daftar proyek:\n${snapshot.error}',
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

                final List<Project> projects = snapshot.data ?? <Project>[];
                if (projects.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: const <Widget>[
                      SizedBox(height: 80),
                      Icon(
                        Icons.folder_open_outlined,
                        size: 52,
                        color: PortfolioTheme.muted,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Belum ada proyek yang dipublikasikan.\nTekan "+ Add Project" untuk menambahkan entri baru.',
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
                  itemCount: projects.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final Project project = projects[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () async {
                        final bool? changed = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute<bool>(
                            builder: (_) =>
                                ProjectDetailScreen(project: project),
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
                                    project.categoryLabel,
                                    style: const TextStyle(
                                      color: PortfolioTheme.accentHot,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: PortfolioTheme.canvas,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: PortfolioTheme.border,
                                    ),
                                  ),
                                  child: Text(
                                    '${project.year}',
                                    style: const TextStyle(
                                      color: PortfolioTheme.ink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              project.title,
                              style: const TextStyle(
                                color: PortfolioTheme.ink,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: PortfolioTheme.accentHot,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${project.starCount} stars',
                                  style: const TextStyle(
                                    color: PortfolioTheme.muted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                const Text(
                                  'Lihat Detail',
                                  style: TextStyle(
                                    color: PortfolioTheme.accentHot,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: PortfolioTheme.accentHot,
                                ),
                              ],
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
