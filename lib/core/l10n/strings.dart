import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../models/buff.dart';
import '../../models/progression.dart';

enum AppLanguage { tr, en }

/// Uygulamadaki tüm metinler (Türkçe / İngilizce).
class S {
  final AppLanguage lang;

  const S._(this.lang);

  static const S tr = S._(AppLanguage.tr);
  static const S en = S._(AppLanguage.en);

  static S of(AppLanguage lang) => lang == AppLanguage.en ? en : tr;

  bool get _en => lang == AppLanguage.en;
  String _t(String trText, String enText) => _en ? enText : trText;

  // ---------------- GENEL ----------------
  String get back => _t('Geri', 'Back');
  String get play => _t('OYNA', 'PLAY');
  String get settings => _t('AYARLAR', 'SETTINGS');
  String get howToPlay => _t('NASIL OYNANIR', 'HOW TO PLAY');
  String get shop => _t('MAĞAZA', 'SHOP');
  String get tagline => _t(
    'Siparişleri topla, yasaklı ürüne dokunma!',
    'Fill the orders, never touch the banned item!',
  );
  String get records => _t('REKORLAR', 'RECORDS');
  String get gameMode => _t('OYUN MODU', 'GAME MODE');
  String get levels => _t('LEVELLER', 'LEVELS');
  String get money => _t('Para', 'Money');
  String get tokens => _t('Token', 'Tokens');

  // ---------------- MODLAR ----------------
  String get levelModeTitle => 'LEVEL MODE';
  String get freeModeTitle => 'FREE MODE';
  String get challengeTitle => 'CHALLENGE';
  String get levelShort => 'LEVEL';
  String get freeShort => 'FREE';

  String levelModeDesc(int count) => _t(
    '$count levelde hedef skora ulaş, yıldız topla.',
    'Hit the target score in $count levels and collect stars.',
  );
  String levelProgress(int unlocked, int total) => 'Level $unlocked / $total';
  String freeNextUnlock(int left) =>
      _t('Yeni ürüne $left sipariş kaldı', '$left orders until a new product');
  String get freeAllUnlocked => _t(
    'Tüm ürünler açık! Sipariş rekoru kır.',
    'Everything unlocked! Go for records.',
  );
  String productProgress(int a, int b) => _t('Ürün $a / $b', 'Items $a / $b');
  String get challengeDesc => _t(
    '45 saniye, tüm ürünler, 6\'lı siparişler. Ne kadar hızlısın?',
    '45 seconds, every product, 6-item orders. How fast are you?',
  );
  String recordValue(int v) => _t('Rekor: $v', 'Best: $v');

  // ---------------- LEVEL SEÇİMİ ----------------
  String levelsUnlocked(int a, int b) =>
      _t('$a / $b level açık', '$a / $b levels unlocked');
  String starsTotal(int a, int b) => _t('$a / $b yıldız', '$a / $b stars');
  String get locked => _t('KİLİTLİ', 'LOCKED');
  String get next => _t('SIRADA', 'NEXT');
  String get patienceTag => _t('SABIR', 'PATIENCE');

  // ---------------- HUD ----------------
  String get score => _t('SKOR', 'SCORE');
  String get time => _t('SÜRE', 'TIME');
  String get target => _t('HEDEF', 'GOAL');
  String get pause => _t('Duraklat', 'Pause');
  String get order => _t('SİPARİŞ', 'ORDER');
  String get dontTouch => _t('DOKUNMA!', 'NO TOUCH!');
  String get customerLeft => _t('Müşteri gitti!', 'Customer left!');
  String get shieldUsed => _t('Kalkan korudu!', 'Shield saved you!');

