import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_assets.dart';

enum Sfx {
  correct,
  wrong,
  order,
  customerLeave,
  levelComplete,
  gameOver,
  click,
  buy,
}

/// Ses efektleri ve arka plan müziği.
///
/// Hata olursa (ör. test ortamı, ses çıkışı yok) sessizce devam eder:
/// ses hiçbir zaman oyunu durdurmamalı.
class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  bool soundEnabled = true;
  bool musicEnabled = true;

  final Map<Sfx, AudioPool> _pools = {};
  AudioPlayer? _music;
  bool _initialized = false;
  bool _appInForeground = true;

  static const Map<Sfx, String> _paths = {
    Sfx.correct: AppAssets.sfxCorrect,
    Sfx.wrong: AppAssets.sfxWrong,
    Sfx.order: AppAssets.sfxOrder,
    Sfx.customerLeave: AppAssets.sfxCustomerLeave,
    Sfx.levelComplete: AppAssets.sfxLevelComplete,
    Sfx.gameOver: AppAssets.sfxGameOver,
    Sfx.click: AppAssets.sfxClick,
    Sfx.buy: AppAssets.sfxBuy,
  };

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      // Kullanıcının kendi müziğini (Spotify vb.) kesmeyelim.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
        ).build(),
      );

      for (final entry in _paths.entries) {
        _pools[entry.key] = await AudioPool.createFromAsset(
          path: entry.value,
          maxPlayers: entry.key == Sfx.correct ? 4 : 2,
        );
      }

      _music = AudioPlayer();
      await _music!.setReleaseMode(ReleaseMode.loop);
      await _music!.setVolume(0.35);
      await _music!.setSource(AssetSource(AppAssets.backgroundMusic));
      await _syncMusic();
    } catch (e) {
      debugPrint('AudioService init failed: $e');
    }
  }

  void play(Sfx sfx) {
    if (!soundEnabled) return;
    final pool = _pools[sfx];
    if (pool == null) return;
    pool.start(volume: sfx == Sfx.click ? 0.5 : 0.8).catchError((Object e) {
      debugPrint('Sfx failed: $e');
      return () async {};
    });
  }

  Future<void> setSoundEnabled(bool value) async {
    soundEnabled = value;
  }

  Future<void> setMusicEnabled(bool value) async {
    musicEnabled = value;
    await _syncMusic();
  }

  /// Uygulama arka plana geçince müziği durdurur.
  Future<void> setAppInForeground(bool value) async {
    _appInForeground = value;
    await _syncMusic();
  }

  Future<void> _syncMusic() async {
    final music = _music;
    if (music == null) return;
    try {
      if (musicEnabled && _appInForeground) {
        await music.resume();
      } else {
        await music.pause();
      }
    } catch (e) {
      debugPrint('Music failed: $e');
    }
  }
}
