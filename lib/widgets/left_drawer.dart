import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/providers/auth_state.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list.dart';
// import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/portfolio_theme.dart';
import 'package:provider/provider.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthState auth = context.watch<AuthState>();

    return Drawer(
      backgroundColor: PortfolioTheme.surface,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: const BoxDecoration(color: PortfolioTheme.accentSoft),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                const Text(
                  'MyPortfolio',
                  style: TextStyle(
                    color: PortfolioTheme.ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  auth.isLoggedIn
                      ? 'Logged in as @${auth.username}'
                      : 'Guest Mode (Public View)',
                  style: const TextStyle(
                    color: PortfolioTheme.plum,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.home_outlined,
              color: PortfolioTheme.accentHot,
            ),
            title: const Text('Home'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(builder: (_) => const MyHomePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.folder_special_outlined,
              color: PortfolioTheme.accentHot,
            ),
            title: const Text('Projects'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ProjectListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.work_history_outlined,
              color: PortfolioTheme.accentHot,
            ),
            title: const Text('Experiences'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ExperienceListScreen(),
                ),
              );
            },
          ),
          const Divider(color: PortfolioTheme.border),
          ListTile(
            leading: const Icon(
              Icons.add_circle_outline,
              color: PortfolioTheme.accentHot,
            ),
            title: const Text('Add Project'),
            onTap: () async {
              Navigator.pop(context);
              if (!await ensureLoggedIn(context)) return;
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ProjectFormPage(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.post_add_outlined,
              color: PortfolioTheme.accentHot,
            ),
            title: const Text('Add Experience'),
            onTap: () async {
              Navigator.pop(context);
              if (!await ensureLoggedIn(context)) return;
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ExperienceFormPage(),
                ),
              );
            },
          ),
          const Divider(color: PortfolioTheme.border),
          if (!auth.isLoggedIn)
            ListTile(
              leading: const Icon(Icons.login, color: PortfolioTheme.accentHot),
              title: const Text('Login'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                );
              },
            )
          else
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: PortfolioTheme.accentHot,
              ),
              title: const Text('Logout'),
              onTap: () async {
                // final ApiClient api = context.read<ApiClient>();
                Navigator.pop(context);
                await auth.logout();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Berhasil logout.')),
                );
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const MyHomePage()),
                );
              },
            ),
        ],
      ),
    );
  }
}
