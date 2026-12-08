import 'package:audioplayers/audioplayers.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio_catalog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestAudioCache extends AudioCache {
  @override
  Future<String> loadPath(String fileName) async => fileName;
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('mix gain raises both tracks and cues without exceeding full scale', () {
    expect(campusPlaybackVolume(0), 0);
    expect(campusPlaybackVolume(CampusBgmScene.daily.volume),
        closeTo(.2025, 1e-9));
    expect(
        campusPlaybackVolume(CampusSoundCue.enter.volume), closeTo(.33, 1e-9));
    expect(campusPlaybackVolume(CampusSoundCue.softTap.volume),
        closeTo(.2055, 1e-9));
    expect(campusPlaybackVolume(CampusSoundCue.lockedChoiceTap.volume),
        closeTo(.975, 1e-9));
    expect(campusPlaybackVolume(.9), 1);
  });

  test('every catalog audio file can be loaded from the asset bundle',
      () async {
    final files = {
      for (final scene in CampusBgmScene.values) scene.file,
      for (final cue in CampusSoundCue.values) ...[cue.file, ...cue.alternates],
    };
    for (final file in files) {
      final data =
          await rootBundle.load('assets/$campusAudioAssetDirectory$file');
      expect(data.lengthInBytes, greaterThan(0), reason: file);
    }
  });

  test('scene music resumes the daily track and obeys mute and background',
      () async {
    const global = MethodChannel('xyz.luan/audioplayers.global');
    const player = MethodChannel('xyz.luan/audioplayers');
    const globalEvents = MethodChannel('xyz.luan/audioplayers.global/events');
    final messenger = binding.defaultBinaryMessenger;
    final previousCache = AudioCache.instance;
    final playerEvents = <MethodChannel>[];
    final calls = <MethodCall>[];
    AudioCache.instance = _TestAudioCache();
    messenger.setMockMethodCallHandler(global, (_) async => null);
    messenger.setMockMethodCallHandler(globalEvents, (_) async => null);
    addTearDown(() async {
      await CampusAudio.setAppForeground(false);
      AudioCache.instance = previousCache;
      for (final channel in [global, player, globalEvents, ...playerEvents]) {
        messenger.setMockMethodCallHandler(channel, null);
      }
    });

    messenger.setMockMethodCallHandler(player, (call) async {
      calls.add(call);
      final id = call.arguments['playerId'] as String;
      final channel = MethodChannel('xyz.luan/audioplayers/events/$id');
      switch (call.method) {
        case 'create':
          playerEvents.add(channel);
          messenger.setMockMethodCallHandler(channel, (_) async => null);
        case 'setSourceUrl':
        case 'seek':
          final event = call.method == 'seek' ? 'onSeekComplete' : 'onPrepared';
          await messenger.handlePlatformMessage(
            channel.name,
            const StandardMethodCodec().encodeSuccessEnvelope({
              'event': 'audio.$event',
              'value': true,
            }),
            null,
          );
        case 'getCurrentPosition':
          return 4200;
      }
      return null;
    });

    Iterable<String> sources() => calls
        .where((call) => call.method == 'setSourceUrl')
        .map((call) => call.arguments['url'] as String);

    await CampusAudio.ensureBgmStarted();
    CampusAudio.setScene(CampusBgmScene.daily);
    await CampusAudio.ensureBgmStarted();
    expect(sources(), ['audio/bgm_future_juice_daily.flac']);

    CampusAudio.setScene(CampusBgmScene.cafe);
    CampusAudio.setScene(CampusBgmScene.festival);
    await CampusAudio.ensureBgmStarted();
    expect(sources().last, 'audio/bgm_future_juice_festival.flac');
    expect(sources(), isNot(contains('audio/bgm_future_juice_cafe.flac')));

    CampusAudio.setScene(CampusBgmScene.cafe);
    await CampusAudio.ensureBgmStarted();
    expect(sources().last, 'audio/bgm_future_juice_cafe.flac');

    CampusAudio.setScene(CampusBgmScene.daily);
    await CampusAudio.ensureBgmStarted();
    expect(sources().last, 'audio/bgm_future_juice_daily.flac');
    expect(
        calls.where((call) => call.method == 'seek').last.arguments['position'],
        4200);

    await CampusAudio.toggleMute();
    final countWhileMuted = sources().length;
    CampusAudio.setScene(CampusBgmScene.night);
    await CampusAudio.setAppForeground(false);
    await CampusAudio.toggleMute();
    expect(sources().length, countWhileMuted);

    await CampusAudio.setAppForeground(true);
    expect(sources().last, 'audio/bgm_future_juice_night.flac');
  });
}
