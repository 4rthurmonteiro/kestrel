import 'dart:io';

import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  test('the track lock blocks a second run, but not after its owner ended', () async {
    final dir = Directory.systemTemp.createTempSync('kestrel_lock');
    addTearDown(() => dir.deleteSync(recursive: true));
    final lock = await TrackLock.acquire(dir.path);
    await expectLater(TrackLock.acquire(dir.path), throwsA(isA<TrackLockedException>()));
    await lock.release();

    final ended = await Process.start(Platform.resolvedExecutable, ['--version']);
    await ended.exitCode;
    File('${dir.path}/track.lock').writeAsStringSync('${ended.pid} x\n');
    await (await TrackLock.acquire(dir.path)).release();
  }, testOn: '!windows');
}