  // ---------------- PENCERELER ----------------
  String get paused => _t('DURAKLATILDI', 'PAUSED');
  String get pausedSub => _t(
    'Nefes al, raflar seni bekliyor.',
    'Take a breath, the shelves can wait.',
  );
  String get resume => _t('DEVAM ET', 'RESUME');
  String get restart => _t('BAŞTAN', 'RESTART');
  String get menu => _t('MENÜ', 'MENU');
  String levelDone(int l) => _t('LEVEL $l TAMAM!', 'LEVEL $l CLEAR!');
  String get congrats => _t('TEBRİKLER!', 'CONGRATS!');
  String get allLevelsDone => _t(
    'Tüm levelleri bitirdin. Marketin yıldızı sensin!',
    'You beat every level. Star of the market!',
  );
  String get happyCustomers =>
      _t('Müşteriler çok memnun.', 'Customers are delighted.');
  String get reward => _t('ÖDÜL', 'REWARD');
  String get firstClearBonus => _t('İlk tamamlama ödülü', 'First clear reward');
  String get replayRewardNote => _t(
    'Tekrar oynama: azaltılmış ödül, yeni yıldızlara bonus',
    'Replay: reduced reward, bonus for new stars',
  );
  String get nextLevel => _t('SONRAKİ LEVEL', 'NEXT LEVEL');
  String get replay => _t('TEKRAR', 'REPLAY');
  String get timeUp => _t('SÜRE BİTTİ', 'TIME\'S UP');
  String get timeUpSub => _t('Süre doldu!', 'Out of time!');
  String pointsLeft(int p) =>
      _t('Hedefe $p puan kaldı.', '$p points short of the goal.');
  String get ordersDone => _t('TAMAMLANAN SİPARİŞ', 'ORDERS FILLED');
  String get customersLost => _t('KAÇAN MÜŞTERİ', 'CUSTOMERS LOST');
  String get bestScore => _t('EN YÜKSEK SKOR', 'BEST SCORE');
  String get tryAgain => _t('TEKRAR DENE', 'TRY AGAIN');
  String get playAgain => _t('TEKRAR OYNA', 'PLAY AGAIN');
  String get newRecord => _t('YENİ REKOR!', 'NEW RECORD!');

  // ---------------- AYARLAR ----------------
  String get sound => _t('Ses efektleri', 'Sound effects');
  String get music => _t('Müzik', 'Music');
  String get haptics => _t('Titreşim', 'Vibration');
  String get hapticsSub =>
      _t('Doğru ve yanlış dokunuşlarda', 'On correct and wrong taps');
  String get language => _t('Dil', 'Language');
  String get progress => _t('İLERLEME', 'PROGRESS');
  String get unlockedLevel => _t('Açılan level', 'Unlocked level');
  String get freeOrders => _t('Free Mode siparişi', 'Free Mode orders');
  String get totalStars => _t('Toplam yıldız', 'Total stars');
  String get resetProgress => _t('İLERLEMEYİ SIFIRLA', 'RESET PROGRESS');
  String get resetTitle =>
      _t('İlerleme sıfırlansın mı?', 'Reset all progress?');
  String get resetBody => _t(
    'Leveller, yıldızlar, rekorlar, para, token, kozmetikler ve '
        'güçlendiriciler silinecek. Bu işlem geri alınamaz.',
    'Levels, stars, records, money, tokens, cosmetics and boosts '
        'will be deleted. This cannot be undone.',
  );
  String get cancel => _t('Vazgeç', 'Cancel');
  String get reset => _t('Sıfırla', 'Reset');
  String get resetDone => _t('İlerleme sıfırlandı.', 'Progress reset.');

  // ---------------- MAĞAZA ----------------
  String get cosmetics => _t('KOZMETİK', 'COSMETICS');
  String get boosts => _t('GÜÇLENDİRİCİ', 'BOOSTS');
  String get shelfSkins => _t('Raf', 'Shelf');
  String get floorSkins => _t('Zemin', 'Floor');
  String get owned => _t('SENDE', 'OWNED');
  String get equipped => _t('KULLANILIYOR', 'EQUIPPED');
  String get equip => _t('KULLAN', 'USE');
  String get notEnough => _t('Yeterli bakiye yok.', 'Not enough balance.');
  String get bought => _t('Satın alındı!', 'Purchased!');
  String get cosmeticsHint =>
      _t('Kozmetikler Para ile alınır.', 'Cosmetics are bought with Money.');
  String get boostsHint => _t(
    'Güçlendiriciler Token ile alınır. Oyun öncesi seçip tek turda kullanılır.',
    'Boosts cost Tokens. Pick them before a round; each lasts one round.',
  );
  String inStock(int n) => _t('Elinde: $n', 'In stock: $n');
  String get activeBoosts => _t('BU TURDA KULLAN', 'USE THIS ROUND');
  String get noBoosts => _t(
    'Güçlendiricin yok. Mağazadan al!',
    'No boosts yet. Get some in the shop!',
  );

