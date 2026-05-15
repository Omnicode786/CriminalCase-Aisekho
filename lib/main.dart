import "dart:async";
import "dart:math" as math;

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:shared_preferences/shared_preferences.dart";

import "src/case_data.dart";
import "src/game_audio.dart";
import "src/game_controller.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  final prefs = await SharedPreferences.getInstance();
  final controller = GameController(prefs)..load();
  runApp(CasefileApp(controller: controller));
}

class CasefileApp extends StatefulWidget {
  const CasefileApp({super.key, required this.controller});

  final GameController controller;

  @override
  State<CasefileApp> createState() => _CasefileAppState();
}

class _CasefileAppState extends State<CasefileApp> {
  @override
  void initState() {
    super.initState();
    unawaited(GameAudio.instance.start());
  }

  @override
  void dispose() {
    unawaited(GameAudio.instance.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Casefile: Neon District",
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: CaseColors.voidBlack,
        fontFamily: "Roboto",
        colorScheme: const ColorScheme.dark(
          primary: CaseColors.cyan,
          secondary: CaseColors.magenta,
          surface: CaseColors.panel,
        ),
      ),
      home: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          return GameRoot(controller: widget.controller);
        },
      ),
    );
  }
}

class CaseColors {
  static const Color voidBlack = Color(0xFF050710);
  static const Color panel = Color(0xE60B1020);
  static const Color panelSoft = Color(0xCC11182A);
  static const Color cyan = Color(0xFF29E7FF);
  static const Color magenta = Color(0xFFFF2F7D);
  static const Color violet = Color(0xFF8D6AFF);
  static const Color amber = Color(0xFFFFCA5A);
  static const Color green = Color(0xFF22E7A5);
  static const Color text = Color(0xFFEAF8FF);
  static const Color muted = Color(0xFF8EA1B8);
}

class GameRoot extends StatelessWidget {
  const GameRoot({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        const AnimatedBackdrop(),
        switch (controller.screen) {
          GameScreen.menu => MainMenu(controller: controller),
          GameScreen.caseSelect => CaseSelection(controller: controller),
          GameScreen.exploration => ExplorationScreen(controller: controller),
          GameScreen.inventory => InventoryScreen(controller: controller),
          GameScreen.interrogation => InterrogationScreen(controller: controller),
          GameScreen.board => BoardScreen(controller: controller),
          GameScreen.accusation => AccusationScreen(controller: controller),
          GameScreen.result => ResultScreen(controller: controller),
        },
      ],
    );
  }
}

class AnimatedBackdrop extends StatefulWidget {
  const AnimatedBackdrop({super.key});

  @override
  State<AnimatedBackdrop> createState() => _AnimatedBackdropState();
}

class _AnimatedBackdropState extends State<AnimatedBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: BackdropPainter(_controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class BackdropPainter extends CustomPainter {
  BackdropPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFF050710),
          Color(0xFF10162B),
          Color(0xFF07040B),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    final sweep = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          CaseColors.cyan.withOpacity(0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * (0.18 + 0.64 * t), size.height * 0.16),
        radius: size.shortestSide * 0.6,
      ));
    canvas.drawRect(rect, sweep);

    final rain = Paint()
      ..color = const Color(0x889BEFFF)
      ..strokeWidth = 1.3;
    for (var i = 0; i < 90; i++) {
      final x = (i * 47.0 + t * 180) % (size.width + 80) - 40;
      final y = (i * 83.0 + t * 420) % (size.height + 120) - 60;
      canvas.drawLine(Offset(x, y), Offset(x - 12, y + 42), rain);
    }
  }

  @override
  bool shouldRepaint(covariant BackdropPainter oldDelegate) => oldDelegate.t != t;
}

