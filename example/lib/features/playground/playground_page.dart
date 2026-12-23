import '../../theme/showcase_theme.dart';
import 'dart:convert';
import 'package:id_doc_kit/id_doc_kit.dart';
import '../../shared/material.dart';
import '../../shared/components.dart';
import '../../shared/document_catalog.dart';
import '../../shared/privacy.dart';
import 'playground_model.dart';

class PlaygroundPage extends StatelessWidget {
  const PlaygroundPage({super.key, required this.model});
  final PlaygroundModel model;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: model,
    builder: (context, _) => SingleChildScrollView(
      key: const PageStorageKey('playground-scroll'),
      padding: const EdgeInsets.all(Design.pagePadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                eyebrow: 'Interactive playground',
                title: 'See the result.\nShip the integration.',
                description:
                    'Test a fictional identifier against the real package. Nothing is stored or submitted.',
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final input = _InputPanel(model: model);
                  final output = Column(
                    children: [
                      _ResultPanel(model: model),
                      const SizedBox(height: 20),
                      Surface(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 16,
                              children: [
                                Text(
                                  'Integrate in Dart',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                CopyButton(
                                  key: const Key('copy-code'),
                                  text: model.code,
                                  label: 'Copy code',
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            CodePanel(code: model.code),
                            const SizedBox(height: 12),
                            const Text(
                              'Code always uses placeholders, never your entered identifier.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                  if (constraints.maxWidth < 800) {
                    return Column(
                      children: [input, const SizedBox(height: 20), output],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: input),
                      const SizedBox(width: 20),
                      Expanded(child: output),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              const PrivacyNote(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    ),
  );
}

class _InputPanel extends StatelessWidget {
  const _InputPanel({required this.model});
  final PlaygroundModel model;
  @override
  Widget build(BuildContext context) => Surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Try an identifier',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        const Text('Synthetic examples. Actual validation.'),
        const SizedBox(height: 24),
        DropdownButtonFormField<IdDocumentType>(
          key: ValueKey('selector-${model.type.name}'),
          initialValue: model.type,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Document type'),
          items: [
            for (final d in documents)
              DropdownMenuItem(value: d.type, child: Text(d.title)),
          ],
          onChanged: (value) {
            if (value != null) model.select(value);
          },
        ),
        const SizedBox(height: 12),
        SwitchListTile.adaptive(
          key: const Key('auto-detect-toggle'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Auto-detect type'),
          subtitle: const Text(
            'Aadhaar, PAN, GSTIN or DL',
            style: TextStyle(fontSize: 12),
          ),
          value: model.automatic,
          onChanged: model.setAutomatic,
        ),
        const SizedBox(height: 12),
        if (model.formatting && !model.automatic)
          IdTextField(
            key: ValueKey('formatted-${model.type.name}'),
            type: model.type,
            controller: model.controller,
            autovalidateMode: AutovalidateMode.disabled,
            decoration: InputDecoration(
              labelText: DemoDocument.forType(model.type).title,
              helperText: 'Package widget: IdTextField',
              helperMaxLines: 2,
            ),
          )
        else
          TextField(
            key: const Key('playground-input'),
            controller: model.controller,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: 254,
            decoration: InputDecoration(
              labelText: model.automatic
                  ? 'Identifier to detect'
                  : DemoDocument.forType(model.type).title,
              hintText: 'Enter fictional data',
              counterText: '',
              helperText: 'Live checks update as you type',
              helperMaxLines: 2,
            ),
            onSubmitted: (_) => model.validate(),
          ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              key: const Key('valid-sample'),
              onPressed: () => model.loadSample(valid: true),
              child: const Text('Valid sample'),
            ),
            OutlinedButton(
              key: const Key('invalid-sample'),
              onPressed: () => model.loadSample(valid: false),
              child: const Text('Invalid sample'),
            ),
            TextButton(
              key: const Key('clear-input'),
              onPressed: model.clear,
              child: const Text('Clear'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('validate-input'),
            onPressed: () {
              model.validate();
              if (model.controller.text.trim().isEmpty) {
                showFeedback(
                  context,
                  'Enter an identifier or load a sample first.',
                );
              }
            },
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: const Text('Validate format'),
          ),
        ),
        const SizedBox(height: 16),
        const Divider(),
        SwitchListTile.adaptive(
          key: const Key('formatter-toggle'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Try the Flutter field'),
          subtitle: const Text(
            'IdTextField + built-in formatter',
            style: TextStyle(fontSize: 12),
          ),
          value: model.formatting,
          onChanged: model.automatic ? null : model.setFormatting,
        ),
        const Text(
          'Formatters clean input. Turn this off to inspect exactly what you entered.',
          style: TextStyle(fontSize: 12),
        ),
      ],
    ),
  );
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({required this.model});
  final PlaygroundModel model;
  @override
  Widget build(BuildContext context) {
    final result = model.result;
    final unknown = result?.errorCode == 'UNKNOWN_TYPE';
    return Semantics(
      liveRegion: true,
      child: Surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Validation result',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                StatusBadge(
                  result == null
                      ? 'Ready to test'
                      : result.isValid
                      ? 'Valid format'
                      : 'Invalid format',
                  valid: result?.isValid,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (model.failure != null)
              Text(
                model.failure!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              )
            else if (result == null) ...[
              Icon(
                Icons.data_object,
                size: 36,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              const Text('Your result will appear here.'),
              const SizedBox(height: 6),
              const Text(
                'Load a sample to see structured output in seconds.',
                style: TextStyle(fontSize: 12),
              ),
            ] else ...[
              _Detail(
                'Document',
                unknown
                    ? 'Not detected'
                    : DemoDocument.forType(result.type).title,
              ),
              _Detail('Normalized value', maskValue(result.normalizedValue)),
              _Detail(
                'Structural confidence',
                '${(result.confidence * 100).round()}%',
              ),
              if (!result.isValid)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    safeError(result),
                    key: const Key('result-error'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (result.metadata?['isFallback'] == true)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Permissive DL fallback. Additional checks are needed.',
                  ),
                ),
              for (final entry in safeMetadata(result).entries)
                _Detail(entry.key, '${entry.value}'),
              const Divider(height: 28),
              const Text(
                'Structure only. Not proof of identity or document authenticity.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 8),
              ExpansionTile(
                key: const PageStorageKey<String>('json-preview'),
                tilePadding: EdgeInsets.zero,
                title: const Text(
                  'Sanitized JSON',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                children: [
                  CodePanel(
                    code: const JsonEncoder.withIndent(
                      '  ',
                    ).convert(sanitizedResult(result)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        Text('$label:', style: const TextStyle(fontSize: 12)),
        SelectableText(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}