  String skinName(String id) {
    switch (id) {
      case 'oak':
        return _t('Meşe', 'Oak');
      case 'cherry':
        return _t('Kiraz', 'Cherry');
      case 'mint':
        return _t('Nane', 'Mint');
      case 'steel':
        return _t('Çelik', 'Steel');
      case 'night':
        return _t('Gece', 'Night');
      case 'cream':
        return _t('Krem', 'Cream');
      case 'sky':
        return _t('Gökyüzü', 'Sky');
      case 'rose':
        return _t('Gül', 'Rose');
      case 'checker':
        return _t('Dama', 'Checker');
      case 'gold':
        return _t('Altın', 'Gold');
      case 'royal':
        return _t('Bordo', 'Royal');
      case 'market':
        return _t('Yeşil Karo', 'Green Tile');
      case 'marble':
        return _t('Mermer', 'Marble');
    }
    return id;
  }

  String buffName(BuffType b) {
    switch (b) {
      case BuffType.extraTime:
        return _t('Ek Süre', 'Extra Time');
      case BuffType.shield:
        return _t('Kalkan', 'Shield');
      case BuffType.calmCustomer:
        return _t('Sakin Müşteri', 'Calm Customer');
      case BuffType.slowShelf:
        return _t('Yavaş Raf', 'Slow Shelf');
    }
  }

  String buffDesc(BuffType b) {
    switch (b) {
      case BuffType.extraTime:
        return _t(
          'Tura +${BuffInfo.extraTimeSeconds} saniye ile başla.',
          'Start the round with +${BuffInfo.extraTimeSeconds} seconds.',
        );
      case BuffType.shield:
        return _t(
          'İlk yasaklı dokunuş ceza vermez.',
          'Your first banned tap costs nothing.',
        );
      case BuffType.calmCustomer:
        return _t(
          'Müşteriler %50 daha sabırlı (Level 11+).',
          'Customers are 50% more patient (Level 11+).',
        );
      case BuffType.slowShelf:
        return _t(
          'Raf %25 daha yavaş yenilenir.',
          'The shelf refreshes 25% slower.',
        );
    }
  }

  // ---------------- NASIL OYNANIR ----------------
  String get howTitle => _t('NASIL OYNANIR?', 'HOW TO PLAY');
  String get rule1Title => _t('Müşteriyi dinle', 'Read the order');
  String get rule1Body => _t(
    'Baloncuktaki ürünler müşterinin siparişi.',
    'The bubble shows what the customer wants.',
  );
  String get rule2Title => _t('Raftan topla', 'Grab from the shelf');
  String get rule2Body => _t(
    'Rafta beliren sipariş ürünlerine hızlıca dokun.',
    'Tap ordered items as they pop up.',
  );
  String get rule3Title => _t('Yasaklı ürüne dokunma', 'Avoid the banned item');
  String get rule3Body => _t(
    'Yasaklı ürün −2 puan ve combo kaybı demek.',
    'It costs 2 points and your combo.',
  );
  String get rule4Title => _t('Combo yap', 'Build combos');
  String get rule4Body => _t(
    'Level 3\'ten itibaren hatasız seriler ekstra puan verir.',
    'From level 3, clean streaks give bonus points.',
  );
  String get rule5Title => _t('Sabrı izle', 'Watch the patience');
  String get rule5Body => _t(
    'Level 11\'den sonra müşteri beklemez: bar biterse gider (−3).',
    'From level 11 customers won\'t wait: if the bar runs out they leave (−3).',
  );
  String get gotIt => _t('ANLADIM', 'GOT IT');

  // ---------------- BÖLÜMLER ----------------
  String chapterName(String id) {
    switch (id) {
      case 'corner':
        return _t('Mahalle Bakkalı', 'Corner Shop');
      case 'grocer':
        return _t('Manav', 'Greengrocer');
      case 'super':
        return _t('Süpermarket', 'Supermarket');
      case 'hyper':
        return _t('Hipermarket', 'Hypermarket');
    }
    return id;
  }

