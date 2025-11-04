// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:sovangels/utils/constants/app_colors.dart';
// import 'package:sovangels/utils/constants/app_sizer.dart';
// import 'package:sovangels/utils/components/text/app_text.dart';
// import 'package:sovangels/features/report_section/controller/reports_controller.dart';

// class SeveritySlider extends StatelessWidget {
//   final ReportsController controller;
//   final AppSizer sizer;

//   const SeveritySlider({
//     super.key,
//     required this.controller,
//     required this.sizer,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         AppText(
//           text: 'Severity Level',
//           fontSize: sizer.w(14),
//           fontWeight: FontWeight.w500,
//         ),
//         SizedBox(height: sizer.h(5)),
//         Obx(
//           () => Column(
//             children: [
//               SliderTheme(
//                 data: SliderTheme.of(context).copyWith(
//                   trackHeight: 8,
//                   activeTrackColor: controller.severityLevel.value == 0
//                       ? AppColors.primary
//                       : controller.severityLevel.value == 1
//                       ? AppColors.goldenAmber
//                       : AppColors.red,
//                   inactiveTrackColor: Colors.grey.shade200,
//                   thumbColor: Colors.white,
//                   thumbShape: const RoundSliderThumbShape(
//                     enabledThumbRadius: 7,
//                   ),
//                   overlayShape: SliderComponentShape.noOverlay,
//                   trackShape: const RoundedRectSliderTrackShape(),
//                 ),
//                 child: Slider(
//                   value: controller.severityLevel.value,
//                   min: 0,
//                   max: 2,
//                   divisions: 2,
//                   activeColor: controller.severityLevel.value == 0
//                       ? AppColors.primary
//                       : controller.severityLevel.value == 1
//                       ? AppColors.goldenAmber
//                       : AppColors.red,
//                   inactiveColor: AppColors.grey2,
//                   onChanged: (value) => controller.setSeverityLevel(value),
//                 ),
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   AppText(
//                     text: 'Very Low',
//                     fontSize: sizer.w(12),
//                     fontWeight: FontWeight.w400,
//                     color: controller.severityLevel.value == 0
//                         ? AppColors.primary
//                         : AppColors.grey1,
//                   ),
//                   AppText(
//                     text: 'Normal',
//                     fontSize: sizer.w(12),
//                     fontWeight: FontWeight.w400,
//                     color: controller.severityLevel.value == 1
//                         ? AppColors.goldenAmber
//                         : AppColors.grey1,
//                   ),
//                   AppText(
//                     text: 'Critical',
//                     fontSize: sizer.w(12),
//                     fontWeight: FontWeight.w400,
//                     color: controller.severityLevel.value == 2
//                         ? AppColors.red
//                         : AppColors.grey1,
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
