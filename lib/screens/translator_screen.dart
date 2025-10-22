import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 클립보드
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../providers/theme_provider.dart';
import '../services/translator_service.dart';

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});
  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final _textController = TextEditingController();
  final _translatorService = TranslatorService();
  String _translatedText = '번역 결과가 여기에 표시됩니다.';
  bool _isLoading = false;

  final SpeechToText _speechToText = SpeechToText();
  bool _isListening = false;
  final FlutterTts _flutterTts = FlutterTts();

  final Map<String, String> _supportedLanguages = {
    'auto-detect': '언어 감지', 'ko-KR': '한국어', 'en-US': '영어 (미국)',
    'ja-JP': '일본어', 'zh-CN': '중국어 (중국 본토)', 'fr-FR': '프랑스어',
    'es-ES': '스페인어', 'de-DE': '독일어', 'vi-VN': '베트남어',
    'th-TH': '태국어',
  };
  String _sourceLanguageCode = 'auto-detect';
  String _targetLanguageCode = 'en-US';

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _initTts();
  }

  void _initSpeech() async => await _speechToText.initialize();
  void _initTts() async => await _flutterTts.setSpeechRate(0.5);

  //클립보드 복사 함수 추가
  void _copyToClipboard() async {
    if (_translatedText.isNotEmpty && _translatedText != '번역 결과가 여기에 표시됩니다.') {
      await Clipboard.setData(ClipboardData(text: _translatedText));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('번역 결과가 클립보드에 복사되었습니다.')),
        );
      }
    }
  }

  void _listen() async {
    if (_sourceLanguageCode == 'auto-detect') {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('음성 입력을 사용하려면 출발 언어를 선택해주세요.')),
        );
      }
      return;
    }
    if (!_isListening) {
      bool available = await _speechToText.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            setState(() => _isListening = false);
            if (context.mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
          }
        },
        onError: (error) {
          setState(() => _isListening = false);
          if (context.mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
          print('STT Error: $error');
        },
      );
      if (available) {
        setState(() => _isListening = true);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(children: [
                Icon(Icons.mic, color: Colors.white),
                SizedBox(width: 8),
                Text('음성을 듣고 있습니다...'),
              ]),
              duration: Duration(seconds: 10),
            ),
          );
        }
        _speechToText.listen(
            onResult: (result) => setState(() => _textController.text = result.recognizedWords),
            localeId: _sourceLanguageCode.split('-').join('_'));
      }
    } else {
      setState(() => _isListening = false);
      _speechToText.stop();
      if (context.mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }

  void _speak() async {
    if (_translatedText.isNotEmpty && _translatedText != '번역 결과가 여기에 표시됩니다.') {
      await _flutterTts.setLanguage(_targetLanguageCode);
      await _flutterTts.speak(_translatedText);
    }
  }

  void _onTranslate() async {
    if (_textController.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() { _isLoading = true; _translatedText = '번역 중...'; });
    final sourceLangForApi =
    _sourceLanguageCode == 'auto-detect' ? 'auto-detect' : _sourceLanguageCode.split('-')[0];
    final targetLangForApi = _targetLanguageCode.split('-')[0];
    final result =
    await _translatorService.translate(_textController.text, sourceLangForApi, targetLangForApi);
    setState(() { _translatedText = result; _isLoading = false; });
  }

  void _swapLanguages() {
    if (_sourceLanguageCode == 'auto-detect') {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('출발 언어가 지정되어야 교환할 수 있습니다.')),
        );
      }
      return;
    }
    setState(() {
      final temp = _sourceLanguageCode;
      _sourceLanguageCode = _targetLanguageCode;
      _targetLanguageCode = temp;
      _translatedText = '번역 결과가 여기에 표시됩니다.';
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _speechToText.stop();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSwapDisabled = _sourceLanguageCode == 'auto-detect';

    return Scaffold(
      appBar: AppBar(
        title: const Text('다국어 음성 번역기'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () {
              final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
              ThemeMode nextMode;
              if (themeProvider.themeMode == ThemeMode.light) {
                nextMode = ThemeMode.dark;
              } else if (themeProvider.themeMode == ThemeMode.dark) {
                nextMode = ThemeMode.system;
              } else {
                nextMode = ThemeMode.light;
              }
              themeProvider.setThemeMode(nextMode);
            },
            tooltip: '테마 변경',
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 2.0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildLanguageDropdown(_sourceLanguageCode, (newCode) {
                          setState(() => _sourceLanguageCode = newCode!);
                        }),
                      ),
                      IconButton(
                        icon: Icon(Icons.swap_horiz, color: isSwapDisabled ? Colors.grey : Colors.blue),
                        onPressed: isSwapDisabled ? null : _swapLanguages,
                        tooltip: '언어 교환',
                      ),
                      Expanded(
                        child: _buildLanguageDropdown(_targetLanguageCode, (newCode) {
                          if (newCode != 'auto-detect') {
                            setState(() => _targetLanguageCode = newCode!);
                          }
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _textController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: '${_supportedLanguages[_sourceLanguageCode]}로 입력...',
                  suffixIcon: IconButton(
                    icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
                    onPressed: _listen,
                    tooltip: '음성으로 입력하기',
                  ),
                ),
                maxLines: 5,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _onTranslate,
                icon: _isLoading
                    ? Container(
                    width: 24,
                    height: 24,
                    padding: const EdgeInsets.all(2.0),
                    child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : const Icon(Icons.translate),
                label: Text('${_supportedLanguages[_targetLanguageCode]}로 번역하기'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 24),
              // 클립보드 복사 아이콘
              Row(
                children: [
                  const Text('번역 결과:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: _copyToClipboard,
                    tooltip: '결과 복사하기',
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up),
                    onPressed: _speak,
                    tooltip: '번역 결과 듣기',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(minHeight: 100),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(_translatedText, style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageDropdown(String value, ValueChanged<String?> onChanged) {
    final items = _supportedLanguages.entries.toList();
    if (value == _targetLanguageCode) {
      items.removeWhere((element) => element.key == 'auto-detect');
    }
    return DropdownButton<String>(
      value: value,
      underline: const SizedBox(),
      isExpanded: true,
      alignment: Alignment.center,
      items: items.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}