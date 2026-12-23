import '../../theme/showcase_theme.dart';
import 'dart:convert';
import 'package:id_doc_kit/id_doc_kit.dart';
import '../../shared/material.dart';
import '../../shared/components.dart';
import '../../shared/document_catalog.dart';
import 'onboarding_model.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.model});
  final OnboardingModel model;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: model,
    builder: (context, _) => SingleChildScrollView(
      key: const PageStorageKey('onboarding-scroll'),
      padding: const EdgeInsets.all(Design.pagePadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                eyebrow: 'Business onboarding · application example',
                title: 'A better first step\nfor your next customer.',
                description:
                    'A fictional business flow showing field validation and application-level consistency checks. No backend. No submission.',
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    key: const Key('fill-demo'),
                    onPressed: () => model.fillDemo(),
                    icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                    label: const Text('Fill fictional business'),
                  ),
                  OutlinedButton(
                    key: const Key('state-mismatch'),
                    onPressed: () => model.fillDemo(mismatch: true),
                    child: const Text('Show state mismatch'),
                  ),
                  TextButton(
                    key: const Key('reset-onboarding'),
                    onPressed: model.reset,
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Surface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Business details',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        StatusBadge(
                          '${(model.progress * 100).round()}% complete',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      label: 'Form completion',
                      value: '${(model.progress * 100).round()} percent',
                      child: LinearProgressIndicator(
                        value: model.progress,
                        borderRadius: BorderRadius.circular(8),
                        minHeight: 5,
                      ),
                    ),
                    const SizedBox(height: 26),
                    TextField(
                      key: const Key('business-name'),
                      controller: model.fields['name'],
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Business name',
                        hintText: 'Your fictional company',
                        errorText: model.visibleError('name'),
                        errorMaxLines: 3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 620 ? 2 : 1;
                        final width =
                            (constraints.maxWidth - (columns - 1) * 20) /
                            columns;
                        return Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          children: [
                            for (final entry in onboardingTypes.entries)
                              SizedBox(
                                width: width,
                                child: IdTextField(
                                  key: Key('business-${entry.key}'),
                                  controller: model.fields[entry.key],
                                  type: entry.value,
                                  autovalidateMode: AutovalidateMode.disabled,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: entry.key == 'gstin'
                                        ? 'GSTIN'
                                        : DemoDocument.forType(
                                            entry.value,
                                          ).title,
                                    errorText: model.visibleError(entry.key),
                                    errorMaxLines: 4,
                                  ),
                                ),
                              ),
                            SizedBox(
                              width: width,
                              child: DropdownButtonFormField<String>(
                                key: ValueKey(
                                  'business-state-${model.stateCode}',
                                ),
                                initialValue: model.stateCode,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: 'Business state',
                                  errorText: model.visibleError('state'),
                                  errorMaxLines: 4,
                                ),
                                items: [
                                  for (final state in demoStates.entries)
                                    DropdownMenuItem(
                                      value: state.key,
                                      child: Text(state.value),
                                    ),
                                ],
                                onChanged: model.chooseState,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'State and PAN comparisons are example-layer logic. They are not additional id_doc_kit APIs.',
                      style: TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      key: const Key('review-business'),
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        if (!model.review()) {
                          showFeedback(
                            context,
                            'Review the highlighted fields before continuing.',
                          );
                        }
                      },
                      icon: const Icon(Icons.checklist_rounded, size: 18),
                      label: const Text('Review format checks'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (model.summary != null)
                Semantics(
                  liveRegion: true,
                  child: Surface(
                    key: const Key('business-summary'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const StatusBadge(
                          'Local format checks passed',
                          valid: true,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Ready for your application’s next step',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'This summary is local and redacted. No data has been submitted and no identity has been verified.',
                        ),
                        const SizedBox(height: 16),
                        CodePanel(
                          code: const JsonEncoder.withIndent(
                            '  ',
                          ).convert(model.summary),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              const PrivacyNote(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    ),
  );
}
