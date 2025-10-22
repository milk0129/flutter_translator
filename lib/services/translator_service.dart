import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class TranslatorService {
  final String? _apiKey = dotenv.env['AZURE_API_KEY'];
  final String? _endpoint = dotenv.env['AZURE_ENDPOINT'];
  final String? _region = dotenv.env['AZURE_REGION'];

  Future<String> translate(String textToTranslate, String fromLanguage, String toLanguage) async {
    if (_apiKey == null || _endpoint == null || _region == null) {
      return "API 설정 정보를 확인하세요.";
    }

    String url = '$_endpoint/translate?api-version=3.0&to=$toLanguage';
    if (fromLanguage != 'auto-detect') {
      url += '&from=$fromLanguage';
    }
    final uri = Uri.parse(url);

    try {
      final response = await http.post(
        uri,
        headers: {
          'Ocp-Apim-Subscription-Key': _apiKey,
          'Ocp-Apim-Subscription-Region': _region,
          'Content-type': 'application/json',
          'X-ClientTraceId': const Uuid().v4().toString(),
        },
        body: jsonEncode([
          {'text': textToTranslate}
        ]),
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body[0]['translations'][0]['text'];
      } else {
        print('번역 API 오류: ${response.body}'); // 디버깅을 위해 에러 내용 출력
        return "번역에 실패했습니다. (에러 코드: ${response.statusCode})";
      }
    } catch (e) {
      print('네트워크 또는 변환 오류: $e'); // 디버깅을 위해 에러 내용 출력
      return "번역 요청 중 오류가 발생했습니다.";
    }
  }
}