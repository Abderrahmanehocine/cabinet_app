import 'dart:convert';

import 'package:cabinet_app/api/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  test('envoie le jeton Bearer et décode la réponse', () async {
    String? auth;
    final api = ApiClient('http://x', client: MockClient((req) async {
      auth = req.headers['Authorization'];
      expect(req.url.toString(), 'http://x/api/me');
      return json({'id': 1, 'role': 'admin'});
    }));
    api.token = 'abc';

    final res = await api.get('/me');

    expect(auth, 'Bearer abc');
    expect(res['role'], 'admin');
  });

  test('erreur 422 : renvoie le premier message de validation', () async {
    final api = ApiClient('http://x', client: MockClient((req) async => json({
          'message': 'The given data was invalid.',
          'errors': {
            'start_time': ['Creneau deja pris.'],
          },
        }, 422)));

    expect(
      () => api.post('/appointments', body: {}),
      throwsA(isA<ApiException>()
          .having((e) => e.message, 'message', 'Creneau deja pris.')
          .having((e) => e.errors['start_time'], 'errors', ['Creneau deja pris.'])),
    );
  });

  test('401 avec jeton déclenche onUnauthorized', () async {
    var called = false;
    final api = ApiClient('http://x', client: MockClient((req) async => json({'message': 'Unauthenticated.'}, 401)));
    api.token = 'old';
    api.onUnauthorized = () => called = true;

    await expectLater(api.get('/me'), throwsA(isA<ApiException>()));
    expect(called, isTrue);
  });

  test('getList gère les réponses paginées et les listes simples', () async {
    final paged = ApiClient('http://x', client: MockClient((req) async => json({'data': [1, 2, 3], 'total': 3})));
    final plain = ApiClient('http://x', client: MockClient((req) async => json([4, 5])));

    expect(await paged.getList('/x'), [1, 2, 3]);
    expect(await plain.getList('/x'), [4, 5]);
  });

  test('panne réseau : message clair', () async {
    final api = ApiClient('http://x', client: MockClient((req) async => throw Exception('boom')));

    expect(() => api.get('/me'), throwsA(isA<ApiException>()));
  });
}
