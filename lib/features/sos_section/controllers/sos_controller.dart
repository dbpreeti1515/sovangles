import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/features/sos_section/models/send_sos_model.dart';
import 'package:sovangels/features/sos_section/models/sos_model.dart';
import 'package:sovangels/features/sos_section/snackbar_helper/global_draggable_snackbar.dart';
import 'package:sovangels/features/sos_section/views/widgets/emergency_snackbar.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/features/sos_section/views/screens/sos_screen.dart'
    as sos_screen;

import '../../../data/data sources/local/user_prefrence.dart';

class SosController extends GetxController {
  final isSnackBarActive = false.obs;
  final isLoading = false.obs;

  /// Tracks whether the SOS "alert details" dialog is currently open.
  final isAlertDialogOpen = false.obs;

  var sendSosData = Rxn<SendSosData>();
  var sosModel = Rxn<SosData>();

  /// When true, auto-restoration of the emergency snackbar is suppressed.
  /// Used for cases like chat screen or when the alert dialog is open.
  final RxBool suppressSnackBar = false.obs;

  final Rx<Position?> _userPosition = Rx<Position?>(null);

  @override
  void onInit() {
    super.onInit();
    getEmergencyAlertStatus().then((value) {
      if (value) {
        isSnackBarActive.value = true;
      }
    });
  }

  // ------------------- Dependency Injection -----------------
  late final HomeRepo homeRepo;

  SosController({HomeRepo? homeRepo}) {
    this.homeRepo = homeRepo ?? HomeRepo();
  }

  // Restore emergency snackbar if it was active
  Future<void> restoreEmergencySnackBar([BuildContext? context]) async {
    try {
      // Don't restore while snackbar/dialog should be visually suppressed
      if (suppressSnackBar.value || isAlertDialogOpen.value) {
        print('*********************************************************');
        return;
      }
      final isActive = await getEmergencyAlertStatus();
      if (isActive) {
        // Set snackbar as active to disable SOS button
        isSnackBarActive.value = true;
        if (context != null) {
          // Restore the snackbar
          final alertTitle = AppStrings.alertSentSuccessfully(context);
          Future.delayed(const Duration(milliseconds: 500), () {
            final navigator = Navigator.of(context, rootNavigator: true);
            //direct disable a sos button
            GlobalDraggableSnackBar.show(
              navigator: navigator,
              child: emergencySnackBarUI(title: alertTitle),
            );
          });
        } else {
          // Context not available now, but keep status active
          // It will be restored when context becomes available
          log('Context not available for restoring snackbar, will retry later');
        }
      } else {
        // Make sure status is false if not active
        isSnackBarActive.value = false;
      }
    } catch (e) {
      log('Error restoring emergency snackbar: $e');
      // On error, set to false to be safe
      isSnackBarActive.value = false;
    }
  }

  Future<bool> requestLocationPermission([BuildContext? context]) async {
    // final safeContext = ContextHelper.getSafeContext(context ?? this.context);
    if (context == null) {
      log('No context available for location permission request');
      return false;
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      showToast(AppStrings.pleaseEnableLocationServicesToContinue(context));
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      showToast(AppStrings.locationPermissionRequired(context));
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      showToast(AppStrings.pleaseEnableLocationPermissionFromSettings(context));
      return false;
    }

    return true;
  }

  Future<Position?> _getCurrentLocation(BuildContext context) async {
    final hasPermission = await requestLocationPermission(context);
    if (!hasPermission) return null;

    final position = await getCurrentPosition();
    _userPosition.value = position;
    return position;
  }

