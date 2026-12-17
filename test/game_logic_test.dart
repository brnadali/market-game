import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping_minigamev2/controllers/game_controller.dart';
import 'package:shopping_minigamev2/core/data/level_repository.dart';
import 'package:shopping_minigamev2/core/data/product_repository.dart';
import 'package:shopping_minigamev2/models/currency_reward.dart';
import 'package:shopping_minigamev2/models/game_mode.dart';
import 'package:shopping_minigamev2/models/product.dart';
import 'package:shopping_minigamev2/models/progression.dart';

/// Kayıtlar yüklenmiş bir controller (gerçek zamanlı testler için).
Future<GameController> _loaded([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final c = GameController();
  while (!c.loaded) {
    await Future<void>.delayed(Duration.zero);
  }
  return c;
}

/// Sahte saatli testler için: zamanlayıcılar tester.pump ile ilerler.
Future<GameController> _loadedFake(
  WidgetTester tester, [
  Map<String, Object> prefs = const {},
]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final c = GameController();
  while (!c.loaded) {
    await tester.pump();
  }
  return c;
}

/// Arka planda kaydedilen ödül / kilit işlemlerinin bitmesini bekler.
Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 50));

/// Siparişin tüm kalemlerini sırayla toplar.
void _fillOrder(GameController c) {
  for (final item in [...c.currentOrder]) {
    c.selectProduct(item.product);
  }
}

/// Hedefin bir puan altından başlayıp tek doğru dokunuşla leveli bitirir.
Future<void> _finishLevel(GameController c, {double timeRatio = 1}) async {
  c.timeLeft = (c.roundTime * timeRatio).round();
  c.score = c.targetScore! - 1;
  c.selectProduct(c.currentOrder.first.product);
  await _settle();
}

