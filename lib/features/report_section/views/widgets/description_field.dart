// import 'package:flutter/material.dart';
// import 'package:sovangels/utils/components/textfields/app_textfield.dart';
// import 'package:sovangels/utils/constants/app_colors.dart';
// import 'package:sovangels/utils/constants/app_sizer.dart';
// import 'package:sovangels/utils/constants/app_strings.dart';
// import 'package:sovangels/utils/components/text/app_text.dart';
// import 'package:sovangels/features/report_section/controller/reports_controller.dart';

// class DescriptionField extends StatelessWidget {
//   final ReportsController controller;
//   final AppSizer sizer;

//   const DescriptionField({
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
//           text: AppStrings.description(context),
//           fontSize: sizer.w(14),
//           fontWeight: FontWeight.w500,
//           color: AppColors.shelterBlack,
//         ),
//         SizedBox(height: sizer.w(4)),
//         AppTextfield(
//           maxLines: 3,
//           hintText: AppStrings.provideDetailsAboutWhatHappened(context),
//           hintFontSize: sizer.w(12),
//         ),
//       ],
//     );
//   }
// }