  Future<void> shareCurrentLocationToWhatsApp([
    BuildContext? context,
    SendSosData? sosData,
  ]) async {
    if (context == null) {
      log('No context available for sharing location');
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;

      final location = await _getCurrentLocation(context);
      if (location == null) {
        showToast(AppStrings.unableToFetchCurrentLocation(context));
        return;
      }

      final prefs = UserPreferences();
      final userId = await prefs.getUserId();
      final sosId = sosData?.sosId ?? '';

      final mapsUrl =
          'https://sovangels.com/map_screen?'
          'q=${location.latitude},${location.longitude}'
          '&userId=$userId'
          '&sosId=$sosId';

      final message = '${AppStrings.myCurrentLocation(context)}: $mapsUrl';

      await shareMessage(
        message,
        subject: AppStrings.myCurrentLocation(context),
      );
    } catch (e) {
      showToast(AppStrings.somethingWentWrong(context));
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------- Send Emergency Alert -----------------
  Future<void> sendEmergencyAlert([BuildContext? context]) async {
    // Get safe context from multiple sources
    // final safeContext = ContextHelper.getSafeContext(context ?? this.context);

    try {
      isLoading.value = true;
      final response = await homeRepo.sendEmergencyAlert();
      final sendSosModel = SendSosModel.fromJson(response);
      if (sendSosModel.status == true) {
        log('response: ${sendSosModel.message}');
        sendSosData.value = sendSosModel.data;
        // Set snackbar as active to disable SOS button
        isSnackBarActive.value = true;
        // Get context BEFORE closing dialog to ensure we have valid context
        // final snackbarContext = ContextHelper.getSafeContext(safeContext);

        // Share location
        await shareCurrentLocationToWhatsApp(context, sendSosData.value);

        if (context != null) {
          final alertTitle = AppStrings.alertSentSuccessfully(context);

          // Show snackbar IMMEDIATELY after API success (before closing dialog)
          // emergencySnackBar(context: context, title: alertTitle);
          final navigator = Navigator.of(context, rootNavigator: true);
          GlobalDraggableSnackBar.show(
            navigator: navigator,
            child: emergencySnackBarUI(title: alertTitle),
          );

          // Close dialog after snackbar is shown
          Future.delayed(const Duration(milliseconds: 300), () {
            if (context.mounted) {
              try {
                context.pop();
              } catch (e) {
                // Dialog might already be closed
              }
            }

            // Automatically show the dialog (pop) after snackbar is shown
            Future.delayed(const Duration(milliseconds: 500), () {
              // final context = ContextHelper.getSafeContext(context);
              // Call the dialog function from sos_screen.dart
              // This will show the alert details dialog
              if (context.mounted) {
                openAlertDetailsDialog(context);
              }
            });
          });
        } else {
          // If context not available immediately, close dialog and retry
          if (context != null && context.mounted) {
            try {
              context.pop();
            } catch (e) {
              // Dialog might already be closed
            }
          }

          // Retry after a short delay
          Future.delayed(const Duration(milliseconds: 200), () {
            // final retryContext = ContextHelper.getSafeContext();
            if (context != null) {
              final alertTitle = AppStrings.alertSentSuccessfully(context);
              // emergencySnackBar(context: context, title: alertTitle);
              final navigator = Navigator.of(context, rootNavigator: true);

              GlobalDraggableSnackBar.show(
                navigator: navigator,
                child: emergencySnackBarUI(title: alertTitle),
              );

              // Show dialog after snackbar
              Future.delayed(const Duration(milliseconds: 800), () {
                // final context = ContextHelper.getSafeContext(
                //   retryContext,
                // );
                openAlertDetailsDialog(context);
              });
            }
          });
        }

        // Refresh the latest SOS meta (including createdAt) so UI like
        // the "alert sent" dialog shows the up‑to‑date time without
        // requiring an app restart.
        await getEmergencyAlertStatus();

        // Fluttertoast.showToast(msg: response['message'] ?? '');
      }
    } catch (e, stackTrace) {
      log('error: $e');
      log('stackTrace: $stackTrace');

      // final errorContext = ContextHelper.getSafeContext(context);
      if (context != null) {
        showToast(e.toString().replaceAll("Error during communication", ''));
      }

      // Try to close dialog if context is available
      if (context != null && context.mounted) {
        try {
          context.pop();
        } catch (e) {
          // Dialog might already be closed
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------- Cancel Emergency Alert -----------------
  Future<void> cancelEmergencyAlert({required BuildContext context}) async {
    // final safeContext = ContextHelper.getSafeContext(context ?? this.context);

    try {
      isLoading.value = true;
      final response = await homeRepo.cancelEmergencyAlert();
      if (response['status'] == true) {
        log('response: ${response['message']}');

        if (context.mounted) {
          try {
            GlobalDraggableSnackBar.dismiss();
          } catch (e) {
            log('Failed to hide snackbar with controller context: $e');
          }
        }

        isSnackBarActive.value = false;

        showToast(response['message'] ?? '');

        if (context.mounted) {
          try {
            // First, close the bottom sheet (if still open)
            context.pop();

            // Then close the main dialog from sendEmergencyAlert
            // Use root navigator since the dialog was shown with useRootNavigator: true
            Future.delayed(const Duration(milliseconds: 150), () {
              if (context.mounted) {
                try {
                  Navigator.of(context, rootNavigator: true).pop();
                } catch (e) {
                  try {
                    context.pop();
                  } catch (e2) {
                    // Both methods failed, dialog already closed
                  }
                }
              }
            });
          } catch (e) {
            // Dialog might already be closed, try with root navigator
            try {
              if (context.mounted) {
                Navigator.of(context, rootNavigator: true).pop();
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

      if (context.mounted) {
        try {
          context.pop();
          context.pop();
        } catch (e) {
          // Dialog might already be closed
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> getEmergencyAlertStatus() async {
    try {
      isLoading.value = true;
      final response = await homeRepo.getEmergencyAlertStatus();
      final model = SosModel.fromJson(response);
      if (model.status == true) {
        log('response: ${model.data?.toJson()}');
        sosModel.value = model.data;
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

  /// Opens the SOS "alert details" dialog in a safe, singleton way.
  ///
  /// - Ensures only one dialog instance is open at any time.
  /// - Temporarily suppresses snackbar restoration while the dialog is visible
  ///   so the snackbar never appears above the dialog.
  Future<void> openAlertDetailsDialog(BuildContext context) async {
    // If it's already open, do nothing to avoid stacked dialogs.
    if (isAlertDialogOpen.value) return;

    isAlertDialogOpen.value = true;
    suppressSnackBar.value = true;

    try {
      // This Future completes when the dialog is closed.
      await sos_screen.sendEmergencyAlert(context);
    } catch (e, stackTrace) {
      log('Error while showing alert details dialog: $e');
      log('stackTrace: $stackTrace');
    } finally {
      // Dialog is no longer visible.
      isAlertDialogOpen.value = false;
      suppressSnackBar.value = false;
    }
  }

  // ------------------- Helper Methods -------------------
  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  @visibleForTesting
  Future<Position> getCurrentPosition() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  @visibleForTesting
  Future<void> shareMessage(String message, {String? subject}) async {
    await Share.share(message, subject: subject);
  }
}
