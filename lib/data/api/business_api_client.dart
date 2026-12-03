import 'package:http/http.dart' as http;

import '../auth/business_auth_service.dart';

class BusinessApiClient extends http.BaseClient {
  BusinessApiClient({
    required this.sessionProvider,
    required this.onUnauthorized,
  }) : _baseUri = Uri.parse(BusinessAuthService.defaultApiBaseUrl),
       _innerClient = http.Client();

  final BusinessAuthSession? Function() sessionProvider;
  final Future<void> Function() onUnauthorized;
  final Uri _baseUri;
  final http.Client _innerClient;
  Future<void>? _logoutInProgress;

  Uri get baseUri => _baseUri;

  Uri resolve(String path) => _baseUri.resolve(path);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.origin != _baseUri.origin) {
      throw ArgumentError.value(
        request.url,
        'request.url',
        'Business API requests must use the configured API origin.',
      );
    }

    final session = sessionProvider();
    if (session == null) {
      throw StateError('A business sign-in is required for this request.');
    }
    request.headers['authorization'] = '${session.tokenType} ${session.token}';

    final response = await _innerClient.send(request);
    if (response.statusCode == 401) await _logoutAfterUnauthorized();
    return response;
  }

  Future<void> _logoutAfterUnauthorized() {
    final activeLogout = _logoutInProgress;
    if (activeLogout != null) return activeLogout;

    final logout = onUnauthorized();
    _logoutInProgress = logout;
    return logout.whenComplete(() {
      if (identical(_logoutInProgress, logout)) _logoutInProgress = null;
    });
  }

  @override
  void close() {
    _innerClient.close();
  }
}
