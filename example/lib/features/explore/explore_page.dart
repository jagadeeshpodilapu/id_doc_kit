import '../../theme/showcase_theme.dart';
import 'package:id_doc_kit/id_doc_kit.dart';
import '../../shared/material.dart';
import '../../shared/components.dart';
import '../../shared/document_catalog.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key, required this.search, required this.onTry});
  final TextEditingController search;
  final ValueChanged<IdDocumentType> onTry;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const PageStorageKey('explore-scroll'),
    padding: const EdgeInsets.all(Design.pagePadding),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeading(
              eyebrow: 'Built for your next onboarding flow',
              title: 'Less validation code.\nMore thoughtful onboarding.',
              description:
                  'Explore id_doc_kit: Indian identifier checks, reusable Flutter fields and structured results. All on device.',
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  key: const Key('get-started'),
                  onPressed: () => onTry(IdDocumentType.pan),
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('Open playground'),
                ),
                const StatusBadge('9 identifier types'),
                const StatusBadge('Local by design'),
              ],
            ),
            const SizedBox(height: 28),
            Surface(
              padding: 16,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 20,
                runSpacing: 8,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ADD TO YOUR PROJECT',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 6),
                      SelectableText(
                        'flutter pub add id_doc_kit',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const CopyButton(
                    text: 'flutter pub add id_doc_kit',
                    label: 'Copy command',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Find your building block',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Try a fictional sample, inspect a result, then copy the integration code.',
            ),
            const SizedBox(height: 18),
            TextField(
              key: const Key('document-search'),
              controller: search,
              decoration: const InputDecoration(
                labelText: 'Search identifiers',
                hintText: 'Search PAN, email, identity…',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),
            AnimatedBuilder(
              animation: search,
              builder: (context, _) {
                final query = search.text.trim().toLowerCase();
                final filtered = documents
                    .where(
                      (d) => '${d.title} ${d.category} ${d.capability}'
                          .toLowerCase()
                          .contains(query),
                    )
                    .toList();
                if (filtered.isEmpty) {
                  return const Surface(
                    child: Text(
                      'No matching identifier. Try a different name or category.',
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final category in [
                      'Identity',
                      'Business & tax',
                      'Contact',
                    ])
                      if (filtered.any((d) => d.category == category)) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 12),
                          child: Text(
                            category,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 860
                                ? 3
                                : constraints.maxWidth >= 500
                                ? 2
                                : 1;
                            final width =
                                (constraints.maxWidth - (columns - 1) * 16) /
                                columns;
                            return Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              children: [
                                for (final doc in filtered.where(
                                  (d) => d.category == category,
                                ))
                                  SizedBox(
                                    width: width,
                                    child: _DocumentCard(
                                      document: doc,
                                      onTry: () => onTry(doc.type),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                      ],
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Surface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'One package. Three ways to integrate.',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  const Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      StatusBadge('IdValidator · typed results'),
                      StatusBadge('IdTextField · formatted input'),
                      StatusBadge('IdField · custom UI'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Auto-detection currently covers Aadhaar, PAN, GSTIN and driving license. Select other identifiers explicitly.',
                  ),
                  const SizedBox(height: 18),
                  const PrivacyNote(),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
  );
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.document, required this.onTry});
  final DemoDocument document;
  final VoidCallback onTry;
  @override
  Widget build(BuildContext context) => Surface(
    padding: 20,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            document.icon,
            color: Theme.of(context).colorScheme.primary,
            size: 24,
          ),
        ),
        const SizedBox(height: 18),
        Text(document.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(document.capability, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 12),
        TextButton.icon(
          key: Key('try-${document.type.name}'),
          onPressed: onTry,
          icon: const Icon(Icons.arrow_forward, size: 16),
          label: Text('Try ${document.title}'),
        ),
      ],
    ),
  );
}
