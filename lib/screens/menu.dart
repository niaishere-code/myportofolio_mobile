import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/providers/auth_state.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list.dart';
import 'package:myportofolio_mobile/theme/portfolio_theme.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';
import 'package:provider/provider.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  static const String fullName = 'Rania Aqila';
  static const String npm = '2506623282';
  static const String className = 'PBP C';

  @override
  Widget build(BuildContext context) {
    final AuthState auth = context.watch<AuthState>();

    final List<PortfolioAction> actions = <PortfolioAction>[
      PortfolioAction(
        title: 'View Projects',
        subtitle: 'Lihat seluruh proyek dari Django REST API',
        icon: Icons.folder_special_outlined,
        isPrimary: true,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ProjectListScreen()),
          );
        },
      ),
      PortfolioAction(
        title: 'View Experiences',
        subtitle: 'Lihat riwayat organisasi & pengalaman kerja',
        icon: Icons.work_history_outlined,
        isPrimary: true,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const ExperienceListScreen(),
            ),
          );
        },
      ),
      PortfolioAction(
        title: 'Add Project',
        subtitle: 'Tambah proyek portofolio baru ke server',
        icon: Icons.add_circle_outline,
        onTap: () async {
          if (!await ensureLoggedIn(context)) return;
          if (!context.mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ProjectFormPage()),
          );
        },
      ),
      PortfolioAction(
        title: 'Add Experience',
        subtitle: 'Catat pengalaman baru ke server',
        icon: Icons.post_add_outlined,
        onTap: () async {
          if (!await ensureLoggedIn(context)) return;
          if (!context.mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ExperienceFormPage()),
          );
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('MyPortfolio'),
        actions: <Widget>[
          if (!auth.isLoggedIn)
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                );
              },
              icon: const Icon(
                Icons.login,
                color: PortfolioTheme.accentHot,
                size: 18,
              ),
              label: const Text(
                'Login',
                style: TextStyle(
                  color: PortfolioTheme.accentHot,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: PortfolioTheme.accentSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '@${auth.username}',
                    style: const TextStyle(
                      color: PortfolioTheme.accentHot,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: PortfolioTheme.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'COMPUTER SCIENCE • UNIVERSITAS INDONESIA',
                      style: TextStyle(
                        color: PortfolioTheme.accentHot,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    fullName,
                    style: TextStyle(
                      color: PortfolioTheme.ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'NPM $npm • $className',
                    style: TextStyle(
                      color: PortfolioTheme.muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Explore & Manage',
              style: TextStyle(
                color: PortfolioTheme.plum,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...actions.map(
              (PortfolioAction action) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ProjectActionCard(action: action),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
