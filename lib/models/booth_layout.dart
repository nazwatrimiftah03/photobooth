enum BoothLayout {
  strip('Strip', '🎞️', [2, 3, 4]),
  grid('Grid 2×2', '🔲', [4]),
  collage('Kolase', '🖼️', [2, 3, 4]);

  final String label;
  final String emoji;
  final List<int> counts; // jumlah foto yang boleh dipilih

  const BoothLayout(this.label, this.emoji, this.counts);
}