import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../services/more_apps_service.dart';
import '../theme/app_theme.dart';
import 'coin.dart';

/// The colour of everything about our other apps.
const moreAppsTint = Color(0xFF2EC4B6);

/// "More apps from us" in Settings: their icons in a row, and a button to the
/// list. Not there at all while there is no app to show.
class MoreAppsCard extends StatefulWidget {
  const MoreAppsCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<MoreAppsCard> createState() => _MoreAppsCardState();
}

class _MoreAppsCardState extends State<MoreAppsCard> {
  @override
  void initState() {
    super.initState();
    MoreAppsService.instance.refresh();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: MoreAppsService.instance,
        builder: (context, _) {
          final apps = MoreAppsService.instance.apps;
          return apps.isEmpty ? const SizedBox.shrink() : _card(context, apps);
        },
      );

  Widget _card(BuildContext context, List<OtherApp> apps) {
    final l = AppLocalizations.of(context);
    const side = EdgeInsets.symmetric(horizontal: 16);
    return Semantics(
      container: true,
      child: GestureDetector(
        onTap: widget.onTap,
        child: GlowCard(
          tint: moreAppsTint,
          strength: 0.7,
          radius: 18,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: side,
                child: Row(
                  children: [
                    const Icon(Icons.grid_view_rounded, color: moreAppsTint),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l.moreAppsTitle,
                        style: boldText(17, AppColors.ink),
                      ),
                    ),
                    if (apps.any((a) => a.isNew)) const NewBadge(),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: side,
                child: Text(
                  l.moreAppsBody,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, box) {
                  // Four and a half across a phone: the cut one shows that
                  // the row goes on.
                  final size = ((box.maxWidth - 64) / 4.5).clamp(40.0, 64.0);
                  return ExcludeSemantics(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: side,
                      child: Row(
                        spacing: 12,
                        children: [
                          for (final app in apps) AppIcon(app, size: size),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Padding(
                padding: side,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: moreAppsTint,
                      foregroundColor: const Color(0xFF04231F),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(l.moreAppsSee)),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 19),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An app's icon: the one the table names, else the one that ships with this
/// app, which also stands in while the other loads; else its first letter.
class AppIcon extends StatelessWidget {
  const AppIcon(this.app, {super.key, required this.size});

  final OtherApp app;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = MoreAppsService.shippedIcon(app);
    final Widget fallback = asset != null
        ? Image.asset(asset, width: size, height: size, fit: BoxFit.cover)
        : ColoredBox(
            color: moreAppsTint.withValues(alpha: 0.2),
            child: Center(
              child: Text(
                app.name.characters.first,
                style: boldText(size * 0.45, moreAppsTint),
              ),
            ),
          );
    final url = app.iconUrl;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.225),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.225),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: url == null
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.cover,
              cacheWidth: 256,
              frameBuilder: (_, image, frame, now) =>
                  frame == null && !now ? fallback : image,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}

class NewBadge extends StatelessWidget {
  const NewBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Gold.main,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          AppLocalizations.of(context).moreAppsNew,
          style: boldText(10.5, Gold.ink),
        ),
      );
}
