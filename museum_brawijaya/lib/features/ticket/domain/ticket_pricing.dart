/// Kunci terjemahan jenis tiket mandiri.
const String kSelfGuidedTypeKey = 'booking_title';

/// Kunci terjemahan jenis tiket pemandu (Guide).
const String kGuideTypeKey = 'guide_title';

/// Harga (Rupiah).
///
/// TODO(integrasi): bila harga diatur dari web/admin, ambil lewat
/// `TicketRepository` (mis. `getPricing()`), lalu simpan di BookingViewModel.
class TicketPricing {
  TicketPricing._();

  static const int selfGuided = 10000; // per tiket mandiri
  static const int guideExtra = 50000; // biaya tambahan tiket pemandu

  static int selfGuidedTotal(int count) => count * selfGuided;

  /// Tiket pemandu: harga per tiket + biaya pemandu SEKALI per pesanan (sama dengan backend).
  static int guideTotal(int count) => count < 1 ? 0 : count * selfGuided + guideExtra;

  /// Total sesuai jenis tiket.
  static int totalFor(String typeKey, int count) =>
      typeKey == kGuideTypeKey ? guideTotal(count) : selfGuidedTotal(count);
}
