import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/main.dart';

/// Utility class to safely get BuildContext from various sources
class ContextHelper {
  /// Checks if a context has MaterialLocalizations
  static bool _hasMaterialLocalizations(BuildContext? context) {
    if (context == null) return false;
    try {
      MaterialLocalizations.of(context);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Gets a valid context from multiple sources with priority:
  /// 1. Provided context (if valid, mounted, and has MaterialLocalizations)
  /// 2. navigatorKey.currentContext (if available, mounted, and has MaterialLocalizations)
  /// 3. GoRouter's navigatorKey.currentContext (if available, mounted, and has MaterialLocalizations)
  /// Returns null if no valid context is found
  static BuildContext? getSafeContext([BuildContext? context]) {
    // First priority: Use provided context if it's valid, mounted, and has MaterialLocalizations
    if (context != null &&
        context.mounted &&
        _hasMaterialLocalizations(context)) {
      return context;
    }

    // Second priority: Try navigatorKey from main.dart
    final navigatorContext = navigatorKey.currentContext;
    if (navigatorContext != null &&
        navigatorContext.mounted &&
        _hasMaterialLocalizations(navigatorContext)) {
      return navigatorContext;
    }

    // Third priority: Try GoRouter's navigatorKey
    try {
      BuildContext? routerContext;

      // First try with navigatorKey context
      if (navigatorContext != null && navigatorContext.mounted) {
        try {
          final router = GoRouter.of(navigatorContext);
          routerContext = router.routerDelegate.navigatorKey.currentContext;
          if (routerContext != null &&
              routerContext.mounted &&
              _hasMaterialLocalizations(routerContext)) {
            return routerContext;
          }
        } catch (e) {
          // GoRouter might not be available in this context
        }
      }

      // Try to get GoRouter from provided context
      if (context != null && context.mounted) {
        try {
          final router = GoRouter.of(context);
          routerContext = router.routerDelegate.navigatorKey.currentContext;
          if (routerContext != null &&
              routerContext.mounted &&
              _hasMaterialLocalizations(routerContext)) {
            return routerContext;
          }
        } catch (e) {
          // GoRouter might not be available
        }
      }
    } catch (e) {
      // GoRouter might not be available, continue
    }

    // Last resort: If we have a context that's mounted but doesn't have MaterialLocalizations,
    // try to find MaterialApp ancestor
    if (context != null && context.mounted) {
      try {
        final materialApp = context
            .findAncestorWidgetOfExactType<MaterialApp>();
        if (materialApp != null) {
          // Try to get context from MaterialApp's navigator
          final navigator = Navigator.of(context, rootNavigator: true);
          final navigatorContext = navigator.context;
          if (navigatorContext.mounted &&
              _hasMaterialLocalizations(navigatorContext)) {
            return navigatorContext;
          }
        }
      } catch (e) {
        // Couldn't find MaterialApp or navigator
      }
    }

    // If navigatorKey context exists but doesn't have MaterialLocalizations,
    // try to find MaterialApp in its tree
    if (navigatorContext != null && navigatorContext.mounted) {
      try {
        final materialApp = navigatorContext
            .findAncestorWidgetOfExactType<MaterialApp>();
        if (materialApp != null) {
          // The navigatorKey context should work if MaterialApp is found
          // But let's verify it has MaterialLocalizations by trying to access it
          try {
            MaterialLocalizations.of(navigatorContext);
            return navigatorContext;
          } catch (e) {
            // Still doesn't have MaterialLocalizations
          }
        }
      } catch (e) {
        // Couldn't find MaterialApp
      }
    }

    return null;
  }

  /// Gets a valid context and throws an error if none is found
  /// Use this when context is absolutely required
  static BuildContext getRequiredContext([BuildContext? context]) {
    final safeContext = getSafeContext(context);
    if (safeContext == null) {
      throw Exception(
        'No valid context available. Make sure the app is initialized and a route is active.',
      );
    }
    return safeContext;
  }

  /// Checks if a context is valid and mounted
  static bool isValidContext(BuildContext? context) {
    return context != null && context.mounted;
  }

  /// Gets ScaffoldMessenger from safe context
  static ScaffoldMessengerState? getScaffoldMessenger([BuildContext? context]) {
    final safeContext = getSafeContext(context);
    if (safeContext == null) return null;
    return ScaffoldMessenger.of(safeContext);
  }

  /// Shows a snackbar using safe context
  static void showSnackBar(SnackBar snackBar, [BuildContext? context]) {
    final scaffoldMessenger = getScaffoldMessenger(context);
    if (scaffoldMessenger != null) {
      scaffoldMessenger.showSnackBar(snackBar);
    }
  }

  /// Hides current snackbar using safe context
  static void hideCurrentSnackBar([BuildContext? context]) {
    final scaffoldMessenger = getScaffoldMessenger(context);
    scaffoldMessenger?.hideCurrentSnackBar();
  }
}
