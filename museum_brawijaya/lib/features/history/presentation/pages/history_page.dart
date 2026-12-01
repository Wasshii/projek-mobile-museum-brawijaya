import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/widgets/blur_notice.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/history_list_view_model.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/saved_items_view_model.dart';
import 'package:museum_brawijaya/features/history/presentation/widgets/history_widgets.dart';

/// "Lihat Histori": benda sejarah dari menu Koleksi Sejarah (web admin).
/// Pencarian nama + tombol kategori digabung (AND), 10 benda per halaman.
/// Ikon di kanan pencarian membuka Koleksi Tersimpan (titik merah bila ada simpanan baru).
class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  HistoryListViewModel get _vm => ref.read(historyListViewModelProvider.notifier);

  /// Simpan / hapus (lewat ViewModel -> repository), lalu pop up blur + centang 3 detik.
  Future<void> _toggleSaved(HistoryItem item) async {
    final nowSaved = await ref.read(savedItemsViewModelProvider.notifier).toggle(item.id);
    if (!mounted) return;
    unawaited(showBlurNotice(context, ref.read(languageProvider).t(nowSaved ? 'hist_saved' : 'hist_removed')));
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final vm = ref.watch(historyListViewModelProvider);
    final saved = ref.watch(savedItemsViewModelProvider);

    return HistoryBrowseView(
      lc: lc,
      title: lc.t('feat_history'),
      searchHint: lc.t('hist_search_hint'),
      controller: _searchCtrl,
      state: vm,
      savedIds: saved.ids,
      onBack: () => context.pop(), // kembali ke dashboard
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
      // push: tombol kembali dari detail / Koleksi Tersimpan membawa pengguna ke halaman ini lagi
      onOpen: (item) => context.push(AppRoutes.historyDetail, extra: item),
      trailing: SavedCollectionButton(showDot: saved.showDot, onTap: () => context.push(AppRoutes.collection)),
    );
  }
}
