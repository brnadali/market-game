import 'dart:async';
import 'dart:math';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/data/cosmetic_repository.dart';
import '../core/data/customer_repository.dart';
import '../core/data/level_repository.dart';
import '../core/data/product_repository.dart';
import '../core/l10n/strings.dart';
import '../models/buff.dart';
import '../models/cosmetic.dart';
import '../models/currency_reward.dart';
import '../models/customer.dart';
import '../models/game_mode.dart';
import '../models/level_data.dart';
import '../models/order_item.dart';
import '../models/product.dart';
import '../models/progression.dart';
import '../services/audio_service.dart';
import '../services/high_score_service.dart';
import '../services/level_progress_service.dart';
import '../services/meta_service.dart';
import '../services/money_service.dart';
import '../services/settings_service.dart';
import '../services/shop_service.dart';
import '../services/token_service.dart';

/// Bir ürüne dokunmanın sonucu.
enum TapResult { correct, wrong, blocked, ignored }

/// Oyun sırasında ekranda kısa süre gösterilen olaylar.
enum GameEvent { customerLeft, shieldUsed, vipArrived, rushHour }

class GameController extends ChangeNotifier {
  // ============================================================
  // CONSTANTS
  // ============================================================

  static const int freeModeTime = 60;
  static const int challengeModeTime = 45;
  static const int patiencePenalty = 3;
  static const int rushDuration = 8;
  static const double rushSpeedFactor = 0.7;
  static const double vipPatienceFactor = 0.75;
  static const double challengeVipChance = 0.15;

  // ============================================================
  // GAME MODE
  // ============================================================

  GameMode currentMode = GameMode.level;

  GameMode get gameMode => currentMode;

  bool get isLevelMode => currentMode == GameMode.level;
  bool get isFreeMode => currentMode == GameMode.free;
  bool get isChallengeMode => currentMode == GameMode.challenge;

  // ============================================================
  // GAME STATE
  // ============================================================

  int score = 0;
  int timeLeft = 0;

  // Bu turun toplam süresi (ek süre güçlendiricisi dahil).
  int roundTime = 0;

  int currentLevel = 1;

  bool isPlaying = false;
  bool isPaused = false;

  bool levelCompleted = false;
  bool gameOver = false;

  // ============================================================
  // SESSION (tur başına)
  // ============================================================

  // Son dokunuşun skor değişimi (+3, -2 ...).
  int lastScoreDelta = 0;

  // Her yeni siparişte artar; müşteri geçiş animasyonu için anahtar.
  int orderSerial = 0;

  // Bu turda tamamlanan / kaçırılan sipariş.
  int sessionOrders = 0;
  int customersLost = 0;

  bool isNewHighScore = false;

  // Son tamamlanan levelin ödülleri ve yıldızı.
  int lastLevelMoney = 0;
  int lastLevelTokens = 0;
  bool lastLevelFirstClear = false;
  int lastLevelStars = 0;

  // Bu levelle yeni açılanlar (level bitti ekranında gösterilir).
  List<Unlockable> lastUnlocks = [];
  Chapter? lastNewChapter;

  // Kısa süreli ekran bildirimi (müşteri gitti, kalkan korudu).
  GameEvent? lastEvent;
  int eventSerial = 0;

  // ============================================================
  // HIGH SCORES (mod başına)
  // ============================================================

  Map<GameMode, int> highScores = {for (final m in GameMode.values) m: 0};

  int get highScore => highScores[currentMode] ?? 0;

  // ============================================================
  // CURRENCY
  // ============================================================
  // Para (money): kozmetikler.
  // Token: güçlendiriciler.

  int money = 0;
  int tokens = 0;

  // ============================================================
  // LEVEL MODE
  // ============================================================

  int highestUnlockedLevel = 1;

  // Level başına en iyi yıldız (0-3).
  Map<int, int> levelStars = {};

  int get totalStars => levelStars.values.fold(0, (a, b) => a + b);

  bool get isLastLevel => currentLevel >= LevelRepository.levels.length;

  int? get targetScore =>
      currentMode == GameMode.level ? levelData.targetScore : null;

  int get totalTime => roundTime;

  // ============================================================
  // FREE MODE
  // ============================================================

  int completedOrders = 0;

  // ============================================================
  // COMBO
  // ============================================================

  int combo = 0;
  int maxCombo = 0;

  // Combo yalnızca Level 3+ için aktif.
  bool get comboEnabled => currentMode == GameMode.level && currentLevel >= 3;

  // ============================================================
  // PATIENCE (Level 11+)
  // ============================================================

  /// 1.0 = dolu, 0.0 = müşteri gidiyor. Saniyede 10 kez güncellenir;
  /// tüm ekranı yeniden çizmemek için ayrı bir notifier.
  final ValueNotifier<double> patience = ValueNotifier(1);

  double _patienceTotal = 0;
  double _patienceLeft = 0;

  bool get patienceEnabled =>
      currentMode == GameMode.level && levelData.hasPatience;

  // ============================================================
  // VIP MÜŞTERİ (Level 13+) / YOĞUN SAAT (Level 16+)
  // ============================================================

  bool customerIsVip = false;

  // Yoğun saatin kalan saniyesi (0 = yok).
  int rushLeft = 0;
  List<int> _rushStarts = [];

  bool get isRush => rushLeft > 0;