  String chapterHint(String id) {
    switch (id) {
      case 'corner':
        return _t('Temel siparişler', 'The basics');
      case 'grocer':
        return _t('Daha çok ürün, daha hızlı raf', 'More items, faster shelf');
      case 'super':
        return _t(
          'Sabırsız müşteriler ve VIP\'ler',
          'Impatient customers and VIPs',
        );
      case 'hyper':
        return _t('Yoğun saatler', 'Rush hours');
    }
    return '';
  }

  String chapterNumber(int n) => _t('$n. BÖLÜM', 'CHAPTER $n');
  String get newChapter => _t('YENİ MARKET AÇILDI', 'NEW MARKET OPENED');
  String get newlyUnlocked => _t('YENİ AÇILDI', 'NEW UNLOCK');
  String reachLevel(int l) => _t('Level $l\'e ulaş', 'Reach level $l');
  String unlocksAt(int l) => _t('Level $l\'de açılır', 'Unlocks at level $l');
  String get vipTag => 'VIP';
  String get rushTag => _t('YOĞUN', 'RUSH');

  String unlockName(Unlockable u) {
    switch (u) {
      case Unlockable.freeMode:
        return 'Free Mode';
      case Unlockable.challengeMode:
        return 'Challenge';
      case Unlockable.shield:
        return buffName(BuffType.shield);
      case Unlockable.slowShelf:
        return buffName(BuffType.slowShelf);
      case Unlockable.calmCustomer:
        return buffName(BuffType.calmCustomer);
      case Unlockable.patience:
        return _t('Sabır barı', 'Patience bar');
      case Unlockable.vip:
        return _t('VIP müşteri', 'VIP customer');
      case Unlockable.rushHour:
        return _t('Yoğun saat', 'Rush hour');
    }
  }

  // ---------------- VIP / YOĞUN SAAT ----------------
  String get vipArrived =>
      _t('VIP müşteri! Puanlar x2', 'VIP customer! Points x2');
  String get rushStarted =>
      _t('YOĞUN SAAT! Puanlar x2', 'RUSH HOUR! Points x2');
  String rushLeft(int s) => _t('YOĞUN SAAT  ${s}sn', 'RUSH HOUR  ${s}s');

  // ---------------- SANDIKLAR ----------------
  String get starRoad => _t('YILDIZ YOLU', 'STAR ROAD');
  String get open => _t('AÇ', 'OPEN');
  String chestTitle(int stars) =>
      _t('$stars YILDIZ SANDIĞI', '$stars-STAR CHEST');
  String get chestOpened => _t('Sandık açıldı!', 'Chest opened!');
  String chestNeed(int left) =>
      _t('$left yıldız daha topla', 'Collect $left more stars');
  String get exclusiveSkin => _t('Özel kozmetik', 'Exclusive cosmetic');
  String fromChest(int stars) =>
      _t('$stars yıldız sandığı', '$stars-star chest');
  String get great => _t('HARİKA', 'GREAT');

  // ---------------- GÖREVLER ----------------
  String get missions => _t('GÖREVLER', 'MISSIONS');
  String get daily => _t('GÜNLÜK', 'DAILY');
  String get achievements => _t('BAŞARIMLAR', 'ACHIEVEMENTS');
  String get claim => _t('AL', 'CLAIM');
  String get claimed => _t('ALINDI', 'CLAIMED');
  String get dailyLogin => _t('GÜNLÜK GİRİŞ', 'DAILY LOGIN');
  String get loginSub => _t(
    'Her gün gel, seriyi bozma. 7. gün büyük ödül!',
    'Come back daily. Day 7 has the big prize!',
  );
  String dayN(int n) => _t('$n. gün', 'Day $n');
  String get todaysQuests => _t('BUGÜNÜN GÖREVLERİ', 'TODAY\'S QUESTS');
  String get questsRefresh =>
      _t('Görevler her gün yenilenir.', 'Quests refresh every day.');
  String get welcomeBack => _t('HOŞ GELDİN!', 'WELCOME BACK!');
  String streakDay(int n) =>
      _t('Giriş serisi: $n. gün', 'Login streak: day $n');

