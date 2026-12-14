import 'package:flutter/foundation.dart';
import 'package:shake/shake.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService extends GetxService {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  ShakeDetector? _shakeDetector;
  final RxBool isListening = false.obs;
  final RxString lastWords = "".obs;
  final RxDouble soundLevel = 0.0.obs;

  bool _isInitialized = false;

  Future<VoiceService> init() async {
    await initialize();
    return this;
  }

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    _isInitialized = await _speech.initialize(
      debugLogging: true,
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          isListening.value = false;
        }
        debugPrint('Voice status: $status');
      },
      onError: (error) {
        isListening.value = false;
        //debugPrint('Voice error: $error');
        // Get.snackbar(
        //   'Mic Error',
        //   'Error: ${error.errorMsg}',
        //   snackPosition: SnackPosition.BOTTOM,
        // );
        Get.snackbar('try again...', '', snackPosition: SnackPosition.BOTTOM);
      },
    );
    return _isInitialized;
  }

  Future<void> startListening({required Function(String) onResult}) async {
    // Stop any ongoing speech before listening
    await stopSpeaking();

    // Check permission
    var status = await Permission.microphone.status;
    if (status.isDenied) {
      status = await Permission.microphone.request();
      if (!status.isGranted) return;
    }

    bool available = await initialize();
    if (available) {
      isListening.value = true;
      lastWords.value = "";

      await _speech.listen(
        onResult: (result) {
          lastWords.value = result.recognizedWords;
          // Some devices don't always trigger finalResult, so if you want,
          // you could also handle a manual stop. For now we stick to finalResult.
          if (result.finalResult) {
            isListening.value = false;
            onResult(result.recognizedWords);
          }
        },
        onSoundLevelChange: (level) {
          soundLevel.value = level;
        },
        localeId: 'en_IN', // Specifically for Indian English/Hindi mix
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
        ),
      );
    } else {
      Get.snackbar(
        'Speech Recognition Unavailable',
        'Your device does not support speech recognition or permission was denied.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> stopListening() async {
    await _speech.stop();
    isListening.value = false;
  }

  void cancelListening() {
    _speech.cancel();
    isListening.value = false;
  }

  Future<void> speak(String text) async {
    try {
      await stopSpeaking();
      String lang = "en-IN"; // Default to Indian English to support Hinglish
      if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) {
        lang = "hi-IN";
      }

      await _tts.setLanguage(lang);
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);

      // Start shake detector only while speaking
      _shakeDetector = ShakeDetector.autoStart(
        onPhoneShake: (event) {
          debugPrint("Phone shaken! Stopping speech.");
          stopSpeaking();
        },
        shakeThresholdGravity: 2.5, // Sensitivity
      );

      _tts.setCompletionHandler(() {
        _cleanupShake();
      });
      _tts.setErrorHandler((_) {
        _cleanupShake();
      });
      _tts.setCancelHandler(() {
        _cleanupShake();
      });

      await _tts.speak(text);
    } catch (e) {
      debugPrint("TTS error: $e");
      _cleanupShake();
    }
  }

  void _cleanupShake() {
    _shakeDetector?.stopListening();
    _shakeDetector = null;
  }

  Future<void> stopSpeaking() async {
    try {
      _cleanupShake();
      await _tts.stop();
    } catch (e) {
      debugPrint("TTS stop error: $e");
    }
  }
}