  /// VIP ve yoğun saat birer kat ekler (en fazla x3).
  int get scoreMultiplier => 1 + (customerIsVip ? 1 : 0) + (isRush ? 1 : 0);

  double get _vipChance {
    switch (currentMode) {
      case GameMode.level:
        return levelData.vipChance;
      case GameMode.challenge:
        return isUnlocked(Unlockable.vip) ? challengeVipChance : 0;
      case GameMode.free:
        return 0;
    }
  }

  // ============================================================
  // İLERLEME: GÖREV, GİRİŞ, BAŞARIM, SANDIK
  // ============================================================

  /// Kayıtlar yüklendi mi (menüdeki günlük ödül penceresi için).
  bool loaded = false;

  /// Günlük ödül penceresi bu oturumda gösterildi mi?
  bool loginPopupShown = false;

  /// Testlerde tarihi sabitlemek için.
  DateTime Function() clock = DateTime.now;

  Map<StatKey, int> _stats = {for (final k in MetaService.storedStats) k: 0};
  Set<String> claimedAchievements = {};
  Set<int> claimedChests = {};
  DailyState daily = DailyState(day: null, ids: [], progress: [], claimed: {});
  String? loginLast;
  int loginStreak = 0;

  // ============================================================
  // BUFFS (Token ile alınır)
  // ============================================================

  Map<BuffType, int> buffCounts = {for (final b in BuffType.values) b: 0};

  // Sonraki tur için seçilenler.
  final Set<BuffType> selectedBuffs = {};

  // Bu turda aktif olanlar.
  final Set<BuffType> activeBuffs = {};

  // Kalkan bu turda hâlâ kullanılabilir mi?
  bool shieldReady = false;

  // ============================================================
  // COSMETICS (Para ile alınır)
  // ============================================================

  Set<String> ownedShelves = {'oak'};
  Set<String> ownedFloors = {'cream'};
  String equippedShelf = 'oak';
  String equippedFloor = 'cream';

  ShelfSkin get shelfSkin => CosmeticRepository.shelfById(equippedShelf);
  FloorSkin get floorSkin => CosmeticRepository.floorById(equippedFloor);

  // ============================================================
  // SETTINGS
  // ============================================================

  bool hapticsEnabled = true;
  bool soundEnabled = true;
  bool musicEnabled = true;

  AppLanguage language = PlatformDispatcher.instance.locale.languageCode == 'tr'
      ? AppLanguage.tr
      : AppLanguage.en;

  // ============================================================
  // DATA
  // ============================================================

  late LevelData levelData = LevelRepository.levels.first;

  Customer? currentCustomer;

  List<OrderItem> currentOrder = [];

  List<Product> visibleProducts = [];

  Product? forbiddenProduct;

  Product? wrongProduct;

  Product? correctProduct;

  // ============================================================
  // TIMERS
  // ============================================================

  Timer? gameTimer;
  Timer? productTimer;
  Timer? patienceTimer;

  Timer? wrongProductTimer;
  Timer? correctProductTimer;

  final Random _random = Random();

  final AudioService _audio = AudioService.instance;

  // ============================================================
  // CONSTRUCTOR / LOAD
  // ============================================================

  GameController() {
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    highScores = await HighScoreService.getAllHighScores();
    completedOrders = await HighScoreService.getFreeModeCompletedOrders();
    highestUnlockedLevel = await LevelProgressService.getHighestUnlockedLevel();
    levelStars = await LevelProgressService.getAllStars(
      LevelRepository.levels.length,
    );

    money = await MoneyService.getMoney();
    tokens = await TokenService.getTokens();

    buffCounts = await ShopService.getBuffCounts();
    ownedShelves = await ShopService.getOwnedShelves();
    ownedFloors = await ShopService.getOwnedFloors();
    equippedShelf = await ShopService.getEquippedShelf();
    equippedFloor = await ShopService.getEquippedFloor();

    hapticsEnabled = await SettingsService.getHapticsEnabled();
    soundEnabled = await SettingsService.getSoundEnabled();
    musicEnabled = await SettingsService.getMusicEnabled();
    final lang = await SettingsService.getLanguage();
    if (lang != null) {
      language = lang == 'en' ? AppLanguage.en : AppLanguage.tr;
    }

    await _audio.setSoundEnabled(soundEnabled);
    await _audio.setMusicEnabled(musicEnabled);

    highestUnlockedLevel = highestUnlockedLevel.clamp(
      1,
      LevelRepository.levels.length,
    );

    _stats = await MetaService.getStats();
    claimedAchievements = await MetaService.getClaimedAchievements();
    claimedChests = await MetaService.getClaimedChests();
    daily = await MetaService.getDaily();
    final (last, streak) = await MetaService.getLogin();
    loginLast = last;
    loginStreak = streak;
    refreshDay();

    selectedBuffs.removeWhere(
      (b) => (buffCounts[b] ?? 0) <= 0 || !buffUnlocked(b),
    );

    loaded = true;
    notifyListeners();
  }

  // ============================================================
  // CURRENCY
  // ============================================================

  Future<void> addMoney(int amount) async {
    if (amount <= 0) return;
    money = await MoneyService.addMoney(amount);
    notifyListeners();
  }

  Future<void> addTokens(int amount) async {
    if (amount <= 0) return;
    tokens = await TokenService.addTokens(amount);
    notifyListeners();
  }

