import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class CrashReportingService {
  static Future<void> initialize() async {
    if (kDebugMode) {
      print('⚠️ Crash reporting disabled in debug mode');
      return;
    }

    await SentryFlutter.init(
      (options) {
        options.dsn = 'https://your-sentry-dsn@sentry.io/project-id';
        options.environment = kReleaseMode ? 'production' : 'staging';
        options.release = '1.0.0'; // App version
        options.tracesSampleRate = 0.2; // 20% performance monitoring
        options.enableAutoPerformanceTracing = true;
        options.attachScreenshot = true;
        options.attachViewHierarchy = true;
        
        // Set user context on init
        options.beforeSend = (event, {hint}) async {
          // Filter out certain errors if needed
          return event;
        };
      },
    );

    print('✅ Sentry crash reporting initialized');
  }

  /// Log a custom error
  static void logError(
    dynamic error,
    StackTrace stackTrace, {
    String? context,
    Map<String, dynamic>? extras,
  }) {
    if (kDebugMode) {
      print('ERROR: $error\n$stackTrace');
      return;
    }

    Sentry.captureException(
      error,
      stackTrace: stackTrace,
      hint: context != null ? Hint.withMap({'context': context}) : null,
    );

    if (extras != null) {
      Sentry.configureScope((scope) {
        extras.forEach((key, value) {
          scope.setExtra(key, value);
        });
      });
    }
  }

  /// Log a custom message
  static void logMessage(
    String message, {
    SentryLevel level = SentryLevel.info,
    Map<String, dynamic>? extras,
  }) {
    if (kDebugMode) {
      print('LOG [$level]: $message');
      return;
    }

    Sentry.captureMessage(
      message,
      level: level,
    );

    if (extras != null) {
      Sentry.configureScope((scope) {
        extras.forEach((key, value) {
          scope.setExtra(key, value);
        });
      });
    }
  }

  /// Set user context
  static void setUser({
    required String id,
    String? email,
    String? username,
    Map<String, dynamic>? extras,
  }) {
    Sentry.configureScope((scope) {
      scope.setUser(SentryUser(
        id: id,
        email: email,
        username: username,
        data: extras,
      ));
    });
  }

  /// Clear user context (on logout)
  static void clearUser() {
    Sentry.configureScope((scope) {
      scope.setUser(null);
    });
  }

  /// Add breadcrumb for debugging
  static void addBreadcrumb({
    required String message,
    String? category,
    Map<String, dynamic>? data,
    SentryLevel level = SentryLevel.info,
  }) {
    Sentry.addBreadcrumb(Breadcrumb(
      message: message,
      category: category,
      data: data,
      level: level,
      timestamp: DateTime.now(),
    ));
  }

  /// Track navigation
  static void trackNavigation(String screenName) {
    addBreadcrumb(
      message: 'Navigated to $screenName',
      category: 'navigation',
      level: SentryLevel.info,
    );
  }

  /// Track user action
  static void trackAction(String action, {Map<String, dynamic>? properties}) {
    addBreadcrumb(
      message: action,
      category: 'user_action',
      data: properties,
      level: SentryLevel.info,
    );
  }
}

// Usage in main.dart:
// void main() async {
//   await CrashReportingService.initialize();
//   
//   FlutterError.onError = (details) {
//     CrashReportingService.logError(
//       details.exception,
//       details.stack ?? StackTrace.current,
//       context: 'Flutter Error',
//     );
//   };
//   
//   runApp(MyApp());
// }
