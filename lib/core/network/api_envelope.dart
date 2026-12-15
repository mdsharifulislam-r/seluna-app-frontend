class Pagination {
  final int page;
  final int limit;
  final int total;
  final int totalPage;

  const Pagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> j) => Pagination(
        page: (j['page'] as num?)?.toInt() ?? 1,
        limit: (j['limit'] as num?)?.toInt() ?? 10,
        total: (j['total'] as num?)?.toInt() ?? 0,
        totalPage: (j['totalPage'] as num?)?.toInt() ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'page': page,
        'limit': limit,
        'total': total,
        'totalPage': totalPage,
      };
}

class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final Pagination? pagination;
  final int? statusCode;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.pagination,
    this.statusCode,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> j,
    T Function(dynamic raw)? parse,
  ) =>
      ApiResponse(
        success: j['success'] == true,
        message: j['message'] as String?,
        statusCode: (j['statusCode'] as num?)?.toInt(),
        data: j.containsKey('data') && j['data'] != null && parse != null
            ? parse(j['data'])
            : (j['data'] as T?),
        pagination: j['pagination'] is Map<String, dynamic>
            ? Pagination.fromJson(j['pagination'] as Map<String, dynamic>)
            : null,
      );
}

class ApiFieldError {
  final String path;
  final String message;

  const ApiFieldError(this.path, this.message);

  factory ApiFieldError.fromJson(Map<String, dynamic> j) =>
      ApiFieldError('${j['path'] ?? ''}', '${j['message'] ?? ''}');
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final List<ApiFieldError> errors;
  final String? code; // e.g. 'ACCOUNT_NOT_VERIFIED'
  final String? suggestRoute; // e.g. '/api/v1/auth/verify-email'
  final String? email;

  ApiException({
    required this.statusCode,
    required this.message,
    this.errors = const [],
    this.code,
    this.suggestRoute,
    this.email,
  });

  bool get isIdentityNotVerified => code == 'IDENTITY_NOT_VERIFIED';
  bool get isUnverifiedAccount =>
      code == 'ACCOUNT_NOT_VERIFIED' ||
      (suggestRoute != null && !isIdentityNotVerified);
  bool get isUnauthorized => statusCode == 401;

  factory ApiException.fromResponse(int status, dynamic body) {
    final j = body is Map<String, dynamic> ? body : <String, dynamic>{};
    return ApiException(
      statusCode: status,
      message: (j['message'] as String?) ?? 'Something went wrong',
      errors: ((j['errorMessages'] as List?) ?? const [])
          .map((e) => ApiFieldError.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      code: j['code'] as String?,
      suggestRoute: j['suggestRoute'] as String?,
      email: j['email'] as String?,
    );
  }

  String? fieldError(String field) =>
      errors.where((e) => e.path == field).map((e) => e.message).firstOrNull;

  @override
  String toString() {
    // The backend often repeats the same text in message and errorMessages;
    // only append details that add information.
    final details = errors
        .map((e) => e.message.trim())
        .where((m) => m.isNotEmpty && m != message.trim())
        .toSet();
    if (details.isEmpty) return message;
    final detail = details.join(', ');
    return message.isNotEmpty ? '$message ($detail)' : detail;
  }
}
