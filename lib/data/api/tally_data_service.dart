import 'dart:convert';

import 'package:http/http.dart' as http;

class TallyDataException implements Exception {
  const TallyDataException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TallyDataRecord {
  const TallyDataRecord({required this.externalId, required this.data});

  final String externalId;
  final Map<String, dynamic> data;
}

class TallyDataPage {
  const TallyDataPage({
    required this.dataType,
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.responseJson,
  });

  final String dataType;
  final List<TallyDataRecord> items;
  final int total;
  final int page;
  final int limit;
  final String responseJson;
}

class TallyDataService {
  const TallyDataService({required this.client, required this.baseUri});

  final http.Client client;
  final Uri baseUri;

  Future<TallyDataPage> readTable({
    required String dataType,
    int page = 1,
    int limit = 50,
    String? companyId,
    String? from,
    String? to,
  }) async {
    if (dataType.trim().isEmpty) {
      throw const TallyDataException('A Tally table name is required.');
    }
    if (page < 1 || limit < 1 || limit > 100) {
      throw const TallyDataException('Invalid Tally data page or page size.');
    }

    final queryParameters = <String, String>{
      'page': '$page',
      'limit': '$limit',
      if (companyId != null && companyId.isNotEmpty) 'company_id': companyId,
      if (from != null && from.isNotEmpty) 'from': from,
      if (to != null && to.isNotEmpty) 'to': to,
    };
    final uri = baseUri
        .resolve('/api/business/data/${Uri.encodeComponent(dataType)}')
        .replace(queryParameters: queryParameters);

    late final http.Response response;
    try {
      response = await client.get(uri);
    } on http.ClientException {
      throw const TallyDataException(
        'Unable to reach the Tally data service. Check your connection and try again.',
      );
    }

    final body = _decodeObject(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = body['error'];
      throw TallyDataException(
        error is String && error.isNotEmpty
            ? error
            : 'Could not read Tally data (${response.statusCode}).',
      );
    }

    return _parsePage(body);
  }

  Map<String, dynamic> _decodeObject(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      throw const TallyDataException(
        'The Tally data service returned an invalid response.',
      );
    }
    throw const TallyDataException(
      'The Tally data service returned an invalid response.',
    );
  }

  TallyDataPage _parsePage(Map<String, dynamic> body) {
    final dataType = body['data_type'];
    final rawItems = body['items'];
    final total = body['total'];
    final page = body['page'];
    final limit = body['limit'];
    if (dataType is! String ||
        rawItems is! List<dynamic> ||
        total is! int ||
        page is! int ||
        limit is! int) {
      throw const TallyDataException(
        'The Tally data service returned an invalid response.',
      );
    }

    final items = <TallyDataRecord>[];
    for (final rawItem in rawItems) {
      if (rawItem is! Map<String, dynamic>) {
        throw const TallyDataException(
          'The Tally data service returned an invalid record.',
        );
      }
      final externalId = rawItem['external_id'];
      final data = rawItem['data'];
      if (externalId is! String || data is! Map<String, dynamic>) {
        throw const TallyDataException(
          'The Tally data service returned an invalid record.',
        );
      }
      items.add(TallyDataRecord(externalId: externalId, data: data));
    }

    return TallyDataPage(
      dataType: dataType,
      items: items,
      total: total,
      page: page,
      limit: limit,
      responseJson: const JsonEncoder.withIndent('  ').convert(body),
    );
  }
}
