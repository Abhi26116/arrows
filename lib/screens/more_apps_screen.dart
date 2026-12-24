import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../services/analytics_service.dart';
import '../services/more_apps_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_chrome.dart';
import '../widgets/arrow_glyph.dart';
import '../widgets/coin.dart';
import '../widgets/more_apps.dart';

/// Our other apps, one below the other. A tap opens the app's store page.
class MoreAppsScreen extends StatefulWidget {
  const MoreAppsScreen({super.key});

  @override
  State<MoreAppsScreen> createState() => _MoreAppsScreenState();
}

class _MoreAppsScreenState extends State<MoreAppsScreen> {
  @override
  void initState() {
    super.initState();
    Analytics.instance.track('more_apps_open');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AtmosphereBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeader(title: AppLocalizations.of(context).moreAppsOurs),
              Expanded(
                child: ListenableBuilder(
                  listenable: MoreAppsService.instance,
                  builder: (context, _) {
                    final apps = MoreAppsService.instance.apps;
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                      itemCount: apps.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => _AppRow(apps[i]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow(this.app);

  final OtherApp app;

  void _open() {
    SoundService.instance.play(Sfx.tap);
    MoreAppsService.instance.open(app);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 350;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GestureDetector(
          onTap: _open,
          child: GlowCard(
            tint: moreAppsTint,
            strength: 0.4,
            radius: 20,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                AppIcon(app, size: narrow ? 48 : 60),
                SizedBox(width: narrow ? 10 : 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 7,
                        runSpacing: 3,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(app.name, style: boldText(16.5, AppColors.ink)),
                          if (app.isNew) const NewBadge(),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        app.taglineIn(l.localeName),
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                      if (app.forKids) ...[
                        const SizedBox(height: 4),
                        Text(
                          l.moreAppsKids,
                          style: boldText(11.5, moreAppsTint),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // The whole row is the button; this says what it does.
                Container(
                  constraints: BoxConstraints(maxWidth: narrow ? 74 : 104),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: moreAppsTint,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l.moreAppsGet,
                      style: boldText(14, const Color(0xFF04231F)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
