import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../locale/l10n_extension.dart';

enum LegalDocument {
  privacy('privacy'),
  terms('terms');

  const LegalDocument(this.file);
  final String file;

  Uri forLanguage(String language) {
    final locale = switch (language) {
      'hy' || 'ru' || 'en' => language,
      _ => 'en',
    };
    return Uri.https(
      'ycwdiotwqirjjxzhggac.supabase.co',
      '/storage/v1/object/public/dudes-legal/v2/$file-$locale.pdf',
    );
  }
}

Future<void> openLegalDocument(
    BuildContext context, LegalDocument document) async {
  final link =
      document.forLanguage(Localizations.localeOf(context).languageCode);
  try {
    if (await launchUrl(link, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // Fall through to the same localized error for all platform failures.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.requestFailed)),
    );
  }
}
