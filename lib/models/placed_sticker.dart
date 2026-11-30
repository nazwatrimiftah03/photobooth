/// Stiker yang sudah ditempel di hasil foto.
/// Posisi disimpan dalam skala 0..1 supaya sama persis di layar dan di file hasil.
class PlacedSticker {
  /// Ukuran dasar emoji = 16% lebar gambar (dikali [scale]).
  static const baseFraction = 0.16;

  final int id;
  final String emoji;
  double dx; // pusat stiker, 0..1 dari lebar
  double dy; // pusat stiker, 0..1 dari tinggi
  double scale;
  double angle; // radian

  PlacedSticker(
      this.id,
      this.emoji, {
        this.dx = 0.5,
        this.dy = 0.5,
        this.scale = 1,
        this.angle = 0,
      });
}