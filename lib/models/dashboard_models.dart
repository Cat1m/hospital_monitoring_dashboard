class DashboardData {
  final int totalRequests;
  final double averageResponseTime;
  final double successRate;
  final int activeUsers;
  final DateTime lastUpdated;
  final List<SlowEndpoint>? slowestEndpoints;
  final List<StatusCodeCount>? statusCodeBreakdown;

  DashboardData({
    required this.totalRequests,
    required this.averageResponseTime,
    required this.successRate,
    required this.activeUsers,
    required this.lastUpdated,
    this.slowestEndpoints,
    this.statusCodeBreakdown,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      // Handle PascalCase from API
      totalRequests: json['TotalRequests'] ?? json['totalRequests'] ?? 0,
      averageResponseTime:
          (json['AverageResponseTime'] ?? json['averageResponseTime'] ?? 0.0)
              .toDouble(),

      // Convert ErrorRate to SuccessRate
      successRate:
          json['ErrorRate'] != null
              ? (100.0 - (json['ErrorRate'] as num).toDouble())
              : (json['successRate'] ?? json['SuccessRate'] ?? 0.0).toDouble(),

      // Set default for missing fields
      activeUsers: json['activeUsers'] ?? json['ActiveUsers'] ?? 0,
      lastUpdated:
          DateTime.tryParse(json['lastUpdated'] ?? json['LastUpdated'] ?? '') ??
          DateTime.now(),

      // Parse additional fields
      slowestEndpoints:
          json['SlowestEndpoints'] != null
              ? (json['SlowestEndpoints'] as List)
                  .map((item) => SlowEndpoint.fromJson(item))
                  .toList()
              : null,
      statusCodeBreakdown:
          json['StatusCodeBreakdown'] != null
              ? (json['StatusCodeBreakdown'] as List)
                  .map((item) => StatusCodeCount.fromJson(item))
                  .toList()
              : null,
    );
  }
}

class StatusCodeCount {
  final int statusCode;
  final int count;

  StatusCodeCount({required this.statusCode, required this.count});

  factory StatusCodeCount.fromJson(Map<String, dynamic> json) {
    return StatusCodeCount(
      statusCode: json['StatusCode'] ?? json['statusCode'] ?? 0,
      count: json['Count'] ?? json['count'] ?? 0,
    );
  }
}

class SlowEndpoint {
  final String controller;
  final String action;
  final int responseTimeMs;
  final DateTime timestamp;

  SlowEndpoint({
    required this.controller,
    required this.action,
    required this.responseTimeMs,
    required this.timestamp,
  });

  factory SlowEndpoint.fromJson(Map<String, dynamic> json) {
    return SlowEndpoint(
      controller: json['Controller'] ?? json['controller'] ?? '',
      action: json['Action'] ?? json['action'] ?? '',
      responseTimeMs: json['ResponseTimeMs'] ?? json['responseTimeMs'] ?? 0,
      timestamp:
          DateTime.tryParse(json['Timestamp'] ?? json['timestamp'] ?? '') ??
          DateTime.now(),
    );
  }
}

class LoginAnalytics {
  final int totalLogins;
  final int successfulLogins;
  final int failedLogins;
  final double successRate;
  final List<HourlyData> hourlyBreakdown;

  LoginAnalytics({
    required this.totalLogins,
    required this.successfulLogins,
    required this.failedLogins,
    required this.successRate,
    required this.hourlyBreakdown,
  });

