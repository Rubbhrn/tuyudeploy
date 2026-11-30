import 'package:flutter_test/flutter_test.dart';
import 'package:tuyu/core/services/background_music_service.dart';

void main() {
  test('starts once, loops, and responds to the music preference', () async {
    final player = _FakeBackgroundMusicPlayer();
    final service = BackgroundMusicService.forTesting(player);

    await service.initAndPlay();
    await service.initAndPlay();
    expect(player.calls, ['play', 'loop', 'volume:0.25']);

    await service.setEnabled(false);
    expect(player.calls.last, 'pause');
    await service.setEnabled(true);
    expect(player.calls.last, 'resume');
    expect(player.calls.where((call) => call == 'play'), hasLength(1));
  });

  test('does not start while disabled and starts when enabled', () async {
    final player = _FakeBackgroundMusicPlayer();
    final service = BackgroundMusicService.forTesting(player);

    await service.setEnabled(false);
    await service.initAndPlay();
    expect(player.calls, isEmpty);

    await service.setEnabled(true);
    expect(player.calls.first, 'play');
  });

  test(
    'pauses for another activity and respects a disabled preference',
    () async {
      final player = _FakeBackgroundMusicPlayer();
      final service = BackgroundMusicService.forTesting(player);
      await service.initAndPlay();

      await service.pauseForOtherAudio();
      await service.setEnabled(false);
      await service.resumeAfterOtherAudio();
      expect(player.calls.where((call) => call == 'resume'), isEmpty);

      await service.setEnabled(true);
      await service.resumeAfterOtherAudio();
      expect(player.calls.last, 'resume');
    },
  );
}

class _FakeBackgroundMusicPlayer implements BackgroundMusicPlayer {
  final calls = <String>[];

  @override
  Future<void> play() async => calls.add('play');

  @override
  Future<void> setLooping() async => calls.add('loop');

  @override
  Future<void> setVolume(double volume) async => calls.add('volume:$volume');

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> resume() async => calls.add('resume');

  @override
  Future<void> stop() async => calls.add('stop');
}
