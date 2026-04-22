import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

class VoiceInputWidget extends StatefulWidget {
  final Function(String) onResult;
  final String? hintText;
  final String languageCode;

  const VoiceInputWidget({
    super.key,
    required this.onResult,
    this.hintText,
    this.languageCode = 'en_US',
  });

  @override
  State<VoiceInputWidget> createState() => _VoiceInputWidgetState();
}

class _VoiceInputWidgetState extends State<VoiceInputWidget> {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize(
      onError: (error) => print('Speech error: $error'),
      onStatus: (status) => print('Speech status: $status'),
    );
    setState(() {});
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = result.recognizedWords;
    });
    if (result.finalResult) {
      widget.onResult(_lastWords);
    }
  }

  void _startListening() async {
    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      localeId: widget.languageCode,
    );
    setState(() => _isListening = true);
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() => _isListening = false);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            _lastWords.isEmpty ? (widget.hintText ?? 'Voice input...') : _lastWords,
            style: TextStyle(
              color: _lastWords.isEmpty ? Colors.grey : Colors.black,
              fontSize: 16,
            ),
          ),
        ),
        IconButton(
          onPressed: _speechEnabled ? (_isListening ? _stopListening : _startListening) : null,
          icon: Icon(
            _isListening ? Icons.stop : Icons.mic,
            color: _isListening ? Colors.red : Colors.green,
          ),
        ),
      ],
    );
  }
}