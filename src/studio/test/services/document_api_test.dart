// 文档 API 层单元测试（预留骨架）
//
// 与 qtcloud-delib 的 resolution_api_test.dart 对齐。
// 当前 provider 未实现，测试骨架保留，恢复 API 后补充 MockClient 用例。

import 'package:flutter_test/flutter_test.dart';

import 'package:studio/services/document_api.dart';

void main() {
  group('DocumentApi', () {
    test('默认 baseUrl 为 localhost', () {
      expect(DocumentApi.defaultBaseUrl(), 'http://localhost:8080');
    });
  });
}