  Future<bool> spendMoney(int amount) async {
    if (amount <= 0) return true;
    final success = await MoneyService.spendMoney(amount);
    if (!success) return false;
    money = await MoneyService.getMoney();
    notifyListeners();
    return true;
  }

  Future<bool> spendTokens(int amount) async {
    if (amount <= 0) return true;
    final success = await TokenService.spendTokens(amount);
    if (!success) return false;
    tokens = await TokenService.getTokens();
    notifyListeners();
    return true;
  }

  // ============================================================
  // SHOP - BUFFS
  // ============================================================

  bool isUnlocked(Unlockable u) => u.isUnlocked(highestUnlockedLevel);

  bool buffUnlocked(BuffType b) {
    final u = Unlockable.forBuff(b);
    return u == null || isUnlocked(u);
  }

  Future<bool> buyBuff(BuffType buff) async {
    if (!buffUnlocked(buff)) return false;
    if (!await spendTokens(buff.price)) return false;

    buffCounts[buff] = (buffCounts[buff] ?? 0) + 1;
    await ShopService.saveBuffCount(buff, buffCounts[buff]!);
    _audio.play(Sfx.buy);
    notifyListeners();
    return true;
  }

  void toggleBuff(BuffType buff) {
    if (selectedBuffs.contains(buff)) {
      selectedBuffs.remove(buff);
    } else if ((buffCounts[buff] ?? 0) > 0 && buffUnlocked(buff)) {
      selectedBuffs.add(buff);
    }
    _audio.play(Sfx.click);
    notifyListeners();
  }

  /// Seçili güçlendiricileri bu tur için harcar.
  void _consumeSelectedBuffs() {
    activeBuffs.clear();

    for (final buff in selectedBuffs.toList()) {
      final count = buffCounts[buff] ?? 0;
      if (count <= 0) {
        selectedBuffs.remove(buff);
        continue;
      }

      buffCounts[buff] = count - 1;
      activeBuffs.add(buff);
      unawaited(ShopService.saveBuffCount(buff, count - 1));

      if (count - 1 <= 0) selectedBuffs.remove(buff);
    }

    shieldReady = activeBuffs.contains(BuffType.shield);

    if (activeBuffs.isNotEmpty) {
      _addStat(StatKey.boostsUsed, activeBuffs.length);
      _bumpQuest(QuestType.useBoosts, activeBuffs.length);
    }
  }

  // ============================================================
  // SHOP - COSMETICS
  // ============================================================

  Future<bool> buyShelf(ShelfSkin skin) async {
    if (ownedShelves.contains(skin.id)) {
      await equipShelf(skin.id);
      return true;
    }
    if (!await spendMoney(skin.price)) return false;

    ownedShelves.add(skin.id);
    await ShopService.saveOwnedShelves(ownedShelves);
    _audio.play(Sfx.buy);
    await equipShelf(skin.id);
    return true;
  }

  Future<bool> buyFloor(FloorSkin skin) async {
    if (ownedFloors.contains(skin.id)) {
      await equipFloor(skin.id);
      return true;
    }
    if (!await spendMoney(skin.price)) return false;

    ownedFloors.add(skin.id);
    await ShopService.saveOwnedFloors(ownedFloors);
    _audio.play(Sfx.buy);
    await equipFloor(skin.id);
    return true;
  }

  Future<void> equipShelf(String id) async {
    if (!ownedShelves.contains(id)) return;
    equippedShelf = id;
    notifyListeners();
    await ShopService.setEquippedShelf(id);
  }

  Future<void> equipFloor(String id) async {
    if (!ownedFloors.contains(id)) return;
    equippedFloor = id;
    notifyListeners();
    await ShopService.setEquippedFloor(id);
  }

  // ============================================================
  // SETTINGS
  // ============================================================

  Future<void> setHapticsEnabled(bool value) async {
    hapticsEnabled = value;
    notifyListeners();
    await SettingsService.setHapticsEnabled(value);
  }

  Future<void> setSoundEnabled(bool value) async {
    soundEnabled = value;
    notifyListeners();
    await _audio.setSoundEnabled(value);
    await SettingsService.setSoundEnabled(value);
  }

  Future<void> setMusicEnabled(bool value) async {
    musicEnabled = value;
    notifyListeners();
    await _audio.setMusicEnabled(value);
    await SettingsService.setMusicEnabled(value);
  }

  Future<void> setLanguage(AppLanguage value) async {
    language = value;
    notifyListeners();
    await SettingsService.setLanguage(value.name);
  }

  void playClick() => _audio.play(Sfx.click);

  // ============================================================
  // ACTIVE PRODUCTS
  // ============================================================

  List<Product> get _availableProducts {
    if (currentMode == GameMode.level) {
      return ProductRepository.products
          .where((product) => product.unlockLevel <= currentLevel)
          .toList();
    }

    if (currentMode == GameMode.free) {
      return ProductRepository.products
          .where((product) => product.freeUnlockOrder <= completedOrders)
          .toList();
    }

    // Challenge Mode'da bütün ürünler kullanılabilir.
    return ProductRepository.products.toList();
  }

  // ============================================================
  // ROUND START
  // ============================================================

