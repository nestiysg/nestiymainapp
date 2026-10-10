// Base response model for API responses
class BaseResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final int? statusCode;

  BaseResponse({
    required this.success,
    required this.message,
    this.data,
    this.statusCode,
  });

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return BaseResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: fromJsonT != null ? fromJsonT(json['data']) : null,
      statusCode: json['statusCode'],
    );
  }

  Map<String, dynamic> toJson(Object? Function(T)? toJsonT) => {
    'success': success,
    'message': message,
    'data': toJsonT != null && data != null ? toJsonT(data as T) : data,
    'statusCode': statusCode,
  };
}
