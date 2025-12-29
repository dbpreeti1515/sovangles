import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sovangels/data/data sources/local/user_prefrence.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/features/sos_section/views/widgets/emergency_snackbar.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/helper/context_helper.dart';
import 'package:sovangels/features/sos_section/views/screens/sos_screen.dart'
    as sos_screen;

class SosController extends GetxController {
  BuildContext? context;
  SosController({this.context});
  // Observable variable for SOS button state
  final RxBool _isSosActive = false.obs;
  final isSnackBarActive = false.obs;
  final isLoading = false.obs;

  final RxInt _emergencyCount = 0.obs;
  final RxInt _nearbyUsersCount = 12.obs;
  final RxInt _emergencyContactsCount = 3.obs;
  final RxInt _emergencyTime = 30.obs;

  final Rx<Position?> _userPosition = Rx<Position?>(null);
  final UserPreferences _userPreferences = UserPreferences();

  bool get isSosActive => _isSosActive.value;
  int get emergencyCount => _emergencyCount.value;
  int get nearbyUsersCount => _nearbyUsersCount.value;
  int get emergencyContactsCount => _emergencyContactsCount.value;
  int get emergencyTime => _emergencyTime.value;

  @override
  void onInit() {
    super.onInit();
    _loadEmergencySnackBarStatus();
  }

  // Load emergency snackbar status from local storage
  Future<void> _loadEmergencySnackBarStatus() async {
    try {
      final isActive = await _userPreferences.getEmergencySnackBarStatus();
      // Only set the value, but don't show snackbar here (context might not be ready)
      // The snackbar will be restored in restoreEmergencySnackBar() when context is available
      isSnackBarActive.value = isActive;
    } catch (e) {
      log('Error loading emergency snackbar status: $e');
      isSnackBarActive.value = false;
    }
  }

  // Save emergency snackbar status to local storage
  Future<void> saveEmergencySnackBarStatus(bool isActive) async {
    try {
      await _userPreferences.setEmergencySnackBarStatus(isActive);
      isSnackBarActive.value = isActive;
    } catch (e) {
      log('Error saving emergency snackbar status: $e');
    }
  }

  // Restore emergency snackbar if it was active
  Future<void> restoreEmergencySnackBar([BuildContext? context]) async {
    try {
      final isActive = await _userPreferences.getEmergencySnackBarStatus();
      if (isActive) {
        // Update the context if provided
        if (context != null && context.mounted) {
          this.context = context;
        }

        // Get safe context from multiple sources
        final safeContext = ContextHelper.getSafeContext(
          context ?? this.context,
        );

        if (safeContext != null) {
          // Restore the snackbar
          final alertTitle = AppStrings.alertSentSuccessfully(safeContext);
          Future.delayed(const Duration(milliseconds: 500), () {
            // Get fresh context after delay
            final delayedContext = ContextHelper.getSafeContext(safeContext);
            if (delayedContext != null) {
              // Show the snackbar - this will also set isSnackBarActive to true
              emergencySnackBar(context: delayedContext, title: alertTitle);
            } else {
              // If context is not available, keep status but don't show snackbar
              // It will be restored when context becomes available
              log(
                'Context not available for restoring snackbar, will retry later',
              );
            }
          });
        } else {
          // Context not available now, but keep status active
          // It will be restored when context becomes available
          log('Context not available for restoring snackbar, will retry later');
        }
      } else {
        // Make sure status is false if not active
        isSnackBarActive.value = false;
        // Clear any stale status
        await _userPreferences.setEmergencySnackBarStatus(false);
      }
    } catch (e) {
      log('Error restoring emergency snackbar: $e');
      // On error, set to false to be safe
      isSnackBarActive.value = false;
      await _userPreferences.setEmergencySnackBarStatus(false);
    }
  }

