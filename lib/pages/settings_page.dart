import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app_config.dart';
import '../pro.dart';
import '../review_prompt.dart';
import '../ui_shared.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final theme = Theme.of(context);
    final language = ref.watch(languageProvider);
    final mode = ref.watch(themeModeProvider);
    final store = ref.watch(proProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: PageWidth(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppConfig.pagePadding,
              8,
              AppConfig.pagePadding,
              28,
            ),
            children: [
              SectionHeader(title: l.language),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l.arabic),
                    selected: language == 'ar',
                    onSelected: (_) =>
                        ref.read(languageProvider.notifier).select('ar'),
                  ),
                  ChoiceChip(
                    label: Text(l.english),
                    selected: language == 'en',
                    onSelected: (_) =>
                        ref.read(languageProvider.notifier).select('en'),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SectionHeader(title: l.theme),
              Wrap(
                spacing: 8,
                children: [
                  for (final (label, value) in [
                    (l.themeSystem, ThemeMode.system),
                    (l.themeLight, ThemeMode.light),
                    (l.themeDark, ThemeMode.dark),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: mode == value,
                      onSelected: (_) =>
                          ref.read(themeModeProvider.notifier).select(value),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(),
              ListenableBuilder(
                listenable: store,
                builder: (context, _) => StudioTile(
                  icon: Icons.auto_awesome_outlined,
                  title: l.proTitle,
                  subtitle: store.pro ? l.proOwned : l.proMore,
                  trailing: store.pro
                      ? Icon(
                          Icons.check_circle,
                          color: theme.colorScheme.primary,
                          size: 20,
                        )
                      : null,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const ProPage()),
                  ),
                ),
              ),
              const Divider(),
              StudioTile(
                icon: Icons.share_outlined,
                title: l.shareApp,
                onTap: () => SharePlus.instance.share(
                  ShareParams(
                    text: '${l.brand}\n${AppConfig.playStore}',
                    sharePositionOrigin: null,
                  ),
                ),
              ),
              StudioTile(
                icon: Icons.star_outline,
                title: l.rateApp,
                onTap: () => ReviewPrompt.rateFromSettings(),
              ),
              StudioTile(
                icon: Icons.apps,
                title: l.ourApps,
                onTap: () => openExternal(context, AppConfig.ourApps),
              ),
              const Divider(),
              StudioTile(
                icon: Icons.privacy_tip_outlined,
                title: l.privacy,
                onTap: () => openExternal(context, AppConfig.privacy),
              ),
              StudioTile(
                icon: Icons.description_outlined,
                title: l.terms,
                onTap: () => openExternal(context, AppConfig.terms),
              ),
              if (context.isArabic)
                StudioTile(
                  icon: Icons.chat_bubble_outline,
                  title: l.contact,
                  onTap: () => openExternal(
                    context,
                    AppConfig.whatsappUriFor(arabic: true),
                  ),
                )
              else ...[
                StudioTile(
                  icon: Icons.mail_outline,
                  title: l.contactEmail,
                  subtitle: AppConfig.supportEmail,
                  onTap: () => openExternal(context, AppConfig.supportEmailUri),
                ),
                StudioTile(
                  icon: Icons.chat_bubble_outline,
                  title: l.contactWhatsapp,
                  onTap: () => openExternal(
                    context,
                    AppConfig.whatsappUriFor(arabic: false),
                  ),
                ),
              ],
              StudioTile(
                icon: Icons.help_outline,
                title: l.howItWorks,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (dialog) => AlertDialog(
                    title: Text(l.welcomeTitle),
                    content: Text(l.welcomeBody),
                    actions: [
                      FilledButton(
                        onPressed: () => Navigator.of(dialog).pop(),
                        child: Text(l.welcomeStart),
                      ),
                    ],
                  ),
                ),
              ),
              StudioTile(
                icon: Icons.info_outline,
                title: l.about,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AboutPage()),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  '${l.brand} - ${l.versionLabel(AppConfig.version)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.about)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConfig.pagePadding,
            8,
            AppConfig.pagePadding,
            28,
          ),
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.brand, style: theme.textTheme.titleMedium),
                      Text(
                        l.versionLabel(AppConfig.version),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l.aboutBody, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 18),
            SectionHeader(title: l.privacy),
            Text(l.privacyBody, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 18),
            Text(
              '${AppConfig.developerName} - ${AppConfig.supportEmail}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
