import '../shared/material.dart';
import '../shared/components.dart';
import '../theme/showcase_theme.dart';
import '../features/explore/explore_page.dart';
import '../features/playground/playground_model.dart';
import '../features/playground/playground_page.dart';
import '../features/onboarding/onboarding_model.dart';
import '../features/onboarding/onboarding_page.dart';
import 'package:id_doc_kit/id_doc_kit.dart';

class IdDocKitExampleApp extends StatefulWidget {
  const IdDocKitExampleApp({
    super.key,
    this.initialThemeMode = ThemeMode.light,
  });
  final ThemeMode initialThemeMode;
  @override
  State<IdDocKitExampleApp> createState() => _IdDocKitExampleAppState();
}

class _IdDocKitExampleAppState extends State<IdDocKitExampleApp> {
  late ThemeMode _theme = widget.initialThemeMode;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'id_doc_kit · Developer playground',
    debugShowCheckedModeBanner: false,
    theme: Design.theme(Brightness.light),
    darkTheme: Design.theme(Brightness.dark),
    themeMode: _theme,
    home: ShowcaseShell(
      onToggleTheme: () => setState(
        () => _theme = _theme == ThemeMode.dark
            ? ThemeMode.light
            : ThemeMode.dark,
      ),
    ),
  );
}

class ShowcaseShell extends StatefulWidget {
  const ShowcaseShell({super.key, required this.onToggleTheme});
  final VoidCallback onToggleTheme;
  @override
  State<ShowcaseShell> createState() => _ShowcaseShellState();
}

class _ShowcaseShellState extends State<ShowcaseShell> {
  int _page = 0;
  final _search = TextEditingController();
  final _playground = PlaygroundModel();
  final _onboarding = OnboardingModel();
  static const labels = ['Explore', 'Playground', 'Onboarding'];
  static const icons = [
    Icons.grid_view_rounded,
    Icons.terminal_rounded,
    Icons.business_center_outlined,
  ];
  void _try(IdDocumentType type) {
    _playground.select(type);
    setState(() => _page = 1);
  }

  @override
  void dispose() {
    _search.dispose();
    _playground.dispose();
    _onboarding.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final mobile = constraints.maxWidth < Design.mobile;
      final desktop = constraints.maxWidth >= Design.desktop;
      final pages = IndexedStack(
        index: _page,
        children: [
          ExplorePage(search: _search, onTry: _try),
          PlaygroundPage(model: _playground),
          OnboardingPage(model: _onboarding),
        ],
      );
      return Scaffold(
        bottomNavigationBar: mobile
            ? NavigationBar(
                selectedIndex: _page,
                onDestinationSelected: (i) => setState(() => _page = i),
                destinations: [
                  for (var i = 0; i < labels.length; i++)
                    NavigationDestination(
                      icon: Icon(icons[i]),
                      label: labels[i],
                    ),
                ],
              )
            : null,
        body: SafeArea(
          child: Row(
            children: [
              if (!mobile)
                desktop
                    ? _sidebar(context)
                    : NavigationRail(
                        selectedIndex: _page,
                        onDestinationSelected: (i) => setState(() => _page = i),
                        labelType: NavigationRailLabelType.all,
                        leading: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: _BrandMark(),
                        ),
                        destinations: [
                          for (var i = 0; i < labels.length; i++)
                            NavigationRailDestination(
                              icon: Icon(icons[i]),
                              label: Text(labels[i]),
                            ),
                        ],
                      ),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 72,
                      padding: EdgeInsets.symmetric(
                        horizontal: mobile ? 16 : 24,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        border: Border(
                          bottom: BorderSide(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (!desktop)
                            const Text(
                              'id_doc_kit',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            )
                          else
                            Text(
                              labels[_page],
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          const Spacer(),
                          if (desktop) ...[
                            const StatusBadge('Flutter SDK showcase'),
                            const SizedBox(width: 16),
                            const ResourceLink(
                              label: 'GitHub',
                              url:
                                  'https://github.com/jagadeeshpodilapu/id_doc_kit',
                            ),
                          ],
                          IconButton(
                            key: const Key('theme-toggle'),
                            tooltip:
                                Theme.of(context).brightness == Brightness.dark
                                ? 'Use light theme'
                                : 'Use dark theme',
                            onPressed: widget.onToggleTheme,
                            icon: Icon(
                              Theme.of(context).brightness == Brightness.dark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                            ),
                          ),
                          if (!desktop)
                            PopupMenuButton<String>(
                              tooltip: 'Resources',
                              icon: const Icon(Icons.more_horiz),
                              onSelected: (value) {
                                showDialog<void>(
                                  context: context,
                                  builder: (context) => const AlertDialog(
                                    title: Text('Developer resources'),
                                    content: Wrap(
                                      children: [
                                        ResourceLink(
                                          label: 'GitHub',
                                          url:
                                              'https://github.com/jagadeeshpodilapu/id_doc_kit',
                                        ),
                                        ResourceLink(
                                          label: 'pub.dev',
                                          url:
                                              'https://pub.dev/packages/id_doc_kit',
                                        ),
                                        ResourceLink(
                                          label: 'Documentation',
                                          url:
                                              'https://pub.dev/documentation/id_doc_kit/latest/',
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'resources',
                                  child: Text('Open developer resources'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    Expanded(child: pages),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _sidebar(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    child: Container(
      width: 224,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Row(
              children: [
                _BrandMark(),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'id_doc_kit',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.7,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              child: ListTile(
                key: Key('nav-${labels[i].toLowerCase()}'),
                selected: _page == i,
                selectedTileColor: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: .08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                leading: Icon(icons[i], size: 20),
                title: Text(
                  labels[i],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => setState(() => _page = i),
              ),
            ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Surface(
              padding: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.privacy_tip_outlined, size: 20),
                  SizedBox(height: 10),
                  Text(
                    'Your inputs stay here.',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'In memory. No backend. No identity verification.',
                    style: TextStyle(fontSize: 11, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          const ResourceLink(
            label: 'API documentation',
            url: 'https://pub.dev/documentation/id_doc_kit/latest/',
          ),
          const ResourceLink(
            label: 'View on pub.dev',
            url: 'https://pub.dev/packages/id_doc_kit',
          ),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();
  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      color: Design.indigo,
      borderRadius: BorderRadius.circular(10),
    ),
    child: const Icon(Icons.data_object_rounded, color: Colors.white, size: 20),
  );
}