void main() {
  // ================================================================
  group('Puanlama ve combo', () {
    test('Level 1-2: combo kapalı, puan ürün puanı kadar', () async {
      final c = await _loaded();
      await c.startSelectedLevel(1);

      final wanted = c.currentOrder.first.product;
      c.selectProduct(wanted);

      expect(c.lastScoreDelta, wanted.score);
      expect(c.combo, 0);
      c.exitGame();
    });

    test('Level 3+: her doğru dokunuş combo artırır ve bonus verir', () async {
      final c = await _loaded({'highest_unlocked_level': 3});
      await c.startSelectedLevel(3);
      expect(c.comboEnabled, isTrue);

      final first = c.currentOrder[0].product;
      c.selectProduct(first);
      expect(c.combo, 1);
      expect(c.lastScoreDelta, first.score); // combo 1: bonus yok

      final second = c.currentOrder.firstWhere((i) => !i.completed).product;
      c.selectProduct(second);
      expect(c.combo, 2);
      expect(c.lastScoreDelta, second.score + 1); // combo 2: +1
      c.exitGame();
    });

    test('Yasaklı ürün combo\'yu sıfırlar ve 2 puan düşürür', () async {
      final c = await _loaded({'highest_unlocked_level': 3});
      await c.startSelectedLevel(3);

      c.selectProduct(c.currentOrder[0].product);
      expect(c.combo, 1);
      c.score = 10; // 0 tabanına takılmadan cezayı görmek için
      final result = c.selectProduct(c.forbiddenProduct!);

      expect(result, TapResult.wrong);
      expect(c.combo, 0);
      expect(c.score, 8);
      c.exitGame();
    });

    test('Siparişte olmayan ürün yok sayılır', () async {
      final c = await _loaded({'highest_unlocked_level': 5});
      await c.startSelectedLevel(5);

      final orderIds = c.currentOrder.map((i) => i.product.id).toSet();
      final Product other = ProductRepository.products.firstWhere(
        (p) =>
            p.unlockLevel <= 5 &&
            !orderIds.contains(p.id) &&
            p.id != c.forbiddenProduct?.id,
      );

      expect(c.selectProduct(other), TapResult.ignored);
      expect(c.score, 0);
      c.exitGame();
    });

    test('Toplanmış kaleme tekrar dokunmak puan vermez', () async {
      final c = await _loaded();
      await c.startSelectedLevel(1);

      // Siparişte tek kez geçen bir ürün seç.
      final counts = <int, int>{};
      for (final i in c.currentOrder) {
        counts[i.product.id] = (counts[i.product.id] ?? 0) + 1;
      }
      final single = c.currentOrder
          .map((i) => i.product)
          .where((p) => counts[p.id] == 1)
          .firstOrNull;
      if (single == null) return; // Nadir: tüm kalemler aynı ürün.

      c.selectProduct(single);
      final after = c.score;
      expect(c.selectProduct(single), TapResult.ignored);
      expect(c.score, after);
      c.exitGame();
    });

    test('VIP müşteride doğru ürün çift puan verir', () async {
      final c = await _loaded();
      await c.startSelectedLevel(1);
      c.customerIsVip = true;

      final wanted = c.currentOrder.first.product;
      c.selectProduct(wanted);

      expect(c.lastScoreDelta, wanted.score * 2);
      c.exitGame();
    });
  });

  // ================================================================
  group('Sipariş ve raf', () {
    test('Sipariş tamamlanınca yeni müşteri ve yeni sipariş gelir', () async {
      final c = await _loaded();
      await c.startSelectedLevel(1);
      final serial = c.orderSerial;

      _fillOrder(c);

      expect(c.sessionOrders, 1);
      expect(c.orderSerial, greaterThan(serial));
      expect(c.currentOrder.length, 3);
      expect(c.currentOrder.every((i) => !i.completed), isTrue);
      c.exitGame();
    });

    test('Yasaklı ürün siparişte yer almaz ama rafta hep bulunur', () async {
      final c = await _loaded({'highest_unlocked_level': 10});
      await c.startSelectedLevel(10);

      for (var round = 0; round < 30; round++) {
        c.generateOrder();
        c.generateProducts();
        final forbidden = c.forbiddenProduct!;

        expect(
          c.currentOrder.any((i) => i.product.id == forbidden.id),
          isFalse,
        );
        expect(c.visibleProducts.length, 9);
        expect(c.visibleProducts.any((p) => p.id == forbidden.id), isTrue);
      }
      c.exitGame();
    });

    test('Challenge: 45 saniye ve 6 ürünlük sipariş', () async {
      final c = await _loaded();
      await c.startChallengeMode();

      expect(c.currentMode, GameMode.challenge);
      expect(c.timeLeft, GameController.challengeModeTime);
      expect(c.currentOrder.length, 6);
      expect(c.targetScore, isNull);
      c.exitGame();
    });

    test(
      'Free Mode: sipariş sayacı artar, sipariş başına ödül verilir',
      () async {
        final c = await _loaded();
        await c.startFreeMode();
        expect(c.currentOrder.length, 3);

        _fillOrder(c);
        await _settle();

        expect(c.completedOrders, 1);
        expect(c.money, CurrencyReward.freeOrderMoney);
        expect(c.tokens, CurrencyReward.freeOrderTokens);
        c.exitGame();
      },
    );
  });

  // ================================================================
  group('Level akışı', () {
    test('Kilitli level seçilemez, en yüksek açık levele düşer', () async {
      final c = await _loaded();
      await c.startSelectedLevel(10);

      expect(c.currentLevel, 1);
      c.exitGame();
    });

    test(
      'Hedefe ulaşınca level biter, sonraki level ve özellik açılır',
      () async {
        final c = await _loaded({'highest_unlocked_level': 2});
        await c.startSelectedLevel(2);

        await _finishLevel(c);

        expect(c.levelCompleted, isTrue);
        expect(c.isPlaying, isFalse);
        expect(c.lastLevelStars, 3);
        expect(c.lastLevelFirstClear, isTrue);
        expect(c.highestUnlockedLevel, 3);
        expect(c.lastUnlocks, contains(Unlockable.freeMode));

        final reward = CurrencyReward.levelReward(
          level: 2,
          stars: 3,
          previousStars: 0,
          firstClear: true,
        );
        expect(c.money, reward.money);
        expect(c.tokens, reward.tokens);
      },
    );

    test('Yıldızlar kalan süreye göre verilir', () async {
      final c = await _loaded();

      await c.startSelectedLevel(1);
      await _finishLevel(c, timeRatio: 0.3);
      expect(c.lastLevelStars, 2);

      await c.startSelectedLevel(1);
      await _finishLevel(c, timeRatio: 0.1);
      expect(c.lastLevelStars, 1);

      // En iyi yıldız korunur.
      expect(c.levelStars[1], 2);
    });

    test('Tekrar oynanan level azaltılmış ödül verir', () async {
      final c = await _loaded({
        'highest_unlocked_level': 5,
        'level_stars_2': 3,
      });
      await c.startSelectedLevel(2);

      await _finishLevel(c);

      expect(c.lastLevelFirstClear, isFalse);
      expect(
        c.money,
        (CurrencyReward.levelMoney(2) * CurrencyReward.replayRate).round(),
      );
      expect(c.tokens, 0);
      expect(c.highestUnlockedLevel, 5);
    });

    test('Sonraki level skoru sıfırlar ve yeni turu başlatır', () async {
      final c = await _loaded();
      await c.startSelectedLevel(1);
      await _finishLevel(c);

      await c.nextLevel();

      expect(c.currentLevel, 2);
      expect(c.score, 0);
      expect(c.isPlaying, isTrue);
      expect(c.levelCompleted, isFalse);
      expect(c.targetScore, LevelRepository.levels[1].targetScore);
      c.exitGame();
    });
  });

  // ================================================================
  group('Zamanlayıcılar', () {
    testWidgets('Süre bitince oyun biter ve rekor kaydedilir', (tester) async {
      final c = await _loadedFake(tester);
      await c.startSelectedLevel(1);
      c.score = 7;

      await tester.pump(const Duration(seconds: 61));

      expect(c.gameOver, isTrue);
      expect(c.isPlaying, isFalse);
      expect(c.isNewHighScore, isTrue);
      expect(c.highScores[GameMode.level], 7);
    });

    testWidgets('Duraklatınca süre durur, devam edince işler', (tester) async {
      final c = await _loadedFake(tester);
      await c.startSelectedLevel(1);

      await tester.pump(const Duration(seconds: 3));
      expect(c.timeLeft, 57);

      c.pauseGame();
      await tester.pump(const Duration(seconds: 10));
      expect(c.timeLeft, 57);

      c.resumeGame();
      await tester.pump(const Duration(seconds: 1));
      expect(c.timeLeft, 56);
      c.exitGame();
    });

    testWidgets('Sabır biterse müşteri gider: -3 puan, kaçan müşteri', (
      tester,
    ) async {
      final c = await _loadedFake(tester, {'highest_unlocked_level': 11});
      await c.startSelectedLevel(11);
      c.score = 10;

      final level = LevelRepository.levels[10];
      final patienceSeconds = level.orderSize * level.patiencePerItem!;

      await tester.pump(Duration(milliseconds: (patienceSeconds * 1000) ~/ 2));
      expect(c.customersLost, 0);
      expect(c.patience.value, closeTo(0.5, 0.05));

      await tester.pump(
        Duration(milliseconds: (patienceSeconds * 1000) ~/ 2 + 300),
      );
      expect(c.customersLost, 1);
      expect(c.score, 10 - GameController.patiencePenalty);
      expect(c.lastEvent, GameEvent.customerLeft);
      expect(c.patience.value, greaterThan(0.9)); // yeni müşteri
      c.exitGame();
    });

    testWidgets('Yoğun saat Level 16\'da turun %30\'unda başlar, 8 sn sürer', (
      tester,
    ) async {
      final c = await _loadedFake(tester, {'highest_unlocked_level': 16});
      await c.startSelectedLevel(16);
      final start = (c.roundTime * 0.3).round();

      await tester.pump(Duration(seconds: start - 1));
      expect(c.isRush, isFalse);

      await tester.pump(const Duration(seconds: 1));
      expect(c.rushLeft, GameController.rushDuration);
      expect(c.scoreMultiplier, greaterThanOrEqualTo(2));

      await tester.pump(const Duration(seconds: GameController.rushDuration));
      expect(c.isRush, isFalse);
      c.exitGame();
    });
  });
}
