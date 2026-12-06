import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'sign_video_features.dart';

class SignEmbeddingMatch {
  final String label;
  final double similarity;

  const SignEmbeddingMatch({required this.label, required this.similarity});
}

class SignEmbeddingMatcher {
  final List<String> labels;
  final Float32List prototypes;

  SignEmbeddingMatcher({
    required this.labels,
    required this.prototypes,
  }) {
    if (labels.isEmpty) {
      throw ArgumentError.value(labels, 'labels', 'Must not be empty.');
    }
    if (prototypes.length != labels.length * SignVideoFeatures.embeddingSize) {
      throw ArgumentError.value(
        prototypes.length,
        'prototypes.length',
        'Prototype data does not match the label count.',
      );
    }
  }

  static Future<SignEmbeddingMatcher> loadAssets() async {
    final metadata = jsonDecode(
      await rootBundle.loadString('assets/models/sign_labels.json'),
    );
    if (metadata is! Map<String, dynamic> ||
        metadata['featureVersion'] != SignVideoFeatures.featureVersion ||
        metadata['embeddingSize'] != SignVideoFeatures.embeddingSize ||
        metadata['labels'] is! List) {
      throw const FormatException('Invalid sign prototype metadata.');
    }
    final labels = (metadata['labels'] as List)
        .map((label) {
          if (label is! String || label.isEmpty) {
            throw const FormatException('Invalid sign prototype label.');
          }
          return label;
        })
        .toList(growable: false);
    final data = await rootBundle.load('assets/models/sign_prototypes.bin');
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final expectedByteCount =
        labels.length * SignVideoFeatures.embeddingSize * Float32List.bytesPerElement;
    if (bytes.length != expectedByteCount) {
      throw FormatException(
        'Expected $expectedByteCount bytes of sign prototypes, found ${bytes.length}.',
      );
    }
    final view = ByteData.sublistView(bytes);
    final prototypes = Float32List(labels.length * SignVideoFeatures.embeddingSize);
    for (var i = 0; i < prototypes.length; i++) {
      prototypes[i] = view.getFloat32(i * Float32List.bytesPerElement, Endian.little);
    }
    return SignEmbeddingMatcher(labels: labels, prototypes: prototypes);
  }

  SignEmbeddingMatch match(Float32List embedding) {
    if (embedding.length != SignVideoFeatures.embeddingSize) {
      throw ArgumentError.value(
        embedding.length,
        'embedding.length',
        'Expected ${SignVideoFeatures.embeddingSize} embedding values.',
      );
    }
    final queryNorm = _norm(embedding, 0);
    if (!queryNorm.isFinite || queryNorm == 0) {
      throw const FormatException('The model returned an invalid embedding.');
    }

    var bestIndex = -1;
    var bestSimilarity = double.negativeInfinity;
    for (var index = 0; index < labels.length; index++) {
      final offset = index * SignVideoFeatures.embeddingSize;
      final prototypeNorm = _norm(prototypes, offset);
      if (!prototypeNorm.isFinite || prototypeNorm == 0) continue;
      var dot = 0.0;
      for (var i = 0; i < SignVideoFeatures.embeddingSize; i++) {
        dot += embedding[i] * prototypes[offset + i];
      }
      final similarity = dot / (queryNorm * prototypeNorm);
      if (similarity > bestSimilarity) {
        bestIndex = index;
        bestSimilarity = similarity;
      }
    }
    if (bestIndex < 0) {
      throw const FormatException('No valid sign prototypes were found.');
    }
    return SignEmbeddingMatch(
      label: labels[bestIndex],
      similarity: bestSimilarity,
    );
  }

  static double _norm(Float32List values, int offset) {
    var sum = 0.0;
    for (var i = 0; i < SignVideoFeatures.embeddingSize; i++) {
      sum += math.pow(values[offset + i], 2).toDouble();
    }
    return math.sqrt(sum);
  }
}
