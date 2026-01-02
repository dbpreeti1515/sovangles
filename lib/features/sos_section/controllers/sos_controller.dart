import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/features/sos_section/models/send_sos_model.dart';
import 'package:sovangels/features/sos_section/models/sos_model.dart';
import 'package:sovangels/features/sos_section/views/widgets/emergency_snackbar.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/helper/context_helper.dart';
import 'package:sovangels/features/sos_section/views/screens/sos_screen.dart'
    as sos_screen;



class SosController extends GetxController {
  BuildContext? context;
  SosController({this.context});
  // Observable variable for SOS button state
  final isSnackBarActive = false.obs;
  final isLoading = false.obs;

  var sendSosData = Rxn<SendSosData>();
  var sosModel = Rxn<SosData>();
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
  Future<void> sendEmergencyAlert([BuildContext? context]) async {
    final safeContext = ContextHelper.getSafeContext(context ?? this.context);

    // if (isOnChatDetailScreen(safeContext)) {
    //   log('🚫 SOS UI suppressed on ChatDetailScreen');
    //   return;
    // }

    // rest of your code stays SAME
  }


  // ------------------- Dependency Injection -----------------
  final HomeRepo homeRepo = HomeRepo();

  // Restore emergency snackbar if it was active
  Future<void> restoreEmergencySnackBar([BuildContext? context]) async {
    try {
      if (suppressSnackBar.value) {
        log('🚫 Restore blocked (chat screen active)');
        return;
      }
      final isActive = await getEmergencyAlertStatus();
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
      }
    } catch (e) {
      log('Error restoring emergency snackbar: $e');
      // On error, set to false to be safe
      isSnackBarActive.value = false;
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
  // Future<void> sendEmergencyAlert([BuildContext? context]) async {
  //   // Get safe context from multiple sources
  //   final safeContext = ContextHelper.getSafeContext(context ?? this.context);
  //
  //   try {
  //     isLoading.value = true;
  //     final response = await homeRepo.sendEmergencyAlert();
  //     final sendSosModel = SendSosModel.fromJson(response);
  //     if (sendSosModel.status == true) {
  //       log('response: ${sendSosModel.message}');
  //       sendSosData.value = sendSosModel.data;
  //       // Get context BEFORE closing dialog to ensure we have valid context
  //       final snackbarContext = ContextHelper.getSafeContext(safeContext);
  //
  //       if (snackbarContext != null) {
  //         final alertTitle = AppStrings.alertSentSuccessfully(snackbarContext);
  //
  //         // Show snackbar IMMEDIATELY after API success (before closing dialog)
  //         emergencySnackBar(context: snackbarContext, title: alertTitle);
  //
  //         // Close dialog after snackbar is shown
  //         Future.delayed(const Duration(milliseconds: 300), () {
  //           if (safeContext != null && safeContext.mounted) {
  //             try {
  //               safeContext.pop();
  //             } catch (e) {
  //               // Dialog might already be closed
  //             }
  //           }
  //
  //           // Automatically show the dialog (pop) after snackbar is shown
  //           Future.delayed(const Duration(milliseconds: 500), () {
  //             final dialogContext = ContextHelper.getSafeContext(
  //               snackbarContext,
  //             );
  //             if (dialogContext != null) {
  //               // Call the dialog function from sos_screen.dart
  //               // This will show the alert details dialog
  //               sos_screen.sendEmergencyAlert(dialogContext);
  //             }
  //           });
  //         });
  //       } else {
  //         // If context not available immediately, close dialog and retry
  //         if (safeContext != null && safeContext.mounted) {
  //           try {
  //             safeContext.pop();
  //           } catch (e) {
  //             // Dialog might already be closed
  //           }
  //         }
  //
  //         // Retry after a short delay
  //         Future.delayed(const Duration(milliseconds: 200), () {
  //           final retryContext = ContextHelper.getSafeContext();
  //           if (retryContext != null) {
  //             final alertTitle = AppStrings.alertSentSuccessfully(retryContext);
  //             emergencySnackBar(context: retryContext, title: alertTitle);
  //
  //             // Show dialog after snackbar
  //             Future.delayed(const Duration(milliseconds: 800), () {
  //               final dialogContext = ContextHelper.getSafeContext(
  //                 retryContext,
  //               );
  //               if (dialogContext != null) {
  //                 sos_screen.sendEmergencyAlert(dialogContext);
  //               }
  //             });
  //           }
  //         });
  //       }
  //
  //       // Share location
  //       await shareCurrentLocationToWhatsApp(safeContext);
  //       // Fluttertoast.showToast(msg: response['message'] ?? '');
  //     }
  //   } catch (e, stackTrace) {
  //     log('error: $e');
  //     log('stackTrace: $stackTrace');
  //
  //     final errorContext = ContextHelper.getSafeContext(safeContext);
  //     if (errorContext != null) {
  //       Fluttertoast.showToast(
  //         msg: e.toString().replaceAll("Error during communication", ''),
  //       );
  //     }
  //
  //     // Try to close dialog if context is available
  //     if (safeContext != null && safeContext.mounted) {
  //       try {
  //         safeContext.pop();
  //       } catch (e) {
  //         // Dialog might already be closed
  //       }
  //     }
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  // ------------------- Cancel Emergency Alert -----------------
  Future<void> cancelEmergencyAlert([BuildContext? context]) async {
    final safeContext = ContextHelper.getSafeContext(context ?? this.context);

    try {
      isLoading.value = true;
      final response = await homeRepo.cancelEmergencyAlert();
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
}
