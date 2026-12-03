import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A one-file WebDAV server behaving like Nextcloud where it matters to
/// sync: a new ETag on every write, and If-Match / If-None-Match enforced.
class FakeWebDavServer {
  List<int>? bytes;
  String? etag;
  String? lastModified;

  /// Methods of every request received, in order.
  final requests = <String>[];

  /// Runs once, just before the next PUT is handled - another device writing
  /// in the meantime.
  void Function()? beforeNextPut;

  var _version = 0;

  void put(List<int> content) {
    bytes = List.of(content);
    etag = '"v${++_version}"';
  }

  late final http.Client client = MockClient((request) async {
    requests.add(request.method);
    final current = bytes;
    switch (request.method) {
      case 'HEAD':
        if (current == null) return http.Response('', 404);
        return http.Response('', 200, headers: {
          'etag': etag!,
          'content-length': '${current.length}',
          if (lastModified != null) 'last-modified': lastModified!,
        });
      case 'GET':
        if (current == null) return http.Response('', 404);
        return http.Response.bytes(current, 200);
      case 'PUT':
        final meanwhile = beforeNextPut;
        beforeNextPut = null;
        meanwhile?.call();
        final ifMatch = request.headers['If-Match'];
        final refused = (ifMatch != null && ifMatch != etag) ||
            (request.headers['If-None-Match'] == '*' && bytes != null);
        if (refused) return http.Response('', 412);
        final created = bytes == null;
        put(request.bodyBytes);
        return http.Response('', created ? 201 : 204,
            headers: {'etag': etag!});
    }
    throw StateError('Unexpected method ${request.method}');
  });
}
