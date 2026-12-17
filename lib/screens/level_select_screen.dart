import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/data/level_repository.dart';
import '../core/data/product_repository.dart';
import '../core/l10n/strings.dart';
import '../models/level_data.dart';
import '../models/progression.dart';
import '../widgets/buff_picker.dart';
import '../widgets/star_road.dart';
import '../widgets/ui/game_background.dart';
import '../widgets/ui/panel.dart';
import '../widgets/ui/pixel_image.dart';
import '../widgets/ui/screen_header.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  bool _loading = true;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    await context.read<GameController>().loadLevelProgress();
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _selectLevel(int level) async {
    // Çift dokunuşta iki oyun ekranı açılmasın.
    if (_starting) return;

    final controller = context.read<GameController>();
    if (level > controller.highestUnlockedLevel) return;

    _starting = true;
    controller.playClick();
    await controller.startSelectedLevel(level);

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );

    _starting = false;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final controller = context.watch<GameController>();
    final total = LevelRepository.levels.length;
    final unlocked = controller.highestUnlockedLevel;

    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: s.levels),
              if (_loading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            children: [
                              _ProgressPanel(
                                unlocked: unlocked,
                                total: total,
                                stars: controller.totalStars,
                              ),
                              const SizedBox(height: 12),
                              StarRoad(maxStars: total * 3),
                              const SizedBox(height: 12),
                              const BuffPicker(),
                            ],
                          ),
                        ),
                      ),
                      for (final chapter in Chapters.all) ...[
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                          sliver: SliverToBoxAdapter(
                            child: _ChapterHeader(
                              chapter: chapter,
                              number: Chapters.all.indexOf(chapter) + 1,
                              reached: unlocked >= chapter.firstLevel,
                              stars: [
                                for (
                                  var l = chapter.firstLevel;
                                  l <= chapter.lastLevel;
                                  l++
                                )
                                  controller.levelStars[l] ?? 0,
                              ].fold(0, (a, b) => a + b),
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                          sliver: SliverGrid.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 5,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 0.68,
                                ),
                            itemCount: chapter.levelCount,
                            itemBuilder: (context, index) {
                              final level = chapter.firstLevel + index;
                              final data = LevelRepository.levels[level - 1];

                              return _LevelCard(
                                data: data,
                                chapter: chapter,
                                unlocked: level <= unlocked,
                                current: level == unlocked,
                                stars: controller.levelStars[level] ?? 0,
                                onTap: level <= unlocked
                                    ? () => _selectLevel(level)
                                    : null,
                              );
                            },
                          ),
                        ),
                      ],
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  final int unlocked;
  final int total;
  final int stars;

  const _ProgressPanel({
    required this.unlocked,
    required this.total,
    required this.stars,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    return Panel(
      child: Row(
        children: [
          const Icon(Icons.flag_rounded, color: AppColors.primary, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.levelsUnlocked(unlocked, total),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.accentDark,
                      size: 20,
                    ),
                    Text(
                      s.starsTotal(stars, total * 3),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: unlocked / total,
                    minHeight: 10,
                    color: AppColors.primary,
                    backgroundColor: AppColors.cardBorder,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final LevelData data;
  final Chapter chapter;
  final bool unlocked;
  final bool current;
  final int stars;
  final VoidCallback? onTap;

  const _LevelCard({
    required this.data,
    required this.chapter,
    required this.unlocked,
    required this.current,
    required this.stars,
    required this.onTap,
  });

  /// Bu levelde ilk kez açılan ürün (kartı süslemek için).
  String? get _newProductImage {
    for (final p in ProductRepository.products) {
      if (p.unlockLevel == data.level) return p.imagePath;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    final Color bg;
    final Color border;
    final Color numberColor;

    if (!unlocked) {
      bg = const Color(0xFFEDE3D6);
      border = const Color(0xFFD9CBB8);
      numberColor = AppColors.inkMuted;
    } else if (current) {
      bg = AppColors.card;
      border = chapter.awning;
      numberColor = chapter.awningDark;
    } else {
      bg = AppColors.card;
      border = AppColors.cardBorder;
      numberColor = AppColors.ink;
    }

    final image = _newProductImage;

    // Yeni mekaniği tanıtan levelde etiket.
    final String? tag;
    final Color tagColor;
    if (data.level == Unlockable.patience.level) {
      tag = s.patienceTag;
      tagColor = AppColors.info;
    } else if (data.level == Unlockable.vip.level) {
      tag = s.vipTag;
      tagColor = AppColors.accentDark;
    } else if (data.level == Unlockable.rushHour.level) {
      tag = s.rushTag;
      tagColor = AppColors.danger;
    } else {
      tag = null;
      tagColor = Colors.transparent;
    }

    return Semantics(
      button: unlocked,
      label: unlocked
          ? 'Level ${data.level}, $stars/3'
          : 'Level ${data.level}, ${s.locked}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border, width: current ? 3 : 2),
            boxShadow: unlocked
                ? [
                    BoxShadow(
                      color:
                          (current
                                  ? chapter.awningDark
                                  : AppColors.shelfWoodDark)
                              .withValues(alpha: current ? 0.35 : 0.12),
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        '${data.level}',
                        style: TextStyle(
                          fontSize: 21,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          color: numberColor,
                        ),
                      ),
                      if (!unlocked)
                        const Icon(
                          Icons.lock_rounded,
                          color: AppColors.inkMuted,
                          size: 22,
                        )
                      else if (image != null)
                        PixelImage(image, width: 26, height: 26)
                      else
                        Icon(
                          data.hasPatience
                              ? Icons.hourglass_bottom_rounded
                              : Icons.storefront_rounded,
                          size: 22,
                          color: AppColors.inkSoft,
                        ),
                      // Yıldız sisteminden önce bitirilmiş leveller: tik.
                      if (unlocked && stars == 0 && !current)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                          size: 16,
                        )
                      else if (unlocked)
                        _MiniStars(stars: stars)
                      else
                        Text(
                          s.locked,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: AppColors.inkMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (tag != null && unlocked)
                Positioned(
                  top: -7,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      color: tagColor,
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              if (current)
                Positioned(
                  bottom: -7,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      color: chapter.awning,
                      child: Text(
                        s.next,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStars extends StatelessWidget {
  final int stars;

  const _MiniStars({required this.stars});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            Icons.star_rounded,
            size: 13,
            color: i < stars ? AppColors.accentDark : AppColors.cardBorder,
          ),
      ],
    );
  }
}

/// Bölüm başlığı: bölüm renginde küçük tente + tabela.
class _ChapterHeader extends StatelessWidget {
  final Chapter chapter;
  final int number;
  final bool reached;
  final int stars;

  const _ChapterHeader({
    required this.chapter,
    required this.number,
    required this.reached,
    required this.stars,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final color = reached ? chapter.awning : const Color(0xFFBFAF9C);
    final dark = reached ? chapter.awningDark : const Color(0xFF9A8B79);

    return Column(
      children: [
        Awning(height: 20, color: color, stripes: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
          decoration: BoxDecoration(
            color: reached ? AppColors.card : const Color(0xFFEDE3D6),
            border: Border(
              left: BorderSide(color: dark, width: 3),
              right: BorderSide(color: dark, width: 3),
              bottom: BorderSide(color: dark, width: 3),
            ),
          ),
          child: Row(
            children: [
              Icon(chapter.icon, color: dark, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.chapterNumber(number),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: dark,
                      ),
                    ),
                    Text(
                      s.chapterName(chapter.id),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      reached
                          ? s.chapterHint(chapter.id)
                          : s.unlocksAt(chapter.firstLevel),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.inkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (reached) ...[
                const Icon(
                  Icons.star_rounded,
                  color: AppColors.accentDark,
                  size: 18,
                ),
                Text(
                  '$stars/${chapter.levelCount * 3}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ] else
                const Icon(Icons.lock_rounded, color: AppColors.inkMuted),
            ],
          ),
        ),
      ],
    );
  }
}