  String questText(QuestDef q) {
    final n = q.target;
    switch (q.type) {
      case QuestType.completeOrders:
        return _t('$n sipariş tamamla', 'Fill $n orders');
      case QuestType.reachCombo:
        return _t('x$n combo yap', 'Reach a x$n combo');
      case QuestType.threeStarLevel:
        return _t('Bir leveli 3 yıldızla bitir', 'Clear a level with 3 stars');
      case QuestType.winLevels:
        return _t('$n level tamamla', 'Clear $n levels');
      case QuestType.playRounds:
        return _t('$n tur oyna', 'Play $n rounds');
      case QuestType.scoreInRound:
        return _t('Tek turda $n puan yap', 'Score $n in one round');
      case QuestType.useBoosts:
        return _t('Bir güçlendirici kullan', 'Use a boost');
      case QuestType.serveVip:
        return _t('$n VIP müşteriye hizmet et', 'Serve $n VIP customers');
    }
  }

  String achievementTitle(AchievementDef a) {
    switch (a.id) {
      case 'orders_10':
        return _t('İlk Mesai', 'First Shift');
      case 'orders_100':
        return _t('Kasa Ustası', 'Checkout Pro');
      case 'orders_500':
        return _t('Market Efsanesi', 'Market Legend');
      case 'combo_10':
        return _t('Seri Katil', 'On a Roll');
      case 'combo_25':
        return _t('Durdurulamaz', 'Unstoppable');
      case 'levels_5':
        return _t('Bakkal Mezunu', 'Corner Shop Grad');
      case 'levels_10':
        return _t('Manav Ustası', 'Produce Pro');
      case 'levels_20':
        return _t('Hipermarket Patronu', 'Hypermarket Boss');
      case 'stars_30':
        return _t('Yıldız Avcısı', 'Star Hunter');
      case 'stars_60':
        return _t('Kusursuz', 'Flawless');
      case 'free_100':
        return _t('Serbest Ruh', 'Free Spirit');
      case 'challenge_150':
        return _t('Meydan Okuyan', 'Challenger');
      case 'vip_10':
        return _t('VIP Hizmeti', 'VIP Service');
      case 'boosts_10':
        return _t('Takviye', 'Powered Up');
      case 'cosmetics_3':
        return _t('Dekoratör', 'Decorator');
      case 'quests_10':
        return _t('Görev Adamı', 'Quest Taker');
    }
    return a.id;
  }

  String achievementDesc(AchievementDef a) {
    final n = a.target;
    switch (a.stat) {
      case StatKey.orders:
        return _t('Toplam $n sipariş tamamla', 'Fill $n orders in total');
      case StatKey.maxCombo:
        return _t('x$n combo yap', 'Reach a x$n combo');
      case StatKey.levelsCleared:
        return _t('$n level bitir', 'Clear $n levels');
      case StatKey.stars:
        return _t('$n yıldız topla', 'Collect $n stars');
      case StatKey.freeBest:
        return _t('Free Mode\'da $n puan yap', 'Score $n in Free Mode');
      case StatKey.challengeBest:
        return _t('Challenge\'da $n puan yap', 'Score $n in Challenge');
      case StatKey.vipServed:
        return _t('$n VIP müşteriye hizmet et', 'Serve $n VIP customers');
      case StatKey.boostsUsed:
        return _t('$n güçlendirici kullan', 'Use $n boosts');
      case StatKey.cosmeticsOwned:
        return _t('$n kozmetik edin', 'Own $n cosmetics');
      case StatKey.questsDone:
        return _t('$n günlük görev bitir', 'Finish $n daily quests');
    }
  }

  // ---------------- NASIL OYNANIR (ek) ----------------
  String get rule6Title => _t('VIP ve yoğun saat', 'VIPs and rush hour');
  String get rule6Body => _t(
    'Level 13\'ten sonra VIP müşteriler çift puan verir ama daha sabırsızdır. '
        'Level 16\'dan sonra yoğun saatte raf hızlanır, puanlar ikiye katlanır.',
    'From level 13, VIP customers pay double but are less patient. '
        'From level 16, rush hour speeds the shelf up and doubles points.',
  );

  // ---------------- DİL ADLARI ----------------
  String get turkish => 'Türkçe';
  String get english => 'English';
}

extension L10nContext on BuildContext {
  /// Sadece build içinde kullanın: dil değişince widget yeniden çizilir.
  S get s => S.of(select<GameController, AppLanguage>((c) => c.language));
}
