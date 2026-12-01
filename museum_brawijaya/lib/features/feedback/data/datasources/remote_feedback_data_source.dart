import 'dart:convert';

import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/feedback/data/datasources/feedback_data_source.dart';
import 'package:museum_brawijaya/features/feedback/data/models/feedback_entry_dto.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';

/// Ulasan lewat backend (`/api/mobile/feedback`). Ulasan masuk ke menu Feed Back di web admin,
/// dan balasan admin muncul di aplikasi ini.
class RemoteFeedbackDataSource implements FeedbackDataSource {
  RemoteFeedbackDataSource(this._api);
  final ApiClient _api;

  @override
  Future<bool> hasSubmittedToday(String userId) async {
    final res = await _api.get('/api/mobile/feedback/today');
    return res['sent'] == true;
  }

  @override
  Future<void> submit({required String userId, required String review, List<String> photoPaths = const []}) async {
    // userId diambil server dari token akun, bukan dari aplikasi.
    await _api.postMultipart(
      '/api/mobile/feedback',
      fields: {'review': review},
      fileField: 'foto', // nama field yang dibaca backend (boleh diulang sampai 3 kali)
      filePaths: photoPaths,
    );
  }

  @override
  Future<void> update({
    required String userId,
    required String feedbackId,
    required String review,
    required List<String> keepPhotos,
    List<String> newPhotoPaths = const [],
  }) async {
    await _api.postMultipart(
      '/api/mobile/feedback/$feedbackId',
      method: 'PUT',
      fields: {'review': review, 'keep': jsonEncode(keepPhotos)},
      fileField: 'foto',
      filePaths: newPhotoPaths,
    );
  }

  @override
  Future<List<FeedbackEntry>> getMyFeedback(String userId) async {
    final res = await _api.get('/api/mobile/feedback');
    return (res['feedbacks'] as List<dynamic>)
        .map((e) => feedbackEntryFromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}