class MainMenu extends StatelessWidget {
  const MainMenu({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.58,
                    child: SvgPicture.asset(
                      "assets/Environments/main_gallery_hall.svg",
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const Positioned.fill(child: CinematicVignette()),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    NeonBadge(text: "CASE 01"),
                    const SizedBox(height: 18),
                    const Text(
                      "Casefile:\nNeon District",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 46,
                        height: 0.92,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                        color: CaseColors.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "The Midnight Gallery Murder",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: CaseColors.cyan,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          NeonButton(
            icon: Icons.play_arrow_rounded,
            label: "Start Investigation",
            onPressed: () async {
              await GameAudio.instance.sfx("SFX/final_accusation_sting.wav", volume: 0.45);
              await controller.startCaseSelect();
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: GhostButton(
                  icon: Icons.folder_copy_rounded,
                  label: "Continue",
                  onPressed: () => controller.beginCase(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GhostButton(
                  icon: Icons.restart_alt_rounded,
                  label: "Reset",
                  onPressed: () => controller.resetGame(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CaseSelection extends StatelessWidget {
  const CaseSelection({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      showHud: true,
      controller: controller,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            "Select Case",
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: PremiumPanel(
              padding: EdgeInsets.zero,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: SvgPicture.asset(
                      "assets/Environments/main_gallery_hall.svg",
                      fit: BoxFit.cover,
                    ),
                  ),
                  const Positioned.fill(child: CinematicVignette()),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        NeonBadge(text: "PLAYABLE CASE"),
                        const SizedBox(height: 12),
                        const Text(
                          "The Midnight Gallery Murder",
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "A digital artist is found dead under a neon sculpture. Four suspects. One clean lie.",
                          style: TextStyle(
                            color: CaseColors.text,
                            height: 1.35,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        NeonButton(
                          icon: Icons.search_rounded,
                          label: "Enter The Gallery",
                          onPressed: () => controller.beginCase(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ScreenFrame extends StatelessWidget {
  const ScreenFrame({
    super.key,
    required this.child,
    this.showHud = false,
    this.controller,
  });

  final Widget child;
  final bool showHud;
  final GameController? controller;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, 10 + padding.top * 0, 14, 14),
          child: Column(
            children: <Widget>[
              if (showHud && controller != null) ...<Widget>[
                TopHud(controller: controller!),
                const SizedBox(height: 10),
              ],
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class TopHud extends StatelessWidget {
  const TopHud({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return PremiumPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: CaseColors.cyan.withOpacity(0.7)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SvgPicture.asset("assets/Characters/nova_assistant.svg"),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  controller.currentPhase,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: CaseColors.cyan,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: controller.progressPercent / 100,
                    minHeight: 8,
                    backgroundColor: Colors.white.withOpacity(0.08),
                    valueColor: const AlwaysStoppedAnimation<Color>(CaseColors.magenta),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            "${controller.deductionPoints}",
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.psychology_alt_rounded, color: CaseColors.amber, size: 20),
        ],
      ),
    );
  }
}

class ExplorationScreen extends StatefulWidget {
  const ExplorationScreen({super.key, required this.controller});

  final GameController controller;

  @override
  State<ExplorationScreen> createState() => _ExplorationScreenState();
}

class _ExplorationScreenState extends State<ExplorationScreen> {
  Offset _player = const Offset(0.50, 0.78);
  bool _moving = false;

  @override
  void didUpdateWidget(covariant ExplorationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller.currentRoomId != widget.controller.currentRoomId) {
      _player = const Offset(0.50, 0.78);
      _moving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.controller.currentRoom;
    return ScreenFrame(
      showHud: true,
      controller: widget.controller,
      child: Column(
        children: <Widget>[
          Expanded(
            child: PremiumPanel(
              padding: EdgeInsets.zero,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: SvgPicture.asset(room.assetPath, fit: BoxFit.cover),
                  ),
                  const Positioned.fill(child: RoomAtmosphere()),
                  Positioned(
                    left: 14,
                    right: 14,
                    top: 14,
                    child: RoomHeader(room: room, controller: widget.controller),
                  ),
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            for (final exit in exitsForRoom(room.id))
                              ExitHotspot(
                                exit: exit,
                                enabled: !exit.requiresUnlockedRoom ||
                                    widget.controller.isRoomUnlocked(exit.toRoomId),
                                size: constraints.biggest,
                                onTap: () => _travel(exit),
                              ),
                            for (final evidence
                                in widget.controller.availableEvidenceInRoom(room.id))
                              EvidenceHotspot(
                                evidence: evidence,
                                size: constraints.biggest,
                                onTap: () => _inspectEvidence(evidence),
                              ),
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 520),
                              curve: Curves.easeInOutCubic,
                              left: constraints.maxWidth * _player.dx - 34,
                              top: constraints.maxHeight * _player.dy - 92,
                              child: DetectivePawn(moving: _moving),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: NovaHint(text: room.novaHint),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          MainNav(controller: widget.controller),
        ],
      ),
    );
  }

  Future<void> _travel(RoomExit exit) async {
    if (exit.requiresUnlockedRoom && !widget.controller.isRoomUnlocked(exit.toRoomId)) {
      await GameAudio.instance.sfx("SFX/ui_tap.wav", volume: 0.3);
      if (!mounted) return;
      showCaseSnack(context, "Locked", "Nova needs more scene evidence before this route opens.");
      return;
    }
    setState(() {
      _player = Offset(exit.x, exit.y);
      _moving = true;
    });
    await GameAudio.instance.sfx("SFX/footsteps_gallery.wav", volume: 0.45);
    await Future<void>.delayed(const Duration(milliseconds: 520));
    await widget.controller.changeRoom(exit.toRoomId);
  }

  Future<void> _inspectEvidence(EvidenceItem evidence) async {
    setState(() {
      _player = Offset(evidence.x, math.max(0.22, evidence.y - 0.04));
      _moving = true;
    });
    await GameAudio.instance.sfx("SFX/ui_tap.wav", volume: 0.5);
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => EvidenceInspectSheet(
        evidence: evidence,
        onCollect: () async {
          final result = await widget.controller.collectEvidence(evidence.id);
          await GameAudio.instance.sfx(
            result.success ? "SFX/clue_found.wav" : "SFX/ui_tap.wav",
            volume: result.success ? 0.7 : 0.35,
          );
          if (context.mounted) Navigator.of(context).pop();
          if (mounted) {
            showCaseSnack(context, result.title, result.body);
          }
        },
      ),
    );
    if (mounted) setState(() => _moving = false);
  }
}

class RoomHeader extends StatelessWidget {
  const RoomHeader({
    super.key,
    required this.room,
    required this.controller,
  });

  final InvestigationRoom room;
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return PremiumPanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      room.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      room.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: CaseColors.muted, height: 1.25),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              MiniDungeonMap(
                currentRoomId: room.id,
                unlockedRooms: controller.unlockedRooms,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MiniDungeonMap extends StatelessWidget {
  const MiniDungeonMap({
    super.key,
    required this.currentRoomId,
    required this.unlockedRooms,
  });

  final String currentRoomId;
  final Set<String> unlockedRooms;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: "2.5D gallery dungeon routes",
      child: SizedBox(
        width: 92,
        height: 62,
        child: CustomPaint(
          painter: MiniDungeonPainter(currentRoomId, unlockedRooms),
        ),
      ),
    );
  }
}

class MiniDungeonPainter extends CustomPainter {
  const MiniDungeonPainter(this.currentRoomId, this.unlockedRooms);

  final String currentRoomId;
  final Set<String> unlockedRooms;

  @override
  void paint(Canvas canvas, Size size) {
    final nodes = <String, Offset>{
      "gallery": Offset(size.width * 0.50, size.height * 0.50),
      "office": Offset(size.width * 0.18, size.height * 0.22),
      "security": Offset(size.width * 0.82, size.height * 0.22),
      "rooftop": Offset(size.width * 0.82, size.height * 0.78),
      "boardroom": Offset(size.width * 0.18, size.height * 0.78),
    };
    final linePaint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final exit in roomExits.where((e) => nodes.containsKey(e.fromRoomId) && nodes.containsKey(e.toRoomId))) {
      final enabled = unlockedRooms.contains(exit.toRoomId) || !exit.requiresUnlockedRoom;
      linePaint.color = enabled
          ? CaseColors.cyan.withOpacity(0.44)
          : CaseColors.muted.withOpacity(0.18);
      canvas.drawLine(nodes[exit.fromRoomId]!, nodes[exit.toRoomId]!, linePaint);
    }
    for (final entry in nodes.entries) {
      final unlocked = unlockedRooms.contains(entry.key);
      final current = currentRoomId == entry.key;
      canvas.drawCircle(
        entry.value,
        current ? 7 : 5,
        Paint()
          ..color = current
              ? CaseColors.magenta
              : unlocked
                  ? CaseColors.cyan
                  : CaseColors.muted.withOpacity(0.35),
      );
      if (current) {
        canvas.drawCircle(
          entry.value,
          12,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = CaseColors.magenta.withOpacity(0.48),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant MiniDungeonPainter oldDelegate) {
    return oldDelegate.currentRoomId != currentRoomId ||
        oldDelegate.unlockedRooms.length != unlockedRooms.length;
  }
}

class RoomAtmosphere extends StatefulWidget {
  const RoomAtmosphere({super.key});

  @override
  State<RoomAtmosphere> createState() => _RoomAtmosphereState();
}

class _RoomAtmosphereState extends State<RoomAtmosphere>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        painter: RoomAtmospherePainter(_controller.value),
        size: Size.infinite,
      ),
    );
  }
}

class RoomAtmospherePainter extends CustomPainter {
  const RoomAtmospherePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final fog = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Colors.transparent,
          CaseColors.cyan.withOpacity(0.06),
          CaseColors.magenta.withOpacity(0.08),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, fog);

    final flicker = 0.08 + 0.06 * math.sin(t * math.pi * 8);
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.24),
      size.shortestSide * 0.26,
      Paint()..color = CaseColors.magenta.withOpacity(flicker),
    );

    final dust = Paint()..color = Colors.white.withOpacity(0.18);
    for (var i = 0; i < 34; i++) {
      final x = (i * 71.0 + t * 48) % size.width;
      final y = (i * 43.0 + math.sin(t * math.pi * 2 + i) * 14) % size.height;
      canvas.drawCircle(Offset(x, y), 1.2 + (i % 3), dust);
    }
  }

  @override
  bool shouldRepaint(covariant RoomAtmospherePainter oldDelegate) =>
      oldDelegate.t != t;
}

class EvidenceHotspot extends StatelessWidget {
  const EvidenceHotspot({
    super.key,
    required this.evidence,
    required this.size,
    required this.onTap,
  });

  final EvidenceItem evidence;
  final Size size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: size.width * evidence.x - 28,
      top: size.height * evidence.y - 28,
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            final glow = 0.55 + 0.35 * math.sin(value * math.pi * 2);
            return Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: CaseColors.cyan.withOpacity(0.08),
                border: Border.all(color: CaseColors.cyan.withOpacity(glow), width: 2),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: CaseColors.cyan.withOpacity(0.45),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: SvgPicture.asset(evidence.assetPath),
              ),
            );
          },
          onEnd: () {},
        ),
      ),
    );
  }
}

class ExitHotspot extends StatelessWidget {
  const ExitHotspot({
    super.key,
    required this.exit,
    required this.enabled,
    required this.size,
    required this.onTap,
  });

  final RoomExit exit;
  final bool enabled;
  final Size size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: size.width * exit.x - 48,
      top: size.height * exit.y - 28,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Column(
            children: <Widget>[
              Container(
                width: 96,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(21),
                  color: Colors.black.withOpacity(0.48),
                  border: Border.all(
                    color: enabled ? CaseColors.magenta : CaseColors.muted,
                  ),
                  boxShadow: enabled
                      ? <BoxShadow>[
                          BoxShadow(
                            color: CaseColors.magenta.withOpacity(0.36),
                            blurRadius: 16,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  enabled ? Icons.door_sliding_rounded : Icons.lock_rounded,
                  color: enabled ? CaseColors.magenta : CaseColors.muted,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                constraints: const BoxConstraints(maxWidth: 116),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.black.withOpacity(0.52),
                ),
                child: Text(
                  exit.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetectivePawn extends StatelessWidget {
  const DetectivePawn({super.key, required this.moving});

  final bool moving;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: moving ? 1 : 0),
      duration: const Duration(milliseconds: 420),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, -4 * math.sin(value * math.pi)),
          child: child,
        );
      },
      child: SizedBox(
        width: 68,
        height: 98,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned(
              bottom: 2,
              child: Container(
                width: 56,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.45),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
            SvgPicture.asset("assets/Characters/detective_silhouette.svg"),
          ],
        ),
      ),
    );
  }
}

class EvidenceInspectSheet extends StatelessWidget {
  const EvidenceInspectSheet({
    super.key,
    required this.evidence,
    required this.onCollect,
  });

