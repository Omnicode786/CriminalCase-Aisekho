import "package:audioplayers/audioplayers.dart";

class GameAudio {
  GameAudio._();
  static final GameAudio instance = GameAudio._();

  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _ambience = AudioPlayer();
  final List<AudioPlayer> _effects = <AudioPlayer>[];
  bool enabled = true;
  String? _musicTrack;

  Future<void> start() async {
    if (!enabled) return;
    await _music.setReleaseMode(ReleaseMode.loop);
    await _ambience.setReleaseMode(ReleaseMode.loop);
    await playMusic("Music/noir_background.wav");
    await _ambience.play(AssetSource("SFX/rain_ambience.wav"), volume: 0.22);
  }

  Future<void> playMusic(String asset, {double volume = 0.35}) async {
    if (!enabled || _musicTrack == asset) return;
    _musicTrack = asset;
    await _music.stop();
    await _music.play(AssetSource(asset), volume: volume);
  }

  Future<void> sfx(String asset, {double volume = 0.72}) async {
    if (!enabled) return;
    final player = AudioPlayer();
    _effects.add(player);
    player.onPlayerComplete.listen((_) {
      player.dispose();
      _effects.remove(player);
    });
    await player.play(AssetSource(asset), volume: volume);
  }

  Future<void> setEnabled(bool value) async {
    enabled = value;
    if (enabled) {
      await start();
    } else {
      await _music.stop();
      await _ambience.stop();
      for (final effect in List<AudioPlayer>.from(_effects)) {
        await effect.stop();
        await effect.dispose();
      }
      _effects.clear();
      _musicTrack = null;
    }
  }

  Future<void> dispose() async {
    await _music.dispose();
    await _ambience.dispose();
    for (final effect in _effects) {
      await effect.dispose();
    }
    _effects.clear();
  }
}
