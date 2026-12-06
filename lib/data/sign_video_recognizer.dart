import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:image/image.dart' as img;
import 'package:mediapipe_vision/mediapipe_vision.dart';

import 'sign_embedding_matcher.dart';
import 'sign_video_features.dart';

class SignVideoRecognizer extends ChangeNotifier {
  static const _modelAsset =
      'model(video+sign(.npz) sortie texte)/signe_fusion.onnx';
  static const _frameInterval = Duration(milliseconds: 120);

  CameraController? cameraController;
  OrtSession? _session;
  HolisticLandmarker? _landmarker;
  SignEmbeddingMatcher? _matcher;
  final List<Float32List> _keypointFrames = [];
  final List<img.Image> _videoFrames = [];
  final List<String> recognizedWords = [];
  final Stopwatch _videoClock = Stopwatch();
  DateTime? _lastFrameAt;
  int _lastTimestamp = -1;
  bool _processingFrame = false;
  bool _isRecording = false;
  bool _isProcessing = false;
  bool _isClosed = false;
  Future<void>? _initialization;
  String? errorMessage;
  SignEmbeddingMatch? lastMatch;

  bool get isCameraReady => cameraController?.value.isInitialized ?? false;
  bool get isRecording => _isRecording;
  bool get isProcessing => _isProcessing;
  int get capturedFrameCount => _keypointFrames.length;

  Future<void> initialize() {
    if (_isClosed) {
      return Future.error(
          StateError('Le service de reconnaissance est fermé.'));
    }
    if (isCameraReady) return Future.value();
    return _initialization ??= _initialize().whenComplete(() {
      _initialization = null;
    });
  }