  /// Her modun ortak tur başlangıcı.
  void _resetRound() {
    score = 0;

    gameOver = false;
    levelCompleted = false;

    isPlaying = true;
    isPaused = false;

    combo = 0;
    maxCombo = 0;

    sessionOrders = 0;
    customersLost = 0;
    isNewHighScore = false;
    lastLevelMoney = 0;
    lastLevelTokens = 0;
    lastLevelFirstClear = false;
    lastLevelStars = 0;
    lastUnlocks = [];
    lastNewChapter = null;
    lastScoreDelta = 0;
    lastEvent = null;
    orderSerial++;

    customerIsVip = false;
    rushLeft = 0;
    _rushStarts = [];

    clearEffects();
    _consumeSelectedBuffs();
  }

  /// Süre ayarlanır; Ek Süre güçlendiricisi burada uygulanır.
  void _setRoundTime(int baseSeconds) {
    final bonus = activeBuffs.contains(BuffType.extraTime)
        ? BuffInfo.extraTimeSeconds
        : 0;
    roundTime = baseSeconds + bonus;
    timeLeft = roundTime;
  }

  Future<void> startLevelMode() async {
    currentMode = GameMode.level;
    await loadLevelProgress();
    await startSelectedLevel(highestUnlockedLevel);
  }

  Future<void> startGame() => startLevelMode();

  Future<void> startSelectedLevel(int level) async {
    currentMode = GameMode.level;

    await loadLevelProgress();

    // Kilitli level seçilmesini engelle.
    currentLevel = level
        .clamp(1, highestUnlockedLevel)
        .clamp(1, LevelRepository.levels.length);

    _resetRound();
    loadLevel();
    startTimers();
    notifyListeners();
  }

  Future<void> startFreeMode() async {
    currentMode = GameMode.free;
    currentLevel = 1;

    completedOrders = await HighScoreService.getFreeModeCompletedOrders();

    _resetRound();
    loadFreeMode();
    startTimers();
    notifyListeners();
  }

  Future<void> startChallengeMode() async {
    currentMode = GameMode.challenge;
    currentLevel = 1;

    _resetRound();
    loadChallengeMode();
    startTimers();
    notifyListeners();
  }

  Future<void> restartCurrentMode() async {
    switch (currentMode) {
      case GameMode.level:
        await startSelectedLevel(currentLevel);
      case GameMode.free:
        await startFreeMode();
      case GameMode.challenge:
        await startChallengeMode();
    }
  }

  // ============================================================
  // LEVEL PROGRESS
  // ============================================================

  Future<void> loadLevelProgress() async {
    highestUnlockedLevel =
        (await LevelProgressService.getHighestUnlockedLevel()).clamp(
          1,
          LevelRepository.levels.length,
        );
    notifyListeners();
  }

  // ============================================================
  // LOAD MODES
  // ============================================================

  void loadLevel() {
    levelData = LevelRepository.levels[currentLevel - 1];
    _setRoundTime(levelData.duration);
    // Yoğun saat turun yaklaşık üçte birinde ve üçte ikisinde başlar
    // (geçen saniyeye göre).
    _rushStarts = levelData.hasRushHour
        ? [(roundTime * 0.3).round(), (roundTime * 0.65).round()]
        : [];
    _newCustomerAndOrder();
    generateProducts();
  }

  void loadFreeMode() {
    currentLevel = _getFreeModeDisplayLevel();
    _setRoundTime(freeModeTime);
    _newCustomerAndOrder();
    generateProducts();
  }

  void loadChallengeMode() {
    _setRoundTime(challengeModeTime);
    _newCustomerAndOrder();
    generateProducts();
  }

  int _getFreeModeDisplayLevel() {
    var highest = 1;
    for (final product in ProductRepository.products) {
      if (product.freeUnlockOrder <= completedOrders &&
          product.unlockLevel > highest) {
        highest = product.unlockLevel;
      }
    }
    return highest;
  }

  // ============================================================
  // CUSTOMER / ORDER
  // ============================================================

  void _newCustomerAndOrder() {
    generateCustomer();
    generateOrder();
    _resetPatience();
  }

  void generateCustomer() {
    currentCustomer = CustomerRepository
        .customers[_random.nextInt(CustomerRepository.customers.length)];

    final chance = _vipChance;
    customerIsVip = chance > 0 && _random.nextDouble() < chance;
    if (customerIsVip) _emit(GameEvent.vipArrived);
  }

  void generateOrder() {
    currentOrder.clear();

    final availableProducts = _availableProducts;
    if (availableProducts.isEmpty) return;

    final int orderSize;
    switch (currentMode) {
      case GameMode.level:
        orderSize = levelData.orderSize;
      case GameMode.free:
        orderSize = _getFreeOrderSize();
      case GameMode.challenge:
        orderSize = 6;
    }

    for (var i = 0; i < orderSize; i++) {
      final product =
          availableProducts[_random.nextInt(availableProducts.length)];
      currentOrder.add(OrderItem(product: product));
    }

    generateForbiddenProduct();
  }

  int _getFreeOrderSize() {
    if (completedOrders < 10) return 3;
    if (completedOrders < 20) return 4;
    if (completedOrders < 30) return 5;
    return 6;
  }

  void generateForbiddenProduct() {
    final orderedProductIds = currentOrder
        .map((item) => item.product.id)
        .toSet();

    final candidates = _availableProducts
        .where(
          (product) =>
              product.canBeForbidden && !orderedProductIds.contains(product.id),
        )
        .toList();

    forbiddenProduct = candidates.isEmpty
        ? null
        : candidates[_random.nextInt(candidates.length)];
  }

