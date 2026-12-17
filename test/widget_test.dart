import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shopping_minigamev2/controllers/game_controller.dart';
import 'package:provider/provider.dart';
import 'package:shopping_minigamev2/main.dart';
import 'package:shopping_minigamev2/core/theme/app_theme.dart';
import 'package:shopping_minigamev2/screens/game_screen.dart';
import 'package:shopping_minigamev2/screens/missions_screen.dart';
import 'package:shopping_minigamev2/screens/level_select_screen.dart';
import 'package:shopping_minigamev2/widgets/level_complete_screen.dart';
import 'package:shopping_minigamev2/core/data/cosmetic_repository.dart';
import 'package:shopping_minigamev2/core/data/level_repository.dart';
import 'package:shopping_minigamev2/models/buff.dart';
import 'package:shopping_minigamev2/models/currency_reward.dart';
import 'package:shopping_minigamev2/models/game_mode.dart';
import 'package:shopping_minigamev2/models/progression.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Ana menü açılır ve OYNA butonu görünür', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MarketGameApp());
    await tester.pump();

    expect(find.text('MARKET'), findsOneWidget);
    expect(find.textContaining(RegExp('OYNA|PLAY')), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  group('GameController', () {
    test('Level 1: 9 ürün, 3 ürünlük sipariş', () async {
      final c = GameController();
      await c.startSelectedLevel(1);

      expect(c.visibleProducts.length, 9);
      expect(c.currentOrder.length, 3);
      expect(c.timeLeft, 60);
      expect(c.targetScore, 10);

      c.exitGame();
      expect(c.isPlaying, isFalse);
    });

    test('Yasaklı ürün puan düşürür (0 altına inmez)', () async {
      final c = GameController();
      await c.startSelectedLevel(1);

      final forbidden = c.forbiddenProduct!;
      final result = c.selectProduct(forbidden);

      expect(result, TapResult.wrong);
      expect(c.score, 0);
      c.exitGame();
    });

    test('Sipariş ürünü doğru sayılır', () async {
      final c = GameController();
      await c.startSelectedLevel(1);

      final wanted = c.currentOrder.first.product;
      final result = c.selectProduct(wanted);

      expect(result, TapResult.correct);
      expect(c.score, greaterThan(0));
      expect(c.lastScoreDelta, greaterThan(0));
      c.exitGame();
    });

    test('Free modda yeniden başlatma Free modda kalır', () async {
      final c = GameController();
      await c.startFreeMode();
      await c.restartCurrentMode();

      expect(c.currentMode, GameMode.free);
      c.exitGame();
    });

    test('Duraklatılmışken dokunuş yok sayılır', () async {
      final c = GameController();
      await c.startSelectedLevel(1);
      c.pauseGame();

      final result = c.selectProduct(c.currentOrder.first.product);
      expect(result, TapResult.ignored);
      c.exitGame();
    });

    test('20 level var, 11+ sabır barı kullanır', () {
      expect(LevelRepository.levels.length, 20);
      expect(LevelRepository.levels[9].hasPatience, isFalse);
      expect(LevelRepository.levels[10].hasPatience, isTrue);
    });

    test('Kalkan ilk yasaklı dokunuşu affeder', () async {
      SharedPreferences.setMockInitialValues({
        'player_tokens': 100,
        'highest_unlocked_level': 4,
      });
      final c = GameController();
      await Future<void>.delayed(Duration.zero);
      await c.loadLevelProgress();
      expect(await c.buyBuff(BuffType.shield), isTrue);
      c.toggleBuff(BuffType.shield);
      await c.startSelectedLevel(1);

      expect(c.activeBuffs, contains(BuffType.shield));
      expect(c.buffCounts[BuffType.shield], 0);

      expect(c.selectProduct(c.forbiddenProduct!), TapResult.blocked);
      expect(c.selectProduct(c.forbiddenProduct!), TapResult.wrong);
      c.exitGame();
    });

    test('Ek süre güçlendiricisi süreyi uzatır', () async {
      SharedPreferences.setMockInitialValues({'player_tokens': 100});
      final c = GameController();
      await Future<void>.delayed(Duration.zero);
      await c.buyBuff(BuffType.extraTime);
      c.toggleBuff(BuffType.extraTime);
      await c.startChallengeMode();

      expect(c.timeLeft, 45 + BuffInfo.extraTimeSeconds);
      c.exitGame();
    });

    test('Para yetmezse kozmetik alınamaz', () async {
      final c = GameController();
      await Future<void>.delayed(Duration.zero);
      final skin = CosmeticRepository.shelves[1];

      expect(await c.buyShelf(skin), isFalse);
      expect(c.ownedShelves.contains(skin.id), isFalse);
    });

    test('Level 11 sabır barı tam başlar', () async {
      SharedPreferences.setMockInitialValues({'highest_unlocked_level': 11});
      final c = GameController();
      await c.startSelectedLevel(11);

      expect(c.patienceEnabled, isTrue);
      expect(c.patience.value, 1.0);
      c.exitGame();
    });
  });

  group('CurrencyReward', () {
    test('İlk tamamlama yıldızla artar', () {
      final one = CurrencyReward.levelReward(
        level: 1,
        stars: 1,
        previousStars: 0,
        firstClear: true,
      );
      final three = CurrencyReward.levelReward(
        level: 1,
        stars: 3,
        previousStars: 0,
        firstClear: true,
      );
      expect(one.money, 25);
      expect(three.money, 35);
      expect(one.tokens, 6);
    });

    test('Tekrar oynama azaltılmış ödül + yeni yıldız bonusu verir', () {
      final same = CurrencyReward.levelReward(
        level: 10,
        stars: 2,
        previousStars: 2,
        firstClear: false,
      );
      expect(same.money, 18); // 70 * 0.25
      expect(same.tokens, 0);

      final better = CurrencyReward.levelReward(
        level: 10,
        stars: 3,
        previousStars: 1,
        firstClear: false,
      );
      expect(better.money, 18 + 2 * CurrencyReward.newStarMoney);
      expect(better.tokens, 2 * CurrencyReward.newStarTokens);
    });
  });

  group('İlerleme', () {
    Future<GameController> loaded() async {
      final c = GameController();
      while (!c.loaded) {
        await Future<void>.delayed(Duration.zero);
      }
      return c;
    }

    test('Güçlendiriciler ve modlar levelle açılır', () async {
      final c = await loaded();
      expect(c.buffUnlocked(BuffType.extraTime), isTrue);
      expect(c.buffUnlocked(BuffType.shield), isFalse);
      expect(c.isUnlocked(Unlockable.freeMode), isFalse);

      c.highestUnlockedLevel = 6;
      expect(c.buffUnlocked(BuffType.shield), isTrue);
      expect(c.isUnlocked(Unlockable.challengeMode), isTrue);
      expect(c.buffUnlocked(BuffType.calmCustomer), isFalse);
    });

    test('Kilitli güçlendirici satın alınamaz', () async {
      final c = await loaded();
      await c.addTokens(100);
      expect(await c.buyBuff(BuffType.shield), isFalse);
      expect(c.tokens, 100);
    });

    test('Günün görevleri sabit ve farklı türlerden', () {
      final a = Quests.pickFor('2026-12-16', 20);
      final b = Quests.pickFor('2026-12-16', 20);
      expect(a.length, Quests.perDay);
      expect([for (final q in a) q.id], [for (final q in b) q.id]);
      expect(a.map((q) => q.type).toSet().length, Quests.perDay);

      // Düşük levelde VIP/combo görevi çıkmaz.
      for (var d = 1; d <= 28; d++) {
        final day = '2027-02-${d.toString().padLeft(2, '0')}';
        for (final q in Quests.pickFor(day, 1)) {
          expect(q.minLevel, 1);
        }
      }
    });

    test('Giriş serisi: dün alındıysa devam, yoksa baştan', () {
      int next(String? last, int streak) => LoginRewards.nextDay(
        lastClaim: last,
        streak: streak,
        today: '2026-12-16',
        yesterday: '2026-12-15',
      );
      expect(next(null, 0), 1);
      expect(next('2026-12-15', 3), 4);
      expect(next('2026-12-15', 7), 1);
      expect(next('2026-12-10', 5), 1);
      expect(next('2026-12-16', 4), 4);
    });

    test('Günlük ödül günde bir kez alınır', () async {
      final c = await loaded();
      c.clock = () => DateTime(2026, 12, 16, 10);
      expect(c.canClaimLogin, isTrue);
      expect(await c.claimLogin(), isTrue);
      expect(c.money, LoginRewards.days[0].$1);
      expect(c.canClaimLogin, isFalse);
      expect(await c.claimLogin(), isFalse);

      c.clock = () => DateTime(2026, 12, 17, 9);
      expect(c.loginDay, 2);
    });

    test('Görev tamamlanınca ödül alınır, iki kez alınamaz', () async {
      final c = await loaded();
      final q = c.dailyQuests.first;
      expect(c.questReady(q), isFalse);

      c.daily.progress[0] = q.target;
      expect(c.questReady(q), isTrue);
      expect(await c.claimQuest(q), isTrue);
      expect(c.money, q.money);
      expect(await c.claimQuest(q), isFalse);
      expect(c.statValue(StatKey.questsDone), 1);
    });

    test(
      'Yıldız sandığı yeterli yıldızla açılır ve özel kozmetik verir',
      () async {
        final c = await loaded();
        final chest = StarChests.all[1]; // 18 yıldız, özel zemin
        expect(c.chestReady(chest), isFalse);

        for (var l = 1; l <= 6; l++) {
          c.levelStars[l] = 3;
        }
        expect(c.chestReady(chest), isTrue);
        expect(await c.claimChest(chest), isTrue);
        expect(c.ownedFloors.contains(chest.floorId), isTrue);
        expect(c.money, chest.money);
        expect(await c.claimChest(chest), isFalse);
      },
    );

    test('VIP ve yoğun saat puanı katlar', () async {
      final c = await loaded();
      expect(c.scoreMultiplier, 1);
      c.customerIsVip = true;
      expect(c.scoreMultiplier, 2);
      c.rushLeft = 3;
      expect(c.scoreMultiplier, 3);
    });

    test('Sipariş tamamlamak istatistiği ve görevi ilerletir', () async {
      final c = await loaded();
      await c.startSelectedLevel(1);

      for (final item in [...c.currentOrder]) {
        c.selectProduct(item.product);
      }

      expect(c.statValue(StatKey.orders), 1);
      final orderQuest = c.dailyQuests
          .where((q) => q.type == QuestType.completeOrders)
          .firstOrNull;
      if (orderQuest != null) expect(c.questProgress(orderQuest), 1);
      c.exitGame();
    });

    test('Level 13+ VIP, 16+ yoğun saat içerir', () {
      expect(LevelRepository.levels[11].hasVip, isFalse);
      expect(LevelRepository.levels[12].hasVip, isTrue);
      expect(LevelRepository.levels[14].hasRushHour, isFalse);
      expect(LevelRepository.levels[15].hasRushHour, isTrue);
      expect(Chapters.forLevel(12).id, 'super');
    });
  });

  group('Ekranlar taşmadan çizilir', () {
    Future<GameController> pumpWith(
      WidgetTester tester,
      Widget screen, {
      Future<void> Function(GameController c)? setup,
    }) async {
      await tester.binding.setSurfaceSize(const Size(360, 690));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = GameController();
      await tester.runAsync(() async {
        while (!c.loaded) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        await setup?.call(c);
      });
      c.loginPopupShown = true;
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: c,
          child: MaterialApp(theme: AppTheme.light, home: screen),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      return c;
    }

    testWidgets('VIP müşteri ve yoğun saat', (tester) async {
      final c = await pumpWith(
        tester,
        const GameScreen(),
        setup: (c) async {
          c.highestUnlockedLevel = 16;
          await c.startSelectedLevel(16);
          c.customerIsVip = true;
          c.rushLeft = 5;
        },
      );
      c.notifyListeners();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('VIP'), findsOneWidget);
      expect(find.textContaining('x2'), findsWidgets);
      expect(tester.takeException(), isNull);
      c.exitGame();
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('Level bitti: yeni bölüm ve açılanlar', (tester) async {
      await pumpWith(
        tester,
        Scaffold(
          body: LevelCompleteScreen(
            level: 10,
            score: 120,
            stars: 3,
            moneyReward: 98,
            tokenReward: 15,
            firstClear: true,
            unlocks: Unlockable.unlockedAt(11),
            newChapter: Chapters.forLevel(11),
            isNewHighScore: true,
            isLastLevel: false,
            onNext: () {},
            onReplay: () {},
            onLevels: () {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('Görevler ve level seçimi', (tester) async {
      await pumpWith(tester, const MissionsScreen());
      expect(tester.takeException(), isNull);
      await tester.tap(find.textContaining(RegExp('BAŞARIM|ACHIEV')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Level seçimi', (tester) async {
      await pumpWith(tester, const LevelSelectScreen());
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  });
}
