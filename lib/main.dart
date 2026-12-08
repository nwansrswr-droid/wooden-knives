import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const WoodenKnivesApp());
}

class KnifeSkin {
  final int id;
  final String name;
  final int unlockLevel;
  final Color? tintColor;
  final List<Color> glowColors;

  const KnifeSkin({
    required this.id,
    required this.name,
    required this.unlockLevel,
    this.tintColor,
    required this.glowColors,
  });
}

const List<KnifeSkin> kKnifeSkins = [
  KnifeSkin(
    id: 0,
    name: 'Classic Steel',
    unlockLevel: 1,
    tintColor: null,
    glowColors: [Colors.white70, Colors.grey],
  ),
  KnifeSkin(
    id: 1,
    name: 'Emerald Edge',
    unlockLevel: 3,
    tintColor: Color(0xFF00E676),
    glowColors: [Color(0xFF00E676), Color(0xFF1B5E20)],
  ),
  KnifeSkin(
    id: 2,
    name: 'Royal Gold',
    unlockLevel: 6,
    tintColor: Color(0xFFFFD54F),
    glowColors: [Color(0xFFFFD54F), Color(0xFFFF6F00)],
  ),
  KnifeSkin(
    id: 3,
    name: 'Crimson Fury',
    unlockLevel: 9,
    tintColor: Color(0xFFFF5252),
    glowColors: [Color(0xFFFF5252), Color(0xFFB71C1C)],
  ),
  KnifeSkin(
    id: 4,
    name: 'Frost Bite',
    unlockLevel: 12,
    tintColor: Color(0xFF40C4FF),
    glowColors: [Color(0xFF40C4FF), Color(0xFF01579B)],
  ),
  KnifeSkin(
    id: 5,
    name: 'Shadow Amethyst',
    unlockLevel: 15,
    tintColor: Color(0xFFE040FB),
    glowColors: [Color(0xFFE040FB), Color(0xFF4A148C)],
  ),
  KnifeSkin(
    id: 6,
    name: 'Solar Flare',
    unlockLevel: 18,
    tintColor: Color(0xFFFF9100),
    glowColors: [Color(0xFFFF9100), Color(0xFFE65100)],
  ),
  KnifeSkin(
    id: 7,
    name: 'Dragon Relic',
    unlockLevel: 22,
    tintColor: Color(0xFF64FFDA),
    glowColors: [Color(0xFF64FFDA), Color(0xFFFFD740)],
  ),
];

class WoodenKnivesApp extends StatelessWidget {
  const WoodenKnivesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wood Power Knives',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late WoodenKnivesGame _game;
  int _level = 1;
  int _maxLevelReached = 1;
  int _score = 0;
  int _bestScore = 0;
  int _gems = 0;
  int _knivesLeft = 5;
  int _selectedSkinIndex = 0;
  bool _isGameOver = false;
  bool _isStarted = false;
  bool _soundEnabled = true;
  String? _unlockBannerText;

  @override
  void initState() {
    super.initState();
    _game = WoodenKnivesGame(
      onStateChanged: (level, score, gems, knivesLeft, isGameOver) {
        if (!mounted) return;
        setState(() {
          if (level > _maxLevelReached) {
            _maxLevelReached = level;
            _checkNewUnlock(level);
          }
          if (score > _bestScore) {
            _bestScore = score;
          }
          _level = level;
          _score = score;
          _gems = gems;
          _knivesLeft = knivesLeft;
          _isGameOver = isGameOver;
        });
      },
    );
    _loadProgress();
  }

  void _checkNewUnlock(int newLevel) {
    for (final skin in kKnifeSkins) {
      if (skin.unlockLevel == newLevel) {
        _unlockBannerText = 'NEW BLADE UNLOCKED: ${skin.name.toUpperCase()}!';
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _unlockBannerText = null);
        });
        break;
      }
    }
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _level = prefs.getInt('level') ?? 1;
      _maxLevelReached = prefs.getInt('maxLevel') ?? _level;
      _bestScore = prefs.getInt('bestScore') ?? 0;
      _gems = prefs.getInt('gems') ?? 0;
      _selectedSkinIndex = prefs.getInt('selectedSkin') ?? 0;
      _soundEnabled = prefs.getBool('soundEnabled') ?? true;
    });
    _game.setInitialProgress(
      _level,
      _maxLevelReached,
      _bestScore,
      _gems,
      _selectedSkinIndex,
      _soundEnabled,
    );
  }

  Future<void> _selectSkin(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selectedSkin', index);
    setState(() => _selectedSkinIndex = index);
    _game.changeSkin(index);
  }

  Future<void> _toggleSound() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _soundEnabled = !_soundEnabled);
    await prefs.setBool('soundEnabled', _soundEnabled);
    _game.soundEnabled = _soundEnabled;
  }

  void _openArmorySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E140C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'BLADE ARMORY',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.amber,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Reach higher stages to unlock legendary blades',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.7)),
                  ),
                  const SizedBox(height: 18),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      childAspectRatio: 0.78,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: kKnifeSkins.length,
                    itemBuilder: (context, index) {
                      final skin = kKnifeSkins[index];
                      final isUnlocked = _maxLevelReached >= skin.unlockLevel;
                      final isSelected = _selectedSkinIndex == index;

                      return GestureDetector(
                        onTap: isUnlocked
                            ? () {
                                _selectSkin(index);
                                setModalState(() {});
                              }
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.amber.withOpacity(0.22)
                                : Colors.black.withOpacity(0.45),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.amber
                                  : (isUnlocked ? Colors.white24 : Colors.white10),
                              width: isSelected ? 2.2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Opacity(
                                    opacity: isUnlocked ? 1.0 : 0.25,
                                    child: ColorFiltered(
                                      colorFilter: skin.tintColor != null
                                          ? ColorFilter.mode(
                                              skin.tintColor!.withOpacity(0.55),
                                              BlendMode.srcATop,
                                            )
                                          : const ColorFilter.mode(
                                              Colors.transparent,
                                              BlendMode.dst,
                                            ),
                                      child: Image.asset('knife_1.png', fit: BoxFit.contain),
                                    ),
                                  ),
                                ),
                              ),
                              if (isUnlocked)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text(

