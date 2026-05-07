import 'user_model.dart';
import 'dashboard_stats_model.dart';

class ApiResponse {
  final int? status;
  final String? message;
  final String? token;
  final UserRole? role;
  final String? expirationTime;
  final int? totalPages;
  final int? totalElement;
  final User? user;
  final List<User>? users;
  final DashboardStats? dashboard;
  final dynamic data;

  ApiResponse({
    this.status,
    this.message,
    this.token,
    this.role,
    this.expirationTime,
    this.totalPages,
    this.totalElement,
    this.user,
    this.users,
    this.dashboard,
    this.data,
  });

  bool get success => status == 200 || status == 201;

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      status: json['status'],
      message: json['message'],
      token: json['token'],
      role: json['role'] != null ? UserRole.values.firstWhere((e) => e.toString().split('.').last.toUpperCase() == json['role']) : null,
      expirationTime: json['expirationTime'],
      totalPages: json['totalPages'],
      totalElement: json['totalElement'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      users: json['users'] != null ? (json['users'] as List).map((i) => User.fromJson(i)).toList() : null,
      dashboard: json['dashboard'] != null ? DashboardStats.fromJson(json['dashboard']) : null,
      data: json['category'] ?? json['product'] ?? json['supplier'] ?? json['transaction'] ?? json['categories'] ?? json['products'] ?? json['suppliers'] ?? json['transactions'],
    );
  }
}