  final EvidenceItem evidence;
  final Future<void> Function() onCollect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 14,
        right: 14,
        bottom: 14 + MediaQuery.of(context).padding.bottom,
      ),
      child: PremiumPanel(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 74,
                  height: 74,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: CaseColors.cyan),
                    color: Colors.black.withOpacity(0.25),
                  ),
                  child: SvgPicture.asset(evidence.assetPath),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        evidence.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "${evidence.type.label}  •  Importance ${evidence.importance}/5",
                        style: const TextStyle(color: CaseColors.amber, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              evidence.description,
              style: const TextStyle(height: 1.42, color: CaseColors.text),
            ),
            const SizedBox(height: 16),
            NeonButton(
              icon: Icons.archive_rounded,
              label: "Collect Evidence",
              onPressed: onCollect,
            ),
          ],
        ),
      ),
    );
  }
}

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      showHud: true,
      controller: controller,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionTitle(
            title: "Evidence Inventory",
            subtitle: "${controller.inventory.length}/15 clues collected",
          ),
          const SizedBox(height: 10),
          Expanded(
            child: controller.inventory.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: "No Evidence Yet",
                    body: "Enter the gallery and inspect glowing objects.",
                  )
                : GridView.builder(
                    itemCount: controller.inventory.length,
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisExtent: 236,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (context, index) {
                      final item = controller.inventory[index];
                      return EvidenceCard(item: item);
                    },
                  ),
          ),
          const SizedBox(height: 10),
          MainNav(controller: controller),
        ],
      ),
    );
  }
}

