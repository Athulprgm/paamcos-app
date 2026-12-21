@Tags(<String>['live_api'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const String baseUrl =
      'https://admin.paamcos.in/multicred-deposit-commission/public/api/v1/agent';
  late HttpClient client;

  setUpAll(() {
    client = HttpClient();
  });

  tearDownAll(() {
    client.close(force: true);
  });

  group('Live API Comprehensive Tests', () {
    test(
      'Checking Health & Validation (POST /auth/login with empty body)',
      () async {
        final HttpClientRequest req =
            await client.postUrl(Uri.parse('$baseUrl/auth/login'));
        req.headers.contentType = ContentType.json;
        req.headers.set('Accept', 'application/json');
        req.write(jsonEncode(<String, dynamic>{}));
        final HttpClientResponse resp = await req.close();
        await resp.drain<void>();
        expect(resp.statusCode, 422);
      },
      tags: <String>['live_api'],
    );

    test(
      'Checking Sanctum Auth Guard (GET /lookups/bootstrap without token)',
      () async {
        final HttpClientRequest req =
            await client.getUrl(Uri.parse('$baseUrl/lookups/bootstrap'));
        req.headers.set('Accept', 'application/json');
        final HttpClientResponse resp = await req.close();
        await resp.drain<void>();
        expect(resp.statusCode, 401);
      },
      tags: <String>['live_api'],
    );

    test(
      'Agent credentials validation rejects invalid credentials or logs in',
      () async {
        final HttpClientRequest req =
            await client.postUrl(Uri.parse('$baseUrl/auth/login'));
        req.headers.contentType = ContentType.json;
        req.headers.set('Accept', 'application/json');
        req.write(
          jsonEncode(<String, dynamic>{
            'identifier': 'invalid-agent@example.com',
            'password': 'wrong-password',
          }),
        );
        final HttpClientResponse resp = await req.close();
        await resp.drain<void>();
        expect(resp.statusCode, anyOf(401, 422));
      },
      tags: <String>['live_api'],
    );
  });
}
