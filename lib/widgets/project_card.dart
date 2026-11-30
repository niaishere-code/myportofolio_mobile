import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/theme/portfolio_theme.dart';

class PortfolioAction {
  const PortfolioAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
}

class ProjectActionCard extends StatelessWidget {
  const ProjectActionCard({super.key, required this.action});

  final PortfolioAction action;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: action.onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: action.isPrimary
              ? PortfolioTheme.accentSoft
              : PortfolioTheme.surface,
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
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: action.isPrimary
                    ? PortfolioTheme.accent
                    : PortfolioTheme.accentSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                action.icon,
                color: action.isPrimary
                    ? Colors.white
                    : PortfolioTheme.accentHot,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    action.title,
                    style: const TextStyle(
                      color: PortfolioTheme.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    action.subtitle,
                    style: const TextStyle(
                      color: PortfolioTheme.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: PortfolioTheme.accentHot,
            ),
          ],
        ),
      ),
    );
  }
}
