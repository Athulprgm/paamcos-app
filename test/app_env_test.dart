import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/config/app_env.dart';

void main() {
  group('AppEnv configuration tests', () {
    test('Default live host points to admin.paamcos.in', () {
      expect(AppEnv.liveHost, 'https://admin.paamcos.in');
    });

    test('Default apiHost resolves to liveHost when useLocalhost is false', () {
      expect(AppEnv.useLocalhost, isFalse);
      expect(AppEnv.apiHost, AppEnv.liveHost);
      expect(AppEnv.apiHost.endsWith('/'), isFalse);
    });

    test('Default baseUrl combines apiHost and apiVersionPath', () {
      expect(AppEnv.baseUrl, '${AppEnv.liveHost}/api/v1/agent');
    });

    test('kUseMockApi is disabled and useLiveApi is true when using live host', () {
      expect(kUseMockApi, isFalse);
      expect(AppEnv.useMockApi, isFalse);
      expect(AppEnv.useLiveApi, isTrue);
    });
  });
}
