import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/constants/app_svgs.dart';
import 'package:sovangels/core/utils/app_text.dart';

void showEmergencyAlertDialog(BuildContext context) {
  int countdown = 10;
  late Timer timer;

  // Show the dialog
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final RxInt secondsLeft = countdown.obs;
      AppSizer as = AppSizer(context);
      var mq = MediaQuery.of(context).size;
      // Start countdown
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (secondsLeft.value > 0) {
          secondsLeft.value--;
        } else {
          t.cancel();
          // context.pop();
          // _sendEmergencyAlert();
        }
      });

      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(as.w(20)),
        ),
        child: SizedBox(
          width: mq.width * .95,
          child: Padding(
            padding: EdgeInsets.all(as.w(10)),
            child: Obx(
              () => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Alert icon
                  Lottie.asset(
                    "assets/json/emergency.json",
                    width: as.w(80),
                    height: as.h(80),
                  ),
                  SizedBox(height: as.h(10)),
                  // Title
                  AppText(
                    text: "Emergency Alert",
                    fontSize: as.w(20),
                    fontWeight: FontWeight.w700,
                    color: AppColors.redAlert,
                  ),

                  SizedBox(height: as.h(8)),

                  // Description
                  AppText(
                    text:
                        "This will notify your nearby users and your emergency contacts",
                    fontSize: as.w(14),
                    color: AppColors.redAlertText,
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.w400,
                  ),

                  SizedBox(height: as.h(16)),

                  // Countdown
                  AppText(
                    text: "${secondsLeft.value}",
                    fontSize: as.w(40),
                    fontWeight: FontWeight.bold,
                    color: AppColors.red,
                  ),
                  AppText(
                    text:
                        "Sending alert automatically in ${secondsLeft.value}\n seconds",
                    fontSize: as.w(13),
                    color: AppColors.greyText,
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.w500,
                    maxLines: 2,
                  ),
                  SizedBox(height: as.h(20)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      text: "This alert will:",
                      fontSize: as.w(14),
                      fontWeight: FontWeight.w500,
                      color: AppColors.black1,
                    ),
                  ),
                  SizedBox(height: as.h(12)),
                  _buildAlertPoint(
                    as: as,
                    imageUrl: AppSvgs.groupIcon,
                    text: "Notify users within 1km radius",
                  ),
                  _buildAlertPoint(
                    as: as,
                    imageUrl: AppSvgs.phoneIcon,
                    text: "Alert your emergency contacts",
                  ),
                  _buildAlertPoint(
                    as: as,
                    imageUrl: AppSvgs.locationIcon,
                    text: "Share your exact location",
                  ),

                  _buildAlertPoint(
                    as: as,
                    imageUrl: AppSvgs.shieldIcon,
                    text: "Automatically contact authorities",
                  ),

                  SizedBox(height: as.h(20)),

                  // Buttons
                  ElevatedButton.icon(
                    onPressed: () {
                      timer.cancel();
                      Navigator.of(context).pop();
                      _sendEmergencyAlert();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: Size(double.infinity, as.h(45)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(as.w(10)),
                      ),
                    ),
                    icon: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.white,
                    ),
                    label: const Text("Send Alert Now"),
                  ),

                  SizedBox(height: as.h(10)),

                  OutlinedButton(
                    onPressed: () {
                      timer.cancel();
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(double.infinity, as.h(45)),
                      side: BorderSide(color: Colors.grey.shade400),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(as.w(10)),
                      ),
                    ),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(color: Colors.black87),
                    ),
                  ),

                  SizedBox(height: as.h(20)),

                  // Current location
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(as.w(12)),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(as.w(10)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Current Location",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                        SizedBox(height: as.h(6)),
                        const Text(
                          "3517 W. Gray St. Utica, Pennsylvania 57867",
                          style: TextStyle(color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  ).then((_) {
    // Ensure timer stops if dialog closed early
    if (timer.isActive) timer.cancel();
  });
}

// Helper widget for the list items
Widget _buildAlertPoint({
  required AppSizer as,
  required String imageUrl,
  required String text,
}) {
  return Padding(
    padding: EdgeInsets.only(bottom: as.h(6)),
    child: Row(
      children: [
        SvgPicture.asset(
          imageUrl,
          width: as.w(18),
          height: as.h(18),
          fit: BoxFit.scaleDown,
        ),
        SizedBox(width: as.w(8)),
        Expanded(
          child: AppText(
            text: text,
            fontSize: as.w(13),
            color: AppColors.black1,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

void _sendEmergencyAlert() {
  // Fluttertoast.showToast(
  //   msg: "Emergency alert has been sent successfully.",
  //   toastLength: Toast.LENGTH_SHORT,
  //   gravity: ToastGravity.BOTTOM,
  //   timeInSecForIosWeb: 1,
  //   backgroundColor: Colors.red,
  //   textColor: Colors.white,
  //   fontSize: 16.0,
  // );
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:sovangels/core/constants/app_colors.dart';
// import 'package:sovangels/modules/tab_bar_controller/sos/controllers/sos_controller.dart';

// class SosScreen extends StatelessWidget {
//   const SosScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     // Initialize the GetX controller
//     final SosController controller = Get.put(SosController());

//     return Scaffold(
//       backgroundColor: AppColors.white1,
//       appBar: AppBar(
//         backgroundColor: AppColors.white,
//         elevation: 0,
//         title: const Text(
//           'SOS',
//           style: TextStyle(
//             color: AppColors.primary,
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         centerTitle: true,
//       ),
//       body: Obx(
//         () => Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 120,
//                 height: 120,
//                 decoration: BoxDecoration(
//                   color: controller.isSosActive ? Colors.orange : Colors.red,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color:
//                           (controller.isSosActive ? Colors.orange : Colors.red)
//                               .withOpacity(0.3),
//                       blurRadius: 20,
//                       spreadRadius: 5,
//                     ),
//                   ],
//                 ),
//                 child: Icon(
//                   controller.isSosActive ? Icons.check : Icons.warning,
//                   size: 60,
//                   color: AppColors.white,
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Text(
//                 controller.isSosActive ? 'SOS SENT!' : 'Emergency SOS',
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: controller.isSosActive ? Colors.orange : Colors.red,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 controller.isSosActive
//                     ? 'Emergency alert has been sent!'
//                     : 'Press the button below to send emergency alert',
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(fontSize: 16, color: AppColors.grey1),
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 controller.emergencyStatus,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.primary,
//                 ),
//               ),
//               const SizedBox(height: 32),
//               ElevatedButton(
//                 onPressed: controller.isSosActive
//                     ? null
//                     : () => controller.sendSosAlert(),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: controller.isSosActive
//                       ? Colors.grey
//                       : Colors.red,
//                   foregroundColor: AppColors.white,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 40,
//                     vertical: 16,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                 ),
//                 child: Text(
//                   controller.isSosActive ? 'SOS SENT' : 'SEND SOS',
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               if (controller.emergencyCount > 0) ...[
//                 const SizedBox(height: 16),
//                 TextButton(
//                   onPressed: () => controller.resetEmergencyCount(),
//                   child: const Text(
//                     'Reset Count',
//                     style: TextStyle(color: AppColors.grey1),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
