import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const String baseUrl = 'https://example.test';

  group('ApiClient Projects', () {
    test('getProjects parses JSON list on 200 OK', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '$baseUrl/api/v1/projects/');
        return http.Response(
          jsonEncode(<Object>[
            <String, dynamic>{
              'id': '11111111-1111-1111-1111-111111111111',
              'title': 'ValuWaste Discovery',
              'category': 'product_management',
              'year': 2026,
              'photo_bw': 'https://example.test/bw.png',
              'photo_color': 'https://example.test/color.png',
              'project_image_url': 'https://example.test/banner.png',
              'star_count': 3,
              'is_starred': true,
              'starred_by_names': 'rania',
            },
          ]),
          200,
        );
      });

      final ApiClient api = ApiClient(baseUrl: baseUrl, client: mockClient);
      final List<Project> projects = await api.getProjects();

      expect(projects, hasLength(1));
      expect(projects.first.title, 'ValuWaste Discovery');
      expect(projects.first.categoryLabel, 'Product Management');
      expect(projects.first.starCount, 3);
    });

    test('createProject sends Token header and snake_case body', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), '$baseUrl/api/v1/projects/');
        expect(request.headers['Authorization'], 'Token secret-token');

        final Map<String, dynamic> body =
            jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['photo_bw'], 'https://example.test/bw.png');
        expect(body['photo_color'], 'https://example.test/color.png');
        expect(body.containsKey('id'), isFalse);

        return http.Response(
          jsonEncode(<String, dynamic>{
            'id': '22222222-2222-2222-2222-222222222222',
            ...body,
            'star_count': 0,
            'is_starred': false,
            'starred_by_names': '',
          }),
          201,
        );
      });

      final ApiClient api = ApiClient(baseUrl: baseUrl, client: mockClient);
      final Project created = await api.createProject(
        const Project(
          title: 'Portfolio Mobile',
          category: 'writing',
          year: 2026,
          photoBw: 'https://example.test/bw.png',
          photoColor: 'https://example.test/color.png',
        ),
        token: 'secret-token',
      );

      expect(created.id, '22222222-2222-2222-2222-222222222222');
      expect(created.title, 'Portfolio Mobile');
    });

    test('updateProject sends PATCH with Token header', () async {
      const String id = '11111111-1111-1111-1111-111111111111';
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'PATCH');
        expect(request.url.toString(), '$baseUrl/api/v1/projects/$id/');
        expect(request.headers['Authorization'], 'Token secret-token');

        return http.Response(
          jsonEncode(<String, dynamic>{
            'id': id,
            'title': 'Updated Title',
            'category': 'business_case',
            'year': 2026,
            'photo_bw': 'https://example.test/bw.png',
            'photo_color': 'https://example.test/color.png',
            'project_image_url': '',
            'star_count': 1,
            'is_starred': false,
            'starred_by_names': '',
          }),
          200,
        );
      });

      final ApiClient api = ApiClient(baseUrl: baseUrl, client: mockClient);
      final Project updated = await api.updateProject(
        id,
        const Project(
          title: 'Updated Title',
          category: 'business_case',
          year: 2026,
          photoBw: 'https://example.test/bw.png',
          photoColor: 'https://example.test/color.png',
        ),
        token: 'secret-token',
      );

      expect(updated.title, 'Updated Title');
      expect(updated.category, 'business_case');
    });

    test(
      'deleteProject succeeds on 204 and throws ApiException(401) on 401',
      () async {
        const String id = '11111111-1111-1111-1111-111111111111';
        final MockClient okClient = MockClient((http.Request request) async {
          expect(request.method, 'DELETE');
          expect(request.url.toString(), '$baseUrl/api/v1/projects/$id/');
          expect(request.headers['Authorization'], 'Token valid-token');
          return http.Response('', 204);
        });

        final ApiClient okApi = ApiClient(baseUrl: baseUrl, client: okClient);
        await expectLater(
          okApi.deleteProject(id, token: 'valid-token'),
          completes,
        );

        final MockClient unauthClient = MockClient(
          (_) async => http.Response('{"detail":"Invalid token."}', 401),
        );
        final ApiClient unauthApi = ApiClient(
          baseUrl: baseUrl,
          client: unauthClient,
        );
        await expectLater(
          unauthApi.deleteProject(id, token: 'expired-token'),
          throwsA(
            isA<ApiException>().having(
              (ApiException e) => e.statusCode,
              'statusCode',
              401,
            ),
          ),
        );
      },
    );
  });

  group('ApiClient Experiences', () {
    test('getExperiences parses snake_case fields properly', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '$baseUrl/api/v1/experiences/');
        return http.Response(
          jsonEncode(<Object>[
            <String, dynamic>{
              'id': '33333333-3333-3333-3333-333333333333',
              'title': 'Consulting Analyst',
              'organization': '180 Degrees Consulting UI',
              'period': 'May 2026 - Nov 2026',
              'description': 'Prepared proposals and client deliverables.',
              'category': 'part-time',
              'category_display': 'Part-Time',
              'thumbnail': null,
              'is_ongoing': true,
              'star_count': 2,
              'is_starred': false,
              'starred_by_names': '',
            },
          ]),
          200,
        );
      });

      final ApiClient api = ApiClient(baseUrl: baseUrl, client: mockClient);
      final List<Experience> experiences = await api.getExperiences();

      expect(experiences, hasLength(1));
      expect(experiences.first.resolvedCategoryDisplay, 'Part-Time');
      expect(experiences.first.isOngoing, isTrue);
    });

    test('createExperience throws ApiException with statusCode 401 on expired token', () async {
      final MockClient mockClient = MockClient(
        (_) async => http.Response('{"detail":"Invalid token."}', 401),
      );

      final ApiClient api = ApiClient(baseUrl: baseUrl, client: mockClient);
      await expectLater(
        api.createExperience(
          const Experience(
            title: 'Competition Manager',
            description: 'Managed hackathon rubrics and operations.',
          ),
          token: 'expired-token',
        ),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
    });

    test(
      'updateExperience and deleteExperience send PATCH and DELETE',
      () async {
        const String id = '33333333-3333-3333-3333-333333333333';
        final MockClient mockClient = MockClient((http.Request request) async {
          expect(request.headers['Authorization'], 'Token valid-token');
          if (request.method == 'PATCH') {
            expect(request.url.toString(), '$baseUrl/api/v1/experiences/$id/');
            return http.Response(
              jsonEncode(<String, dynamic>{
                'id': id,
                'title': 'Senior Analyst',
                'organization': '180DC UI',
                'period': '2026',
                'description': 'Updated description text.',
                'category': 'internship',
                'category_display': 'Internship',
                'thumbnail': null,
                'is_ongoing': true,
                'star_count': 0,
                'is_starred': false,
                'starred_by_names': '',
              }),
              200,
            );
          }
          expect(request.method, 'DELETE');
          expect(request.url.toString(), '$baseUrl/api/v1/experiences/$id/');
          return http.Response('', 204);
        });

        final ApiClient api = ApiClient(baseUrl: baseUrl, client: mockClient);
        final Experience updated = await api.updateExperience(
          id,
          const Experience(
            title: 'Senior Analyst',
            organization: '180DC UI',
            period: '2026',
            description: 'Updated description text.',
            category: 'internship',
          ),
          token: 'valid-token',
        );
        expect(updated.title, 'Senior Analyst');

        await expectLater(
          api.deleteExperience(id, token: 'valid-token'),
          completes,
        );
      },
    );
  });

  group('ApiClient Auth', () {
    test('login returns token on 200 and throws ApiException on 400', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), '$baseUrl/api/v1/auth/token/');
        final Map<String, dynamic> payload =
            jsonDecode(request.body) as Map<String, dynamic>;
        if (payload['password'] == 'correct') {
          return http.Response(
            jsonEncode(<String, String>{
              'token': 'abc123token',
              'username': 'rania',
            }),
            200,
          );
        }
        return http.Response('{"detail":"Invalid credentials"}', 400);
      });

      final ApiClient api = ApiClient(baseUrl: baseUrl, client: mockClient);
      expect(await api.login('rania', 'correct'), 'abc123token');
      await expectLater(
        api.login('rania', 'wrong'),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.statusCode,
            'statusCode',
            400,
          ),
        ),
      );
    });

    test('logout completes on 204 and tolerates 401', () async {
      final MockClient mock204 = MockClient((http.Request request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), '$baseUrl/api/v1/auth/logout/');
        expect(request.headers['Authorization'], 'Token tok');
        return http.Response('', 204);
      });
      final MockClient mock401 = MockClient(
        (_) async => http.Response('', 401),
      );

      await expectLater(
        ApiClient(baseUrl: baseUrl, client: mock204).logout('tok'),
        completes,
      );
      await expectLater(
        ApiClient(baseUrl: baseUrl, client: mock401).logout('expired'),
        completes,
      );
    });
  });
}