  factory LoginAnalytics.fromJson(Map<String, dynamic> json) {
    return LoginAnalytics(
      // Handle PascalCase from server
      totalLogins: json['TotalLogins'] ?? json['totalLogins'] ?? 0,
      successfulLogins:
          json['SuccessfulLogins'] ?? json['successfulLogins'] ?? 0,
      failedLogins: json['FailedLogins'] ?? json['failedLogins'] ?? 0,
      successRate:
          (json['SuccessRate'] ?? json['successRate'] ?? 0.0).toDouble(),
      hourlyBreakdown:
          (json['HourlyBreakdown'] ?? json['hourlyBreakdown'] as List?)
              ?.map((item) => HourlyData.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class TopApiUsage {
  final String endpoint;
  final String method;
  final int callCount;
  final double averageResponseTime;
  final double successRate;
  final String? controller;
  final String? action;
  final int? successCount;
  final int? errorCount;

  TopApiUsage({
    required this.endpoint,
    required this.method,
    required this.callCount,
    required this.averageResponseTime,
    required this.successRate,
    this.controller,
    this.action,
    this.successCount,
    this.errorCount,
  });

  factory TopApiUsage.fromJson(Map<String, dynamic> json) {
    return TopApiUsage(
      // Handle both naming conventions
      endpoint:
          json['FullEndpoint'] ??
          json['endpoint'] ??
          '${json['Controller'] ?? ''}/${json['Action'] ?? ''}',

      // Method not provided by API, derive or set default
      method: json['Method'] ?? json['method'] ?? 'GET',

      // Handle PascalCase from API
      callCount: json['CallCount'] ?? json['callCount'] ?? 0,
      averageResponseTime:
          (json['AverageResponseTime'] ?? json['averageResponseTime'] ?? 0.0)
              .toDouble(),
      successRate:
          (json['SuccessRate'] ?? json['successRate'] ?? 0.0).toDouble(),

      // Additional fields from API
      controller: json['Controller'] ?? json['controller'],
      action: json['Action'] ?? json['action'],
      successCount: json['SuccessCount'] ?? json['successCount'],
      errorCount: json['ErrorCount'] ?? json['errorCount'],
    );
  }
}

class RegistrationAnalytics {
  final int? totalDangKyAttempts;
  final int? successfulDangKy;
  final int? totalAccountRegistrations;
  final int? successfulAccountRegistrations;
  final double? dangKySuccessRate;
  final double? accountRegSuccessRate;
  final List<DailyData>? dailyStats;

  RegistrationAnalytics({
    this.totalDangKyAttempts,
    this.successfulDangKy,
    this.totalAccountRegistrations,
    this.successfulAccountRegistrations,
    this.dangKySuccessRate,
    this.accountRegSuccessRate,
    this.dailyStats,
  });

  factory RegistrationAnalytics.fromJson(Map<String, dynamic> json) {
    return RegistrationAnalytics(
      totalDangKyAttempts: json['TotalDangKyAttempts'],
      successfulDangKy: json['SuccessfulDangKy'],
      totalAccountRegistrations: json['TotalAccountRegistrations'],
      successfulAccountRegistrations: json['SuccessfulAccountRegistrations'],
      dangKySuccessRate: json['DangKySuccessRate']?.toDouble(),
      accountRegSuccessRate: json['AccountRegSuccessRate']?.toDouble(),
      dailyStats:
          json['DailyStats'] != null
              ? (json['DailyStats'] as List)
                  .map((item) => DailyData.fromJson(item))
                  .toList()
              : null,
    );
  }
}

class DailyData {
  final String? date;
  final int? dangKyAttempts;
  final int? successfulDangKy;
  final int? accountRegistrations;
  final int? successfulAccountRegistrations;
  final double? dangKySuccessRate;
  final double? accountRegSuccessRate;

  DailyData({
    this.date,
    this.dangKyAttempts,
    this.successfulDangKy,
    this.accountRegistrations,
    this.successfulAccountRegistrations,
    this.dangKySuccessRate,
    this.accountRegSuccessRate,
  });

  factory DailyData.fromJson(Map<String, dynamic> json) {
    return DailyData(
      date: json['Date'] ?? json['date'],
      dangKyAttempts: json['DangKyAttempts'] ?? json['dangKyAttempts'],
      successfulDangKy: json['SuccessfulDangKy'] ?? json['successfulDangKy'],
      accountRegistrations:
          json['AccountRegistrations'] ?? json['accountRegistrations'],
      successfulAccountRegistrations:
          json['SuccessfulAccountRegistrations'] ??
          json['successfulAccountRegistrations'],
      dangKySuccessRate:
          json['DangKySuccessRate']?.toDouble() ??
          json['dangKySuccessRate']?.toDouble(),
      accountRegSuccessRate:
          json['AccountRegSuccessRate']?.toDouble() ??
          json['accountRegSuccessRate']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'dangKyAttempts': dangKyAttempts,
      'successfulDangKy': successfulDangKy,
      'accountRegistrations': accountRegistrations,
      'successfulAccountRegistrations': successfulAccountRegistrations,
      'dangKySuccessRate': dangKySuccessRate,
      'accountRegSuccessRate': accountRegSuccessRate,
    };
  }
}

class BusinessMetrics {
  final LoginAnalytics loginMetrics;
  final RegistrationAnalytics registrationMetrics;
  final int totalApiCalls;
  final double overallSuccessRate;
  final double averageResponseTime;

  BusinessMetrics({
    required this.loginMetrics,
    required this.registrationMetrics,
    required this.totalApiCalls,
    required this.overallSuccessRate,
    required this.averageResponseTime,
  });

  factory BusinessMetrics.fromJson(Map<String, dynamic> json) {
    return BusinessMetrics(
      // Handle PascalCase from server
      loginMetrics: LoginAnalytics.fromJson(
        json['LoginMetrics'] ?? json['loginMetrics'] ?? {},
      ),
      registrationMetrics: RegistrationAnalytics.fromJson(
        json['RegistrationMetrics'] ?? json['registrationMetrics'] ?? {},
      ),
      totalApiCalls: json['TotalApiCalls'] ?? json['totalApiCalls'] ?? 0,
      overallSuccessRate:
          (json['OverallSuccessRate'] ?? json['overallSuccessRate'] ?? 0.0)
              .toDouble(),
      averageResponseTime:
          (json['AverageResponseTime'] ?? json['averageResponseTime'] ?? 0.0)
              .toDouble(),
    );
  }
}

class HourlyData {
  final int hour;
  final int count;
  final double averageResponseTime;

  HourlyData({
    required this.hour,
    required this.count,
    required this.averageResponseTime,
  });

  factory HourlyData.fromJson(Map<String, dynamic> json) {
    return HourlyData(
      // Handle PascalCase from server
      hour: json['Hour'] ?? json['hour'] ?? 0,
      count: json['Count'] ?? json['count'] ?? 0,
      averageResponseTime:
          (json['AverageResponseTime'] ?? json['averageResponseTime'] ?? 0.0)
              .toDouble(),
    );
  }
}