  // ============================================================
  // GRID PRODUCTS
  // ============================================================

  void generateProducts() {
    visibleProducts.clear();

    final availableProducts = _availableProducts;
    if (availableProducts.isEmpty) return;

    final orderedProductIds = currentOrder
        .map((item) => item.product.id)
        .toSet();

    // Yasaklı ürün her zaman rafta bulunur.
    if (forbiddenProduct != null &&
        availableProducts.any((p) => p.id == forbiddenProduct!.id)) {
      visibleProducts.add(forbiddenProduct!);
    }

    while (visibleProducts.length < 9) {
      visibleProducts.add(
        _getWeightedRandomProduct(availableProducts, orderedProductIds),
      );
    }

    visibleProducts.shuffle(_random);
  }

  Product _getWeightedRandomProduct(
    List<Product> products,
    Set<int> orderedProductIds,
  ) {
    final weighted = <Product>[];

    for (final product in products) {
      final isOrdered = orderedProductIds.contains(product.id);
      final weight = currentMode == GameMode.challenge
          ? (isOrdered ? 2 : 1)
          : (isOrdered ? 4 : 1);

      for (var i = 0; i < weight; i++) {
        weighted.add(product);
      }
    }

    return weighted[_random.nextInt(weighted.length)];
  }

  // ============================================================
  // PRODUCT CLICK
  // ============================================================

  /// Dokunuşun sonucunu döndürür; UI geri bildirimi (yeşil/kırmızı
  /// parlama, uçan puan) dokunulan kareye çizmek için kullanır.
  TapResult selectProduct(Product product) {
    if (!isPlaying || isPaused) return TapResult.ignored;

    final scoreBefore = score;

    // ----------------------------------------------------------
    // YASAKLI ÜRÜN
    // ----------------------------------------------------------

    if (product.id == forbiddenProduct?.id) {
      // Kalkan güçlendiricisi ilk hatayı affeder.
      if (shieldReady) {
        shieldReady = false;
        _emit(GameEvent.shieldUsed);
        _haptic(success: false);
        _audio.play(Sfx.click);
        lastScoreDelta = 0;
        notifyListeners();
        return TapResult.blocked;
      }

      _haptic(success: false);
      _audio.play(Sfx.wrong);

      score = max(0, score - 2);

      if (comboEnabled) combo = 0;

      wrongProduct = product;
      correctProductTimer?.cancel();
      correctProduct = null;
      wrongProductTimer?.cancel();
      wrongProductTimer = Timer(const Duration(milliseconds: 300), () {
        wrongProduct = null;
        notifyListeners();
      });

      lastScoreDelta = score - scoreBefore;
      notifyListeners();
      return TapResult.wrong;
    }

    // ----------------------------------------------------------
    // SİPARİŞ ÜRÜNÜ
    // ----------------------------------------------------------

    var matched = false;

    for (final item in currentOrder) {
      if (item.completed || item.product.id != product.id) continue;

      item.complete();
      matched = true;

      final points = product.score * scoreMultiplier;
      if (comboEnabled) {
        combo++;
        if (combo > maxCombo) maxCombo = combo;
        score += points + (combo - 1);
        _maxStat(StatKey.maxCombo, combo);
        _bumpQuest(QuestType.reachCombo, combo, keepMax: true);
      } else {
        score += points;
      }

      correctProduct = product;
      _haptic(success: true);

      wrongProductTimer?.cancel();
      wrongProduct = null;
      correctProductTimer?.cancel();
      correctProductTimer = Timer(const Duration(milliseconds: 300), () {
        correctProduct = null;
        notifyListeners();
      });

      break;
    }

    // ----------------------------------------------------------
    // SİPARİŞ TAMAMLANDI
    // ----------------------------------------------------------

    final orderDone =
        currentOrder.isNotEmpty && currentOrder.every((i) => i.completed);

    if (orderDone) {
      sessionOrders++;
      orderSerial++;
      _audio.play(Sfx.order);

      _addStat(StatKey.orders, 1);
      _bumpQuest(QuestType.completeOrders, 1);
      if (customerIsVip) {
        _addStat(StatKey.vipServed, 1);
        _bumpQuest(QuestType.serveVip, 1);
      }

      _newCustomerAndOrder();

      // Ödül kaydı UI/game loop'u bekletmesin.
      _onOrderCompleted().then((_) {
        if (isPlaying) notifyListeners();
      });
    } else if (matched) {
      _audio.play(Sfx.correct);
    }

    // ----------------------------------------------------------
    // LEVEL COMPLETE
    // ----------------------------------------------------------

    if (currentMode == GameMode.level) {
      // levelCompleted senkron ayarlanır, kayıtlar arkadan gelir.
      unawaited(checkLevelComplete());
    }

    if (!levelCompleted && isPlaying) generateProducts();

    lastScoreDelta = score - scoreBefore;
    notifyListeners();

    return matched ? TapResult.correct : TapResult.ignored;
  }

  Future<void> _onOrderCompleted() async {
    if (currentMode == GameMode.free) {
      completedOrders++;
      await HighScoreService.saveFreeModeCompletedOrders(completedOrders);
      await addMoney(CurrencyReward.freeOrderMoney);
      await addTokens(CurrencyReward.freeOrderTokens);
    } else if (currentMode == GameMode.challenge) {
      await addMoney(CurrencyReward.challengeOrderMoney);
      await addTokens(CurrencyReward.challengeOrderTokens);
    }
  }