  Future<bool> requestLocationPermission([BuildContext? context]) async {
    final safeContext = ContextHelper.getSafeContext(context ?? this.context);
    if (safeContext == null) {
      log('No context available for location permission request');
      return false;
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Fluttertoast.showToast(
        msg: AppStrings.pleaseEnableLocationServicesToContinue(safeContext),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      Fluttertoast.showToast(
        msg: AppStrings.locationPermissionRequired(safeContext),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      Fluttertoast.showToast(
        msg: AppStrings.pleaseEnableLocationPermissionFromSettings(safeContext),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return false;
    }

    return true;
  }

  Future<Position?> _getCurrentLocation() async {
    final safeContext = ContextHelper.getSafeContext(context);
    final hasPermission = await requestLocationPermission(safeContext);
    if (!hasPermission) return null;

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    _userPosition.value = position;
    return position;
  }

  Future<void> shareCurrentLocationToWhatsApp([BuildContext? context]) async {
    final safeContext = ContextHelper.getSafeContext(context ?? this.context);
    if (safeContext == null) {
      log('No context available for sharing location');
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;

      final location = await _getCurrentLocation();
      if (location == null) {
        Fluttertoast.showToast(
          msg: AppStrings.unableToFetchCurrentLocation(safeContext),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        return;
      }

      final mapsUrl =
          'https://sovangels.com//map_screen?/q=${location.latitude},${location.longitude}';

      final message = '${AppStrings.myCurrentLocation(safeContext)}: $mapsUrl';
      await Share.share(
        message,
        subject: AppStrings.myCurrentLocation(safeContext),
      );
    } catch (e) {
      final errorContext = ContextHelper.getSafeContext(safeContext);
      if (errorContext != null) {
        Fluttertoast.showToast(
          msg: AppStrings.somethingWentWrong(errorContext),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------- Send Emergency Alert -----------------
  Future<void> sendEmergencyAlert([BuildContext? context]) async {
    // Get safe context from multiple sources
    final safeContext = ContextHelper.getSafeContext(context ?? this.context);

    try {
      isLoading.value = true;
      final response = await HomeRepo().sendEmergencyAlert();
      if (response['status'] == true) {
        log('response: ${response['message']}');
        await saveEmergencySnackBarStatus(true);

        // Get context BEFORE closing dialog to ensure we have valid context
        final snackbarContext = ContextHelper.getSafeContext(safeContext);

        if (snackbarContext != null) {
          final alertTitle = AppStrings.alertSentSuccessfully(snackbarContext);

          // Show snackbar IMMEDIATELY after API success (before closing dialog)
          emergencySnackBar(context: snackbarContext, title: alertTitle);

          // Close dialog after snackbar is shown
          Future.delayed(const Duration(milliseconds: 300), () {
            if (safeContext != null && safeContext.mounted) {
              try {
                safeContext.pop();
              } catch (e) {
                // Dialog might already be closed
              }
            }

            // Automatically show the dialog (pop) after snackbar is shown
            Future.delayed(const Duration(milliseconds: 500), () {
              final dialogContext = ContextHelper.getSafeContext(
                snackbarContext,
              );
              if (dialogContext != null) {
                // Call the dialog function from sos_screen.dart
                // This will show the alert details dialog
                sos_screen.sendEmergencyAlert(dialogContext);
              }
            });
          });
        } else {
          // If context not available immediately, close dialog and retry
          if (safeContext != null && safeContext.mounted) {
            try {
              safeContext.pop();
            } catch (e) {
              // Dialog might already be closed
            }
          }

          // Retry after a short delay
          Future.delayed(const Duration(milliseconds: 200), () {
            final retryContext = ContextHelper.getSafeContext();
            if (retryContext != null) {
              final alertTitle = AppStrings.alertSentSuccessfully(retryContext);
              emergencySnackBar(context: retryContext, title: alertTitle);

              // Show dialog after snackbar
              Future.delayed(const Duration(milliseconds: 800), () {
                final dialogContext = ContextHelper.getSafeContext(
                  retryContext,
                );
                if (dialogContext != null) {
                  sos_screen.sendEmergencyAlert(dialogContext);
                }
              });
            }
          });
        }

        // Share location
        await shareCurrentLocationToWhatsApp(safeContext);
        // Fluttertoast.showToast(msg: response['message'] ?? '');
      }
    } catch (e, stackTrace) {
      log('error: $e');
      log('stackTrace: $stackTrace');

      final errorContext = ContextHelper.getSafeContext(safeContext);
      if (errorContext != null) {
        Fluttertoast.showToast(
          msg: e.toString().replaceAll("Error during communication", ''),
        );
      }

      // Try to close dialog if context is available
      if (safeContext != null && safeContext.mounted) {
        try {
          safeContext.pop();
        } catch (e) {
          // Dialog might already be closed
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------- Cancel Emergency Alert -----------------
  Future<void> cancelEmergencyAlert([BuildContext? context]) async {
    final safeContext = ContextHelper.getSafeContext(context ?? this.context);

    try {
      isLoading.value = true;
      final response = await HomeRepo().cancelEmergencyAlert();
      if (response['status'] == true) {
        log('response: ${response['message']}');

        // Hide snackbar IMMEDIATELY after API success (first priority)
        // Use the controller's stored context (where snackbar was shown) as primary method
        bool snackbarHidden = false;

        // Method 1: Use controller's stored context (most reliable - this is where snackbar was shown)
        if (this.context != null && this.context!.mounted) {
          try {
            final messenger = ScaffoldMessenger.of(this.context!);
            messenger.hideCurrentSnackBar();
            messenger.clearSnackBars();
            snackbarHidden = true;
            log('Snackbar hidden using controller context');
          } catch (e) {
            log('Failed to hide snackbar with controller context: $e');
          }
        }

        // Method 2: If not hidden, try with safeContext
        if (!snackbarHidden && safeContext != null && safeContext.mounted) {
          try {
            final messenger = ScaffoldMessenger.of(safeContext);
            messenger.hideCurrentSnackBar();
            messenger.clearSnackBars();
            snackbarHidden = true;
            log('Snackbar hidden using safeContext');
          } catch (e) {
            log('Failed to hide snackbar with safeContext: $e');
          }
        }

        // Method 3: Try with fresh context from navigatorKey
        if (!snackbarHidden) {
          try {
            final freshContext = ContextHelper.getSafeContext();
            if (freshContext != null) {
              final messenger = ScaffoldMessenger.of(freshContext);
              messenger.hideCurrentSnackBar();
              messenger.clearSnackBars();
              snackbarHidden = true;
              log('Snackbar hidden using fresh context');
            }
          } catch (e) {
            log('Failed to hide snackbar with fresh context: $e');
          }
        }

        // Method 4: Last resort - try all contexts with root navigator
        if (!snackbarHidden) {
          final contextsToTry = [
            this.context,
            safeContext,
            ContextHelper.getSafeContext(),
          ].where((ctx) => ctx != null && ctx.mounted).toList();

          for (final ctx in contextsToTry) {
            try {
              final rootNavigator = Navigator.of(ctx!, rootNavigator: true);
              final rootContext = rootNavigator.context;
              final messenger = ScaffoldMessenger.of(rootContext);
              messenger.hideCurrentSnackBar();
              messenger.clearSnackBars();
              snackbarHidden = true;
              log('Snackbar hidden using root navigator');
              break;
            } catch (e) {
              // Continue to next context
            }
          }
        }

        if (!snackbarHidden) {
          log('WARNING: Could not hide snackbar - all methods failed');
        }

        // Update status immediately
        await saveEmergencySnackBarStatus(false);
        isSnackBarActive.value = false;

        // Show toast message
        if (safeContext != null) {
          Fluttertoast.showToast(msg: response['message'] ?? '');
        }

        // Close all dialogs (bottom sheet and main dialog from sendEmergencyAlert)
        // Use root navigator to ensure we close the dialog shown with useRootNavigator: true
        if (safeContext != null && safeContext.mounted) {
          try {
            // First, close the bottom sheet (if still open)
            safeContext.pop();

            // Then close the main dialog from sendEmergencyAlert
            // Use root navigator since the dialog was shown with useRootNavigator: true
            Future.delayed(const Duration(milliseconds: 150), () {
              final dialogContext = ContextHelper.getSafeContext(safeContext);
              if (dialogContext != null && dialogContext.mounted) {
                try {
                  // Close the main dialog using root navigator
                  Navigator.of(dialogContext, rootNavigator: true).pop();
                } catch (e) {
                  // Dialog might already be closed, try regular pop
                  try {
                    dialogContext.pop();
                  } catch (e2) {
                    // Both methods failed, dialog already closed
                  }
                }
              }
            });
          } catch (e) {
            // Dialog might already be closed, try with root navigator
            try {
              if (safeContext.mounted) {
                Navigator.of(safeContext, rootNavigator: true).pop();
              }
            } catch (e2) {
              // All methods failed
            }
          }
        }
      }
    } catch (e, stackTrace) {
      log('error: $e');
      log('stackTrace: $stackTrace');

      // Try to close dialog if context is available
      if (safeContext != null && safeContext.mounted) {
        try {
          safeContext.pop();
          safeContext.pop();
        } catch (e) {
          // Dialog might already be closed
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> getEmergencyAlertStatus() async {
    final response = await HomeRepo().getEmergencyAlertStatus();
    try {
      isLoading.value = true;
      if (response['status'] == true) {
        log('response: $response');
        return true;
      } else {
        return false;
      }
    } catch (e) {
      log('error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