class EvidenceCard extends StatelessWidget {
  const EvidenceCard({
    super.key,
    required this.item,
    this.selected = false,
    this.onTap,
  });

  final EvidenceItem item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: selected ? CaseColors.cyan.withOpacity(0.15) : CaseColors.panelSoft,
          border: Border.all(
            color: selected ? CaseColors.cyan : CaseColors.cyan.withOpacity(0.28),
            width: selected ? 2 : 1,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: (selected ? CaseColors.cyan : CaseColors.magenta).withOpacity(0.16),
              blurRadius: 18,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: SizedBox(
                width: 76,
                height: 76,
                child: SvgPicture.asset(item.assetPath),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              item.type.label,
              style: const TextStyle(color: CaseColors.amber, fontSize: 12, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                item.description,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: CaseColors.muted, height: 1.24, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InterrogationScreen extends StatefulWidget {
  const InterrogationScreen({super.key, required this.controller});

  final GameController controller;

  @override
  State<InterrogationScreen> createState() => _InterrogationScreenState();
}

class _InterrogationScreenState extends State<InterrogationScreen> {
  final TextEditingController _input = TextEditingController();
  String? _evidenceId;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suspect = widget.controller.selectedSuspect;
    final pressure = widget.controller.pressure[suspect.id] ?? 0;
    final messages = widget.controller.chat[suspect.id] ?? <ChatMessage>[];
    return ScreenFrame(
      showHud: true,
      controller: widget.controller,
      child: Column(
        children: <Widget>[
          SuspectStrip(controller: widget.controller),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              children: <Widget>[
                if (MediaQuery.of(context).size.width > 760) ...<Widget>[
                  SizedBox(
                    width: 260,
                    child: InterrogationProfile(
                      suspect: suspect,
                      pressure: pressure,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: PremiumPanel(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: <Widget>[
                        if (MediaQuery.of(context).size.width <= 760)
                          InterrogationProfile(
                            suspect: suspect,
                            pressure: pressure,
                            compact: true,
                          ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: messages.length + (widget.controller.isTyping ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index >= messages.length) {
                                return const TypingBubble();
                              }
                              return ChatBubble(message: messages[index]);
                            },
                          ),
                        ),
                        EvidencePicker(
                          inventory: widget.controller.inventory,
                          selectedId: _evidenceId,
                          onSelected: (id) => setState(() => _evidenceId = id),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _input,
                                minLines: 1,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText: "Ask a custom question...",
                                  filled: true,
                                  fillColor: Colors.black.withOpacity(0.25),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: CaseColors.cyan.withOpacity(0.35)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: CaseColors.cyan.withOpacity(0.22)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              onPressed: _send,
                              icon: const Icon(Icons.send_rounded),
                              style: IconButton.styleFrom(
                                backgroundColor: CaseColors.magenta,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(54, 54),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          MainNav(controller: widget.controller),
        ],
      ),
    );
  }

  Future<void> _send() async {
    final evidenceId = _evidenceId;
    await GameAudio.instance.sfx("SFX/ui_tap.wav", volume: 0.5);
    final result = await widget.controller.askSuspect(
      _input.text,
      evidenceId: evidenceId,
    );
    _input.clear();
    setState(() => _evidenceId = null);
    await GameAudio.instance.sfx("SFX/message_notification.wav", volume: 0.45);
    if (result.pressureDelta > 8) {
      await GameAudio.instance.sfx("SFX/pressure_rise.wav", volume: 0.45);
    }
    if (result.contradictionId != null && mounted) {
      await GameAudio.instance.sfx("SFX/contradiction_found.wav", volume: 0.75);
      final contradiction = contradictionById(result.contradictionId!);
      showCaseSnack(context, "Contradiction Found", contradiction.summary);
    }
  }
}

class SuspectStrip extends StatelessWidget {
  const SuspectStrip({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 82,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final suspect = suspects[index];
          final selected = suspect.id == controller.selectedSuspectId;
          final pressure = controller.pressure[suspect.id] ?? 0;
          return GestureDetector(
            onTap: () => controller.selectSuspect(suspect.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 190,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: selected ? CaseColors.cyan.withOpacity(0.14) : CaseColors.panelSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? CaseColors.cyan : Colors.white.withOpacity(0.08),
                ),
              ),
              child: Row(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SvgPicture.asset(
                      "${suspect.portraitPrefix}_${emotionForPressure(pressure)}.svg",
                      width: 52,
                      height: 62,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          suspect.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        Text(
                          pressureStageFor(pressure).label,
                          style: const TextStyle(color: CaseColors.amber, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemCount: suspects.length,
      ),
    );
  }
}

class InterrogationProfile extends StatelessWidget {
  const InterrogationProfile({
    super.key,
    required this.suspect,
    required this.pressure,
    this.compact = false,
  });

  final SuspectProfile suspect;
  final int pressure;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final portrait = "${suspect.portraitPrefix}_${emotionForPressure(pressure)}.svg";
    return PremiumPanel(
      padding: EdgeInsets.all(compact ? 10 : 14),
      child: compact
          ? Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SvgPicture.asset(portrait, width: 70, height: 84, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(child: _profileText()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SvgPicture.asset(portrait, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 12),
                _profileText(),
              ],
            ),
    );
  }

  Widget _profileText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          suspect.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        Text(
          suspect.role,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: CaseColors.cyan, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: pressure / 100,
            minHeight: 9,
            backgroundColor: Colors.white.withOpacity(0.08),
            valueColor: AlwaysStoppedAnimation<Color>(
              pressure > 65 ? CaseColors.magenta : CaseColors.amber,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          "Pressure: ${pressureStageFor(pressure).label}",
          style: const TextStyle(color: CaseColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final align = message.isPlayer ? Alignment.centerRight : Alignment.centerLeft;
    final color = message.isPlayer
        ? CaseColors.magenta.withOpacity(0.75)
        : CaseColors.cyan.withOpacity(0.16);
    return Align(
      alignment: align,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(message.isPlayer ? 18 : 4),
            bottomRight: Radius.circular(message.isPlayer ? 4 : 18),
          ),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          crossAxisAlignment:
              message.isPlayer ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              message.speaker,
              style: const TextStyle(fontSize: 11, color: CaseColors.amber, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(message.text, style: const TextStyle(height: 1.32)),
          ],
        ),
      ),
    );
  }
}

class TypingBubble extends StatelessWidget {
  const TypingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.all(8),
        child: Text("Typing...", style: TextStyle(color: CaseColors.cyan)),
      ),
    );
  }
}

class EvidencePicker extends StatelessWidget {
  const EvidencePicker({
    super.key,
    required this.inventory,
    required this.selectedId,
    required this.onSelected,
  });

  final List<EvidenceItem> inventory;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: inventory.isEmpty
          ? const Align(
              alignment: Alignment.centerLeft,
              child: Text("Collect evidence to present contradictions.", style: TextStyle(color: CaseColors.muted)),
            )
          : ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: inventory.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = inventory[index];
                final selected = selectedId == item.id;
                return ChoiceChip(
                  selected: selected,
                  label: Text(item.name),
                  avatar: SizedBox(width: 24, height: 24, child: SvgPicture.asset(item.assetPath)),
                  selectedColor: CaseColors.cyan.withOpacity(0.28),
                  backgroundColor: Colors.black.withOpacity(0.22),
                  side: BorderSide(color: selected ? CaseColors.cyan : Colors.white.withOpacity(0.12)),
                  onSelected: (_) => onSelected(selected ? null : item.id),
                );
              },
            ),
    );
  }
}

class BoardScreen extends StatelessWidget {
  const BoardScreen({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      showHud: true,
      controller: controller,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionTitle(
            title: "Investigation Board",
            subtitle: "Pin evidence, compare alibis, and build the final theory.",
          ),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth > 820;
                if (wide) {
                  return Row(
                    children: <Widget>[
                      Expanded(flex: 5, child: BoardCanvas(controller: controller)),
                      const SizedBox(width: 10),
                      Expanded(flex: 4, child: BoardSidePanel(controller: controller)),
                    ],
                  );
                }
                return Column(
                  children: <Widget>[
                    Expanded(flex: 5, child: BoardCanvas(controller: controller)),
                    const SizedBox(height: 10),
                    Expanded(flex: 4, child: BoardSidePanel(controller: controller)),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          MainNav(controller: controller),
        ],
      ),
    );
  }
}

class BoardCanvas extends StatelessWidget {
  const BoardCanvas({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return PremiumPanel(
      padding: EdgeInsets.zero,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: SvgPicture.asset(
              "assets/Environments/detective_board_room.svg",
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: BoardStringPainter(controller.boardLinks),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1.55,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: <Widget>[
                  for (final suspect in suspects)
                    BoardSuspectCard(
                      suspect: suspect,
                      linked: controller.boardLinks[suspect.id] ?? <String>{},
                      pressure: controller.pressure[suspect.id] ?? 0,
                      onTap: () => controller.linkBoardEvidenceToSuspect(suspect.id),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BoardStringPainter extends CustomPainter {
  const BoardStringPainter(this.links);
  final Map<String, Set<String>> links;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CaseColors.magenta.withOpacity(0.45)
      ..strokeWidth = 2.5;
    final anchors = <String, Offset>{
      "victor": Offset(size.width * 0.28, size.height * 0.24),
      "mira": Offset(size.width * 0.72, size.height * 0.24),
      "rayan": Offset(size.width * 0.28, size.height * 0.70),
      "elias": Offset(size.width * 0.72, size.height * 0.70),
    };
    final center = Offset(size.width * 0.5, size.height * 0.5);
    for (final entry in links.entries) {
      final anchor = anchors[entry.key] ?? center;
      for (var i = 0; i < entry.value.length; i++) {
        canvas.drawLine(anchor, center.translate((i - 1) * 18, (i % 2) * 12), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant BoardStringPainter oldDelegate) => true;
}

class BoardSuspectCard extends StatelessWidget {
  const BoardSuspectCard({
    super.key,
    required this.suspect,
    required this.linked,
    required this.pressure,
    required this.onTap,
  });

  final SuspectProfile suspect;
  final Set<String> linked;
  final int pressure;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.56),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: CaseColors.cyan.withOpacity(0.24)),
        ),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SvgPicture.asset(
                "${suspect.portraitPrefix}_${emotionForPressure(pressure)}.svg",
                width: 56,
                height: 72,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    suspect.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    "${linked.length} linked clues",
                    style: const TextStyle(color: CaseColors.amber, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: linked.take(4).map((id) {
                      final item = evidenceById(id);
                      return SizedBox(
                        width: 22,
                        height: 22,
                        child: SvgPicture.asset(item.assetPath),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BoardSidePanel extends StatelessWidget {
  const BoardSidePanel({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return PremiumPanel(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            "Evidence Pins",
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: controller.inventory.isEmpty
                ? const EmptyState(
                    icon: Icons.push_pin_rounded,
                    title: "No Pins",
                    body: "Collect evidence and return to the board.",
                  )
                : ListView.separated(
                    itemCount: controller.inventory.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = controller.inventory[index];
                      final selected = controller.selectedBoardEvidenceId == item.id;
                      return EvidencePinTile(
                        item: item,
                        selected: selected,
                        onTap: () => controller.selectBoardEvidence(item.id),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          if (controller.foundContradictions.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: controller.foundContradictions
                  .map(contradictionById)
                  .map((c) => NeonBadge(text: c.title.toUpperCase()))
                  .toList(),
            ),
          const SizedBox(height: 10),
          NeonButton(
            icon: Icons.gavel_rounded,
            label: controller.finaleUnlocked ? "Start Final Accusation" : "Finale Locked",
            onPressed: controller.finaleUnlocked
                ? () => controller.openScreen(GameScreen.accusation)
                : null,
          ),
        ],
      ),
    );
  }
}

class EvidencePinTile extends StatelessWidget {
  const EvidencePinTile({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final EvidenceItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? CaseColors.cyan.withOpacity(0.17) : Colors.white.withOpacity(0.05),
          border: Border.all(color: selected ? CaseColors.cyan : Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: <Widget>[
            SizedBox(width: 40, height: 40, child: SvgPicture.asset(item.assetPath)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccusationScreen extends StatefulWidget {
  const AccusationScreen({super.key, required this.controller});

  final GameController controller;

  @override
  State<AccusationScreen> createState() => _AccusationScreenState();
}

class _AccusationScreenState extends State<AccusationScreen> {
  String? _message;

  @override
  void initState() {
    super.initState();
    unawaited(GameAudio.instance.playMusic("Music/confrontation_music.wav", volume: 0.48));
  }

  @override
  Widget build(BuildContext context) {
    final chosen = widget.controller.finalSuspectId;
    return ScreenFrame(
      showHud: true,
      controller: widget.controller,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionTitle(
            title: "Final Accusation",
            subtitle: chosen == null
                ? "Choose the killer. Then prove motive, opportunity, and method."
                : "Accusing ${suspectById(chosen).name}",
          ),
          const SizedBox(height: 10),
          Expanded(
            child: PremiumPanel(
              padding: const EdgeInsets.all(14),
              child: chosen == null ? _chooseSuspect() : _argumentBattle(chosen),
            ),
          ),
          const SizedBox(height: 10),
          MainNav(controller: widget.controller),
        ],
      ),
    );
  }

  Widget _chooseSuspect() {
    return GridView.builder(
      itemCount: suspects.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 250,
        mainAxisExtent: 320,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        final suspect = suspects[index];
        final pressure = widget.controller.pressure[suspect.id] ?? 0;
        return GestureDetector(
          onTap: () async {
            await GameAudio.instance.sfx("SFX/final_accusation_sting.wav", volume: 0.65);
            await widget.controller.startAccusation(suspect.id);
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: CaseColors.panelSoft,
              border: Border.all(color: CaseColors.magenta.withOpacity(0.45)),
            ),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SvgPicture.asset(
                      "${suspect.portraitPrefix}_${emotionForPressure(pressure)}.svg",
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  suspect.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(suspect.role, style: const TextStyle(color: CaseColors.cyan)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _argumentBattle(String suspectId) {
    final suspect = suspectById(suspectId);
    final roundIndex =
        widget.controller.finalRoundIndex.clamp(0, finalRounds.length - 1) as int;
    final round = finalRounds[roundIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SvgPicture.asset(
                "${suspect.portraitPrefix}_${emotionForPressure(widget.controller.pressure[suspect.id] ?? 0)}.svg",
                width: 88,
                height: 110,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(round.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text(round.prompt, style: const TextStyle(color: CaseColors.text, height: 1.35)),
                  const SizedBox(height: 8),
                  Text(
                    "Failures: ${widget.controller.finalFailures}/3",
                    style: const TextStyle(color: CaseColors.amber, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_message != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.black.withOpacity(0.28),
              border: Border.all(color: CaseColors.cyan.withOpacity(0.24)),
            ),
            child: Text(_message!, style: const TextStyle(height: 1.35)),
          ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            itemCount: widget.controller.inventory.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 210,
              mainAxisExtent: 236,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final item = widget.controller.inventory[index];
              return GestureDetector(
                onTap: () => _answer(item.id),
                child: EvidenceCard(item: item),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _answer(String evidenceId) async {
    final result = await widget.controller.answerFinalRound(evidenceId);
    await GameAudio.instance.sfx(
      result.success ? "SFX/clue_found.wav" : "SFX/contradiction_found.wav",
      volume: result.success ? 0.62 : 0.48,
    );
    if (mounted) {
      setState(() => _message = result.message);
    }
  }
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    unawaited(GameAudio.instance.playMusic(
      controller.caseSolved ? "Music/victory_theme.wav" : "Music/noir_background.wav",
      volume: controller.caseSolved ? 0.55 : 0.35,
    ));
    return ScreenFrame(
      showHud: true,
      controller: controller,
      child: PremiumPanel(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned.fill(
                    child: SvgPicture.asset(
                      controller.caseSolved
                          ? "assets/UI/case_solved_screen.svg"
                          : "assets/UI/final_accusation_screen.svg",
                      fit: BoxFit.contain,
                    ),
                  ),
                  const Positioned.fill(child: CinematicVignette()),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        controller.caseSolved
                            ? Icons.verified_rounded
                            : Icons.report_problem_rounded,
                        color: controller.caseSolved ? CaseColors.green : CaseColors.amber,
                        size: 74,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        controller.resultTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 14),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Text(
                          controller.resultSummary,
                          textAlign: TextAlign.center,
                          style: const TextStyle(height: 1.45, color: CaseColors.text),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (controller.caseSolved)
              NeonButton(
                icon: Icons.home_rounded,
                label: "Return To Main Menu",
                onPressed: () => controller.openScreen(GameScreen.menu),
              )
            else
              NeonButton(
                icon: Icons.replay_rounded,
                label: "Retry Final Confrontation",
                onPressed: controller.retryFinale,
              ),
          ],
        ),
      ),
    );
  }
}

class MainNav extends StatelessWidget {
  const MainNav({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final items = <_NavItem>[
      _NavItem(Icons.explore_rounded, "Scene", GameScreen.exploration),
      _NavItem(Icons.inventory_2_rounded, "Evidence", GameScreen.inventory),
      _NavItem(Icons.chat_bubble_rounded, "Talk", GameScreen.interrogation),
      _NavItem(Icons.hub_rounded, "Board", GameScreen.board),
      _NavItem(Icons.gavel_rounded, "Accuse", GameScreen.accusation),
    ];
    return PremiumPanel(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: items.map((item) {
          final active = controller.screen == item.screen;
          return Expanded(
            child: Tooltip(
              message: item.label,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (item.screen == GameScreen.accusation && !controller.finaleUnlocked) {
                    showCaseSnack(
                      context,
                      "Finale Locked",
                      "Trap Victor's alibi and collect the money trail before accusing.",
                    );
                    return;
                  }
                  if (item.screen == GameScreen.exploration && controller.currentRoomId == "boardroom") {
                    controller.changeRoom("gallery");
                  } else {
                    controller.openScreen(item.screen);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: active ? CaseColors.cyan.withOpacity(0.17) : Colors.transparent,
                    border: Border.all(
                      color: active ? CaseColors.cyan : Colors.transparent,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        item.icon,
                        color: active ? CaseColors.cyan : CaseColors.muted,
                        size: 21,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: active ? CaseColors.text : CaseColors.muted,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.label, this.screen);
  final IconData icon;
  final String label;
  final GameScreen screen;
}

class PremiumPanel extends StatelessWidget {
  const PremiumPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: CaseColors.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: CaseColors.cyan.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class NeonButton extends StatelessWidget {
  const NeonButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed == null
          ? null
          : () {
              unawaited(GameAudio.instance.sfx("SFX/ui_tap.wav", volume: 0.45));
              onPressed!();
            },
      icon: Icon(icon),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: CaseColors.magenta,
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.white.withOpacity(0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () {
        unawaited(GameAudio.instance.sfx("SFX/ui_tap.wav", volume: 0.35));
        onPressed();
      },
      icon: Icon(icon),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        foregroundColor: CaseColors.cyan,
        side: BorderSide(color: CaseColors.cyan.withOpacity(0.42)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class NeonBadge extends StatelessWidget {
  const NeonBadge({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: CaseColors.cyan.withOpacity(0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: CaseColors.cyan.withOpacity(0.55)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: CaseColors.cyan,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: CaseColors.muted, height: 1.3),
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: PremiumPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 54, color: CaseColors.cyan),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CaseColors.muted, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}

class NovaHint extends StatelessWidget {
  const NovaHint({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return PremiumPanel(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SvgPicture.asset(
              "assets/Characters/nova_assistant.svg",
              width: 46,
              height: 52,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(height: 1.28, color: CaseColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

class CinematicVignette extends StatelessWidget {
  const CinematicVignette({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: 1.12,
          colors: <Color>[
            Colors.transparent,
            Colors.black.withOpacity(0.38),
            Colors.black.withOpacity(0.78),
          ],
          stops: const <double>[0.2, 0.68, 1],
        ),
      ),
    );
  }
}

void showCaseSnack(BuildContext context, String title, String body) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: CaseColors.panel,
      margin: const EdgeInsets.all(14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: CaseColors.cyan.withOpacity(0.35)),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: CaseColors.cyan)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(height: 1.3)),
        ],
      ),
    ),
  );
}