  // ============================================================
  // PATIENCE
  // ============================================================

  void _resetPatience() {
    if (!patienceEnabled || currentOrder.isEmpty) {
      _patienceTotal = 0;
      _patienceLeft = 0;
      patience.value = 1;
      return;
    }

    final calm = activeBuffs.contains(BuffType.calmCustomer)
        ? BuffInfo.calmMultiplier
        : 1.0;

    final vip = customerIsVip ? vipPatienceFactor : 1.0;

    _patienceTotal =
        currentOrder.length * levelData.patiencePerItem! * calm * vip;
    _patienceLeft = _patienceTotal;
    patience.value = 1;
  }

  void _tickPatience() {
    if (!isPlaying || isPaused || !patienceEnabled || _patienceTotal <= 0) {
      return;
    }

    _patienceLeft -= 0.1;
    patience.value = (_patienceLeft / _patienceTotal).clamp(0.0, 1.0);

    if (_patienceLeft <= 0) _customerLeaves();
  }

  /// Sabır bitti: müşteri siparişi almadan gider.
  void _customerLeaves() {
    final before = score;
    score = max(0, score - patiencePenalty);
    lastScoreDelta = score - before;

    if (comboEnabled) combo = 0;

    customersLost++;
    orderSerial++;

    _haptic(success: false);
    _audio.play(Sfx.customerLeave);

    _newCustomerAndOrder();
    generateProducts();

    // Yeni müşteri VIP olsa da "müşteri gitti" bildirimi öncelikli.
    _emit(GameEvent.customerLeft);

    notifyListeners();
  }

  // ============================================================
  // LEVEL COMPLETE
  // ============================================================

  /// Kalan süre oranına göre 1-3 yıldız.
  int _starsFor(int timeLeft, int total) {
    if (total <= 0) return 1;
    final ratio = timeLeft / total;
    if (ratio >= 0.5) return 3;
    if (ratio >= 0.25) return 2;
    return 1;
  }

  Future<void> checkLevelComplete() async {
    if (currentMode != GameMode.level) return;
    if (score < levelData.targetScore) return;

    // Level zaten tamamlandıysa tekrar ödül verme.
    if (levelCompleted) return;

    isPlaying = false;
    _cancelRoundTimers();
    clearEffects();

    // Ekran hemen "Level Complete" göstersin; kayıtlar arkadan gelsin.
    levelCompleted = true;
    gameOver = false;

    isNewHighScore = score > highScore;
    lastLevelStars = _starsFor(timeLeft, roundTime);

    final level = currentLevel;
    final previousStars = levelStars[level] ?? 0;
    // İlk kez bitiriliyor mu? (Yıldız sisteminden önce bitirilen leveller
    // 0 yıldızlı ama açık kilidin gerisinde kalır; onlar tekrar sayılır.)
    lastLevelFirstClear = previousStars == 0 && level >= highestUnlockedLevel;

    // Yeni açılan özellikler ve bölüm.
    final opensNext =
        level < LevelRepository.levels.length &&
        level + 1 > highestUnlockedLevel;
    lastUnlocks = opensNext ? Unlockable.unlockedAt(level + 1) : [];
    lastNewChapter = opensNext ? Chapters.startingAt(level + 1) : null;

    _onRoundEnd(won: true, stars: lastLevelStars);
    final reward = CurrencyReward.levelReward(
      level: level,
      stars: lastLevelStars,
      previousStars: previousStars,
      firstClear: lastLevelFirstClear,
    );
    lastLevelMoney = reward.money;
    lastLevelTokens = reward.tokens;
    if (lastLevelStars > (levelStars[level] ?? 0)) {
      levelStars[level] = lastLevelStars;
    }

    _audio.play(Sfx.levelComplete);
    notifyListeners();

    await LevelProgressService.saveStars(level, lastLevelStars);
    await _saveHighScore();

    await addMoney(lastLevelMoney);
    await addTokens(lastLevelTokens);

    // Sonraki leveli aç.
    if (level < LevelRepository.levels.length &&
        level + 1 > highestUnlockedLevel) {
      highestUnlockedLevel = level + 1;
      await LevelProgressService.setHighestUnlockedLevel(highestUnlockedLevel);
    }

    notifyListeners();
  }

  Future<void> nextLevel() async {
    if (currentMode != GameMode.level) return;

    if (currentLevel + 1 > LevelRepository.levels.length) {
      isPlaying = false;
      levelCompleted = true;
      notifyListeners();
      return;
    }

    currentLevel++;

    if (currentLevel > highestUnlockedLevel) {
      highestUnlockedLevel = currentLevel;
      await LevelProgressService.setHighestUnlockedLevel(highestUnlockedLevel);
    }

    _resetRound();
    loadLevel();
    startTimers();
    notifyListeners();
  }

  Future<void> _saveHighScore() async {
    final mode = currentMode;
    await HighScoreService.saveHighScore(mode, score);
    highScores[mode] = await HighScoreService.getHighScore(mode);
  }

  // ============================================================
  // TIMERS
  // ============================================================

