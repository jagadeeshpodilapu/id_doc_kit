import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/showcase_theme.dart';
import 'material.dart';

class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.padding = Design.cardPadding,
  });
  final Widget child;
  final double padding;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Design.radius),
      side: BorderSide(
        color: Theme.of(
          context,
        ).colorScheme.outlineVariant.withValues(alpha: .65),
      ),
    ),
    child: Padding(padding: EdgeInsets.all(padding), child: child),
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
  });
  final String eyebrow, title, description;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow.toUpperCase(),
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontSize: 11,
          letterSpacing: 1.8,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 12),
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.headlineLarge),
      ),
      const SizedBox(height: 12),
      Text(description, style: Theme.of(context).textTheme.bodyLarge),
    ],
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.valid});
  final String label;
  final bool? valid;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = valid == null
        ? Theme.of(context).colorScheme.primary
        : valid!
        ? (dark ? const Color(0xFF5EEAD4) : Design.teal)
        : Theme.of(context).colorScheme.error;
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              valid == null
                  ? Icons.code_rounded
                  : valid!
                  ? Icons.check_circle_outline
                  : Icons.error_outline,
              color: color,
              size: 15,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrivacyNote extends StatelessWidget {
  const PrivacyNote({super.key});
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        Icons.shield_outlined,
        size: 18,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(width: 10),
      const Expanded(
        child: Text(
          'Local format checks only. No identity verification. Inputs stay in memory; use fictional data.',
          style: TextStyle(fontSize: 12, height: 1.6),
        ),
      ),
    ],
  );
}

void showFeedback(BuildContext context, String text) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class CopyButton extends StatelessWidget {
  const CopyButton({super.key, required this.text, this.label = 'Copy'});
  final String text, label;
  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () async {
      try {
        await Clipboard.setData(ClipboardData(text: text));
        if (context.mounted) showFeedback(context, 'Copied to clipboard');
      } catch (_) {
        if (context.mounted) {
          showFeedback(
            context,
            'Clipboard unavailable. Select and copy the code instead.',
          );
        }
      }
    },
    icon: const Icon(Icons.copy_outlined, size: 16),
    label: Text(label),
  );
}

class ResourceLink extends StatelessWidget {
  const ResourceLink({super.key, required this.label, required this.url});
  final String label, url;
  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () async {
      try {
        final opened = await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        );
        if (!opened && context.mounted) {
          showFeedback(context, 'Could not open link. Visit $url');
        }
      } catch (_) {
        if (context.mounted) {
          showFeedback(context, 'Could not open link. Visit $url');
        }
      }
    },
    icon: const Icon(Icons.north_east, size: 14),
    label: Text(label),
  );
}

class CodePanel extends StatelessWidget {
  const CodePanel({super.key, required this.code});
  final String code;
  @override
  Widget build(BuildContext context) {
    final pattern = RegExp(
      r"//[^\n]*|'[^']*'|\b(import|final|const|if|true|false)\b",
    );
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in pattern.allMatches(code)) {
      spans.add(TextSpan(text: code.substring(cursor, match.start)));
      final token = match.group(0)!;
      spans.add(
        TextSpan(
          text: token,
          style: TextStyle(
            color: token.startsWith('//')
                ? const Color(0xFF9AA8C5)
                : token.startsWith("'")
                ? const Color(0xFF7DD3C7)
                : const Color(0xFFC4B5FD),
          ),
        ),
      );
      cursor = match.end;
    }
    spans.add(TextSpan(text: code.substring(cursor)));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('code-horizontal-scroll'),
        scrollDirection: Axis.horizontal,
        child: SelectableText.rich(
          TextSpan(children: spans),
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            height: 1.8,
            color: Color(0xFFE2E8F0),
          ),
        ),
      ),
    );
  }
}
