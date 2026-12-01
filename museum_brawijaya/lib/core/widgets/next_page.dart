import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Placeholder untuk halaman lanjutan (Login / langkah Sign Up berikutnya).
class NextPage extends ConsumerWidget {
  const NextPage({super.key, this.name});
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (name != null) ...[
              Text(name!, style: AppTextStyles.title().copyWith(fontSize: 22)),
              const SizedBox(height: 8),
            ],
            Text(lc.t('coming_soon'), style: AppTextStyles.body(size: 16, color: Colors.black)),
          ],
        ),
      ),
    );
  }
}
