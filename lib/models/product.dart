class Product {
  final int id;
  final String name;
  final String imagePath;
  final int score;
  final bool canBeForbidden;
  final int unlockLevel;

  // Free Mode'da kaç tamamlanmış siparişten sonra açılacağı.
  final int freeUnlockOrder;

  const Product({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.score,
    this.canBeForbidden = true,
    required this.unlockLevel,
    this.freeUnlockOrder = 0,
  });
}
