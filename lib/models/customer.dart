class Customer {
  final int id;
  final String name;

  // Idle animasyon kareleri
  final List<String> idleFrames;

  // İleride animasyonlarda kullanılacak
  final Duration enterDuration;
  final Duration exitDuration;

  // Müşteri zorluğu için altyapı
  final int patience;

  const Customer({
    required this.id,
    required this.name,
    required this.idleFrames,
    this.enterDuration = const Duration(milliseconds: 500),
    this.exitDuration = const Duration(milliseconds: 500),
    this.patience = 100,
  });
}