  int get _currentProductSpeed {
    int speed;

    if (currentMode == GameMode.level) {
      speed = levelData.productSpeed;
    } else if (currentMode == GameMode.free) {
      speed = max(750, 1200 - ((completedOrders ~/ 5) * 50));
    } else {
      speed = 600;
    }

    if (activeBuffs.contains(BuffType.slowShelf)) {
      speed = (speed * BuffInfo.slowShelfMultiplier).round();
    }

    if (isRush) speed = (speed * rushSpeedFactor).round();

    return speed;
  }

  void startTimers() {
    _cancelRoundTimers();

    gameTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isPlaying || isPaused) return;

      timeLeft--;

      if (timeLeft <= 0) {
        stopGame();
        return;
      }

      _tickRush();
      notifyListeners();
    });

    _startProductTimer();

    if (patienceEnabled) {
      patienceTimer = Timer.periodic(
        const Duration(milliseconds: 100),
        (_) => _tickPatience(),
      );
    }
  }

  void _startProductTimer() {
    productTimer?.cancel();
    productTimer = Timer.periodic(
      Duration(milliseconds: _currentProductSpeed),
      (_) {
        if (!isPlaying || isPaused) return;
        generateProducts();
        notifyListeners();
      },
    );
  }

  /// Yoğun saat başlangıcı/bitişi; raf hızı değişince zamanlayıcı yenilenir.
  void _tickRush() {
    if (rushLeft > 0) {
      rushLeft--;
      if (rushLeft == 0) _startProductTimer();
      return;
    }

    final elapsed = roundTime - timeLeft;
    if (_rushStarts.contains(elapsed)) {
      // Şerit HUD'da görünür; ayrıca bildirim göstermeye gerek yok.
      rushLeft = rushDuration;
      _audio.play(Sfx.order);
      _startProductTimer();
    }
  }

  void _cancelRoundTimers() {
    gameTimer?.cancel();
    productTimer?.cancel();
    patienceTimer?.cancel();
  }

  // ============================================================
  // PAUSE / RESUME / EXIT
  // ============================================================

  void pauseGame() {
    if (!isPlaying || isPaused) return;
    isPaused = true;
    notifyListeners();
  }

  void resumeGame() {
    if (!isPlaying) return;
    isPaused = false;
    notifyListeners();
  }

  /// Ekrandan çıkarken zamanlayıcıları durdurur.
  void exitGame() {
    _cancelRoundTimers();
    clearEffects();
    isPlaying = false;
    isPaused = false;
    notifyListeners();
  }

  // ============================================================
  // GAME OVER
  // ============================================================

  Future<void> stopGame() async {
    isPlaying = false;
    isPaused = false;

    _cancelRoundTimers();
    clearEffects();

    gameOver = true;
    isNewHighScore = score > highScore;

    _audio.play(Sfx.gameOver);
    _onRoundEnd(won: false, stars: 0);

    // Game Over ekranı kayıt beklemeden açılsın.
    notifyListeners();

    await _saveHighScore();
    notifyListeners();
  }

  // ============================================================
  // RESET ALL PROGRESS (Ayarlar)
  // ============================================================

  Future<void> resetAllProgress() async {
    exitGame();

    await HighScoreService.resetHighScores();
    await HighScoreService.resetFreeModeProgress();
    await LevelProgressService.resetProgress();
    await MoneyService.resetMoney();
    await TokenService.resetTokens();
    await ShopService.resetAll();
    await MetaService.resetAll();

    selectedBuffs.clear();
    activeBuffs.clear();

    await _loadSavedData();
  }

  // ============================================================
  // İLERLEME: TUR SONU
  // ============================================================

  void _onRoundEnd({required bool won, required int stars}) {
    _bumpQuest(QuestType.playRounds, 1);
    _bumpQuest(QuestType.scoreInRound, score, keepMax: true);
    if (won) {
      _bumpQuest(QuestType.winLevels, 1);
      if (stars >= 3) _bumpQuest(QuestType.threeStarLevel, 1);
    }
  }

  // ============================================================
  // İSTATİSTİK / BAŞARIM
  // ============================================================

  int statValue(StatKey k) {
    switch (k) {
      case StatKey.levelsCleared:
        final last = LevelRepository.levels.length;
        return (highestUnlockedLevel - 1) +
            ((levelStars[last] ?? 0) > 0 ? 1 : 0);
      case StatKey.stars:
        return totalStars;
      case StatKey.freeBest:
        return highScores[GameMode.free] ?? 0;
      case StatKey.challengeBest:
        return highScores[GameMode.challenge] ?? 0;
      case StatKey.cosmeticsOwned:
        return (ownedShelves.length - 1) + (ownedFloors.length - 1);
      default:
        return _stats[k] ?? 0;
    }
  }

  void _addStat(StatKey k, int amount) {
    final v = (_stats[k] ?? 0) + amount;
    _stats[k] = v;
    unawaited(MetaService.saveStat(k, v));
  }

  void _maxStat(StatKey k, int value) {
    if (value <= (_stats[k] ?? 0)) return;
    _stats[k] = value;
    unawaited(MetaService.saveStat(k, value));
  }

  bool achievementClaimed(AchievementDef a) =>
      claimedAchievements.contains(a.id);

  bool achievementReady(AchievementDef a) =>
      !achievementClaimed(a) && statValue(a.stat) >= a.target;

  Future<bool> claimAchievement(AchievementDef a) async {
    if (!achievementReady(a)) return false;
    claimedAchievements.add(a.id);
    await MetaService.saveClaimedAchievements(claimedAchievements);
    await _grant(a.money, a.tokens);
    return true;
  }

  // ============================================================
  // YILDIZ SANDIKLARI
  // ============================================================

  bool chestClaimed(StarChest c) => claimedChests.contains(c.stars);

  bool chestReady(StarChest c) => !chestClaimed(c) && totalStars >= c.stars;

  bool get anyChestReady => StarChests.all.any(chestReady);

  Future<bool> claimChest(StarChest c) async {
    if (!chestReady(c)) return false;
    claimedChests.add(c.stars);
    await MetaService.saveClaimedChests(claimedChests);

    if (c.shelfId != null && ownedShelves.add(c.shelfId!)) {
      await ShopService.saveOwnedShelves(ownedShelves);
    }
    if (c.floorId != null && ownedFloors.add(c.floorId!)) {
      await ShopService.saveOwnedFloors(ownedFloors);
    }

    await _grant(c.money, c.tokens);
    return true;
  }

  // ============================================================
  // GÜNLÜK GÖREVLER
  // ============================================================

  static String _dayString(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  String get today => _dayString(clock());

  String get _yesterday =>
      _dayString(clock().subtract(const Duration(days: 1)));

  /// Gün değiştiyse yeni görevleri seçer. Menü ve görev ekranı açılırken
  /// de çağrılır (uygulama gece yarısından sonra açık kalmışsa).
  void refreshDay() {
    final day = today;
    if (daily.day == day && daily.ids.isNotEmpty) return;

    final picked = Quests.pickFor(day, highestUnlockedLevel);
    daily = DailyState(
      day: day,
      ids: [for (final q in picked) q.id],
      progress: [for (final _ in picked) 0],
      claimed: {},
    );
    unawaited(MetaService.saveDaily(daily));
    notifyListeners();
  }

  List<QuestDef> get dailyQuests => [
    for (final id in daily.ids) ?Quests.byId(id),
  ];

  int questProgress(QuestDef q) {
    final i = daily.ids.indexOf(q.id);
    return i < 0 || i >= daily.progress.length ? 0 : daily.progress[i];
  }

  bool questClaimed(QuestDef q) => daily.claimed.contains(q.id);

  bool questReady(QuestDef q) =>
      !questClaimed(q) && questProgress(q) >= q.target;

  void _bumpQuest(QuestType type, int amount, {bool keepMax = false}) {
    if (daily.day != today) return;
    var changed = false;

    for (var i = 0; i < daily.ids.length; i++) {
      final q = Quests.byId(daily.ids[i]);
      if (q == null || q.type != type || i >= daily.progress.length) continue;

      final old = daily.progress[i];
      final next = keepMax ? max(old, amount) : old + amount;
      final clamped = min(next, q.target);
      if (clamped != old) {
        daily.progress[i] = clamped;
        changed = true;
      }
    }

    if (changed) unawaited(MetaService.saveDaily(daily));
  }

  Future<bool> claimQuest(QuestDef q) async {
    if (!questReady(q)) return false;
    daily.claimed.add(q.id);
    await MetaService.saveDaily(daily);
    _addStat(StatKey.questsDone, 1);
    await _grant(q.money, q.tokens);
    return true;
  }

  // ============================================================
  // GÜNLÜK GİRİŞ ÖDÜLÜ
  // ============================================================

  bool get canClaimLogin => loaded && loginLast != today;

  /// Bugün alınacak (ya da bugün alınmış) günün sırası, 1-7.
  int get loginDay => LoginRewards.nextDay(
    lastClaim: loginLast,
    streak: loginStreak,
    today: today,
    yesterday: _yesterday,
  );

  Future<bool> claimLogin() async {
    if (!canClaimLogin) return false;
    final day = loginDay;
    final (m, t) = LoginRewards.days[day - 1];

    loginLast = today;
    loginStreak = day;
    await MetaService.saveLogin(loginLast!, loginStreak);
    await _grant(m, t);
    return true;
  }

  // ============================================================
  // ROZET SAYISI (menüdeki kırmızı nokta)
  // ============================================================

  int get claimableCount {
    var n = canClaimLogin ? 1 : 0;
    n += dailyQuests.where(questReady).length;
    n += Achievements.all.where(achievementReady).length;
    return n;
  }

  Future<void> _grant(int moneyAmount, int tokenAmount) async {
    _audio.play(Sfx.buy);
    if (moneyAmount > 0) money = await MoneyService.addMoney(moneyAmount);
    if (tokenAmount > 0) tokens = await TokenService.addTokens(tokenAmount);
    notifyListeners();
  }

  // ============================================================
  // HELPERS
  // ============================================================

  void _emit(GameEvent event) {
    lastEvent = event;
    eventSerial++;
  }

  void _haptic({required bool success}) {
    if (!hapticsEnabled) return;
    if (success) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  void clearEffects() {
    wrongProductTimer?.cancel();
    correctProductTimer?.cancel();
    wrongProduct = null;
    correctProduct = null;
  }

  @override
  void dispose() {
    _cancelRoundTimers();
    wrongProductTimer?.cancel();
    correctProductTimer?.cancel();
    patience.dispose();
    super.dispose();
  }
}
