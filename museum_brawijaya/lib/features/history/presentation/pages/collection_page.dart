import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/l10n/revisi_strings.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/widgets/blur_notice.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/collection_view_model.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/saved_items_view_model.dart';
import 'package:museum_brawijaya/features/history/presentation/widgets/history_widgets.dart';

/// "Koleksi Tersimpan": benda yang disimpan dari Lihat Histori. Tampilan dan alurnya sama dengan
/// Lihat Histori (tanpa tombol di kanan pencarian). Bila ikon simpan ditekan lagi, ikonnya kosong
/// + pop up "Simpan Telah Dihapus", tetapi barisnya baru hilang saat halaman dibuka lagi.
class CollectionPage extends ConsumerStatefulWidget {
  const CollectionPage({super.key});

  @override
  ConsumerState<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends ConsumerState<CollectionPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  CollectionViewModel get _vm => ref.read(collectionViewModelProvider.notifier);

  Future<void> _toggleSaved(HistoryItem item) async {
    final nowSaved = await ref.read(savedItemsViewModelProvider.notifier).toggle(item.id);
    if (!mounted) return;
    unawaited(showBlurNotice(context, ref.read(languageProvider).t(nowSaved ? 'hist_saved' : 'hist_removed')));
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final vm = ref.watch(collectionViewModelProvider);
    final saved = ref.watch(savedItemsViewModelProvider).ids;

    return HistoryBrowseView(
      lc: lc,
      title: lc.t('hist_saved_title'),
      searchHint: lc.t('hist_search_saved_hint'),
      controller: _searchCtrl,
      state: vm,
      savedIds: saved,
      onBack: () => context.pop(),
      onSearch: _vm.setQuery,
      onCategory: (c) {
        FocusScope.of(context).unfocus();
        _vm.setCategory(c);
      },
      onPage: (p) {
        FocusScope.of(context).unfocus();
        _vm.goToPage(p);
      },
      onSave: _toggleSaved,
      onRefresh: _vm.refresh,
      dark: true, // latar hitam, beda dari Lihat Sejarah
      emptyTitle: rv2(lc, 'rv2_col_title'),
      emptySub: rv2(lc, 'rv2_col_sub'),
      emptyButtonLabel: rv2(lc, 'rv2_col_btn'),
      onEmptyButton: () => context.go(AppRoutes.history), // ke halaman Lihat Sejarah
      onOpen: (item) => context.push(AppRoutes.collectionDetail, extra: item),
    );
  }
}
