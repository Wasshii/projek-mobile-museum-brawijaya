import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';

/// DTO benda sejarah: bentuk data seperti dari backend (`GET /api/mobile/collections`).
/// Data diisi admin di menu Koleksi Sejarah (web).
class HistoryItemDto {
  const HistoryItemDto({
    required this.id,
    required this.name,
    required this.category,
    required this.year,
    required this.image,
    this.story = '',
    this.identity = '',
  });

  final String id;
  final String name;
  final String category; // teks kategori, mis. "Mata Uang" (atau nama enum, mis. "vehicle")
  final int? year;
  final String image;
  final String story;
  final String identity;

  factory HistoryItemDto.fromJson(Map<String, dynamic> json) => HistoryItemDto(
        id: '${json['id']}',
        name: json['name'] as String,
        category: json['category'] as String,
        year: (json['year'] as num?)?.toInt(),
        image: json['image'] as String? ?? '',
        story: json['story'] as String? ?? '',
        identity: json['identity'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'year': year,
        'image': image,
        'story': story,
        'identity': identity,
      };

  HistoryItem toEntity() => HistoryItem(
        id: id,
        name: name,
        category: HistoryCategory.parse(category),
        categoryLabel: category,
        year: year,
        image: image,
        story: story,
        identity: identity,
      );
}