  Future<void> _initialize() async {
    errorMessage = null;
    notifyListeners();

    try {
      _matcher ??= await SignEmbeddingMatcher.loadAssets();
      _session ??= await OnnxRuntime().createSessionFromAsset(_modelAsset);
      _landmarker ??= await HolisticLandmarker.create(
        HolisticLandmarkerOptions(
          model: VisionModels.holisticLandmarker,
          runningMode: RunningMode.video,
        ),
      );

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw StateError('Aucune caméra disponible sur cet appareil.');
      }
      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      cameraController = controller;
      await controller.initialize();
      _videoClock
        ..reset()
        ..start();
      await controller.startImageStream(_onCameraImage);
      notifyListeners();
    } catch (error) {
      errorMessage = error.toString();
      await _releaseResources();
      notifyListeners();
      rethrow;
    }
  }

  void startRecording() {
    if (!isCameraReady || _isRecording || _isProcessing) {
      throw StateError('La caméra doit être prête avant une capture.');
    }
    _keypointFrames.clear();
    _videoFrames.clear();
    _lastFrameAt = null;
    _isRecording = true;
    errorMessage = null;
    notifyListeners();
  }

  void cancelRecording() {
    _isRecording = false;
    _keypointFrames.clear();
    _videoFrames.clear();
    notifyListeners();
  }

  void clearResults() {
    recognizedWords.clear();
    lastMatch = null;
    errorMessage = null;
    notifyListeners();
  }

  void _onCameraImage(CameraImage image) {
    if (!_isRecording || _processingFrame) return;
    final now = DateTime.now();
    if (_lastFrameAt != null &&
        now.difference(_lastFrameAt!) < _frameInterval) {
      return;
    }
    _lastFrameAt = now;
    _processingFrame = true;
    unawaited(_processFrame(image));
  }

  Future<void> _processFrame(CameraImage image) async {
    try {
      final rgb = _toRgb(image);
      final landmarker = _landmarker;
      if (landmarker == null) {
        throw StateError('Le détecteur de repères n’est pas initialisé.');
      }
      final rotationDegrees =
          cameraController?.description.sensorOrientation ?? 0;
      final timestamp = math.max(
        _lastTimestamp + 1,
        _videoClock.elapsedMilliseconds,
      );
      _lastTimestamp = timestamp;
      final result = await landmarker.detectForVideo(
        VisionImage.fromPixels(
          pixels: rgb,
          width: image.width,
          height: image.height,
          format: VisionPixelFormat.rgb,
        ),
        timestampMilliseconds: timestamp,
        rotationDegrees: rotationDegrees,
      );
      if (!_isRecording) return;

      final frameIndex = _keypointFrames.length;
      _keypointFrames.add(SignVideoFeatures.keypointsFromResult(result));
      if (_isVideoSample(frameIndex)) {
        var videoFrame = _toImage(image.width, image.height, rgb);
        if (rotationDegrees != 0) {
          videoFrame = img.copyRotate(videoFrame, angle: rotationDegrees);
        }
        _videoFrames.add(
          SignVideoFeatures.annotateFrame(
            videoFrame,
            result,
          ),
        );
      }
      notifyListeners();

      if (_keypointFrames.length == SignVideoFeatures.keypointFrameCount) {
        _isRecording = false;
        _isProcessing = true;
        notifyListeners();
        await _runInference();
      }
    } catch (error) {
      _isRecording = false;
      _isProcessing = false;
      errorMessage = error.toString();
      notifyListeners();
    } finally {
      _processingFrame = false;
    }
  }

  Future<void> _runInference() async {
    final session = _session;
    final matcher = _matcher;
    if (session == null || matcher == null) {
      throw StateError('Le modèle de reconnaissance n’est pas initialisé.');
    }

    OrtValue? videoInput;
    OrtValue? keypointInput;
    Map<String, OrtValue>? outputs;
    try {
      videoInput = await OrtValue.fromList(
        SignVideoFeatures.videoTensor(_videoFrames),
        [
          1,
          SignVideoFeatures.videoFrameCount,
          3,
          SignVideoFeatures.videoHeight,
          SignVideoFeatures.videoWidth,
        ],
      );
      keypointInput = await OrtValue.fromList(
        SignVideoFeatures.resampleKeypoints(_keypointFrames),
        [
          1,
          SignVideoFeatures.keypointFrameCount,
          SignVideoFeatures.keypointValueCount
        ],
      );
      outputs = await session.run({
        'video': videoInput,
        'keypoints': keypointInput,
      });
      final embeddingOutput = outputs['emb'];
      if (embeddingOutput == null) {
        throw const FormatException(
            'Le modèle n’a pas retourné l’embedding « emb ».');
      }
      final values = await embeddingOutput.asFlattenedList();
      if (values.any((value) => value is! num)) {
        throw const FormatException(
            'Le modèle a retourné un embedding invalide.');
      }
      final embedding = Float32List.fromList(
        values.map((value) => (value as num).toDouble()).toList(),
      );
      lastMatch = matcher.match(embedding);
      recognizedWords.add(lastMatch!.label);
      errorMessage = null;
    } finally {
      for (final output in outputs?.values ?? const <OrtValue>[]) {
        await output.dispose();
      }
      await videoInput?.dispose();
      await keypointInput?.dispose();
      _isProcessing = false;
      _keypointFrames.clear();
      _videoFrames.clear();
      notifyListeners();
    }
  }

  bool _isVideoSample(int frameIndex) {
    for (var index = 0; index < SignVideoFeatures.videoFrameCount; index++) {
      if (frameIndex ==
          (index *
                  (SignVideoFeatures.keypointFrameCount - 1) /
                  (SignVideoFeatures.videoFrameCount - 1))
              .round()) {
        return true;
      }
    }
    return false;
  }

  static Uint8List _toRgb(CameraImage image) {
    if (image.format.group != ImageFormatGroup.yuv420 ||
        image.planes.length < 3) {
      throw FormatException(
        'Format caméra non pris en charge : ${image.format.group}.',
      );
    }
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];
    final output = Uint8List(image.width * image.height * 3);

    for (var y = 0; y < image.height; y++) {
      final yRow = y * yPlane.bytesPerRow;
      final uvRowU = (y >> 1) * uPlane.bytesPerRow;
      final uvRowV = (y >> 1) * vPlane.bytesPerRow;
      for (var x = 0; x < image.width; x++) {
        final chromaX = (x >> 1) * (uPlane.bytesPerPixel ?? 1);
        final luma = yPlane.bytes[yRow + x] - 16;
        final u = uPlane.bytes[uvRowU + chromaX] - 128;
        final v =
            vPlane.bytes[uvRowV + (x >> 1) * (vPlane.bytesPerPixel ?? 1)] - 128;
        final c = math.max(0, luma);
        final offset = (y * image.width + x) * 3;
        output[offset] = _clampByte((298 * c + 409 * v + 128) >> 8);
        output[offset + 1] =
            _clampByte((298 * c - 100 * u - 208 * v + 128) >> 8);
        output[offset + 2] = _clampByte((298 * c + 516 * u + 128) >> 8);
      }
    }
    return output;
  }

  static int _clampByte(int value) => value.clamp(0, 255);

  static img.Image _toImage(int width, int height, Uint8List rgb) {
    final frame = img.Image(width: width, height: height, numChannels: 3);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final offset = (y * width + x) * 3;
        frame.setPixelRgb(
          x,
          y,
          rgb[offset],
          rgb[offset + 1],
          rgb[offset + 2],
        );
      }
    }
    return frame;
  }

  Future<void> _releaseResources() async {
    final controller = cameraController;
    cameraController = null;
    if (controller != null) {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
      await controller.dispose();
    }
    final landmarker = _landmarker;
    _landmarker = null;
    await landmarker?.dispose();
    final session = _session;
    _session = null;
    await session?.close();
    _matcher = null;
  }

  Future<void> close() async {
    _isClosed = true;
    _isRecording = false;
    final initialization = _initialization;
    if (initialization != null) {
      try {
        await initialization;
      } catch (error) {
        debugPrint(
            'Sign recognizer initialization stopped during close: $error');
      }
    }
    await _releaseResources();
  }
}
