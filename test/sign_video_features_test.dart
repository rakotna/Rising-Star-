import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:rising_star/data/sign_embedding_matcher.dart';
import 'package:rising_star/data/sign_video_features.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keypoint resampling repeats a single frame across the clip', () {
    final frame = Float32List(SignVideoFeatures.keypointValueCount)
      ..[0] = 0.25
      ..[SignVideoFeatures.keypointValueCount - 1] = -0.5;

    final result = SignVideoFeatures.resampleKeypoints([frame]);

    expect(
      result.length,
      SignVideoFeatures.keypointFrameCount *
          SignVideoFeatures.keypointValueCount,
    );
    for (var index = 0; index < SignVideoFeatures.keypointFrameCount; index++) {
      final offset = index * SignVideoFeatures.keypointValueCount;
      expect(result[offset], 0.25);
      expect(result[offset + SignVideoFeatures.keypointValueCount - 1], -0.5);
    }
  });

  test('matcher selects the closest normalized embedding', () {
    final prototypes = Float32List(2 * SignVideoFeatures.embeddingSize)
      ..[0] = 1
      ..[SignVideoFeatures.embeddingSize + 1] = 1;
    final matcher = SignEmbeddingMatcher(
      labels: const ['first', 'second'],
      prototypes: prototypes,
    );
    final query = Float32List(SignVideoFeatures.embeddingSize)
      ..[0] = 0.2
      ..[1] = 0.9;

    expect(matcher.match(query).label, 'second');
  });

  test('video tensor uses RGB channels in CHW order normalized to 0..1', () {
    final frame = img.Image(width: 1, height: 1, numChannels: 3)
      ..setPixelRgb(0, 0, 255, 0, 128);

    final tensor = SignVideoFeatures.videoTensor(
      List<img.Image>.filled(SignVideoFeatures.videoFrameCount, frame),
    );
    final channelSize =
        SignVideoFeatures.videoHeight * SignVideoFeatures.videoWidth;

    expect(tensor[0], 1);
    expect(tensor[channelSize], 0);
    expect(tensor[channelSize * 2], closeTo(128 / 255, 0.0001));
  });

  test('matcher rejects a zero embedding instead of returning a fake match',
      () {
    final matcher = SignEmbeddingMatcher(
      labels: const ['only'],
      prototypes: Float32List(SignVideoFeatures.embeddingSize)..[0] = 1,
    );

    expect(
      () => matcher.match(Float32List(SignVideoFeatures.embeddingSize)),
      throwsFormatException,
    );
  });

  test('bundled sign prototypes load with matching metadata', () async {
    final matcher = await SignEmbeddingMatcher.loadAssets();

    expect(matcher.labels, isNotEmpty);
    expect(
      matcher.prototypes.length,
      matcher.labels.length * SignVideoFeatures.embeddingSize,
    );
  });
}
