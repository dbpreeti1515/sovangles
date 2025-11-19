// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:sovangels/utils/constants/app_colors.dart';
// import 'package:sovangels/utils/constants/app_strings.dart';
// import 'package:sovangels/utils/constants/app_svgs.dart';
// import 'package:sovangels/utils/components/text/app_text.dart';

// class AchievementCard extends StatelessWidget {
//   final String title;
//   final List<AchievementItem> achievements;
//   const AchievementCard({
//     super.key,
//     required this.title,
//     required this.achievements,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final mq = MediaQuery.of(context).size;
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.black.withAlpha((.1 * 255).round()),
//             blurRadius: 10,
//             offset: const Offset(0, 1),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               SvgPicture.asset(
//                 AppSvgs.achievementIcon,
//                 colorFilter: ColorFilter.mode(Colors.black87, BlendMode.srcIn),
//                 width: mq.width * 0.06,
//                 height: mq.width * 0.06,
//               ),
//               SizedBox(width: mq.width * 0.02),
//               AppText(
//                 text: AppStrings.achievement(context),
//                 fontSize: mq.width * 0.032,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.black,
//               ),
//             ],
//           ),
//           SizedBox(height: mq.width * 0.02),
//           // Achievement list
//           Column(
//             children: achievements
//                 .map((a) => _AchievementTile(item: a))
//                 .toList(),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _AchievementTile extends StatelessWidget {
//   final AchievementItem item;
//   const _AchievementTile({required this.item});

//   @override
//   Widget build(BuildContext context) {
//     final mq = MediaQuery.of(context).size;
//     final Color bgColor = item.isEarned
//         ? AppColors.greenContainer
//         : AppColors.greyContainer;
//     final Color iconColor = item.isEarned ? AppColors.green : AppColors.grey1;
//     final Color imageColor = item.isEarned ? AppColors.green : AppColors.grey1;

//     return Padding(
//       padding: EdgeInsets.symmetric(
//         vertical: mq.width * 0.01,
//         horizontal: mq.width * 0.03,
//       ),
//       child: Container(
//         height: mq.width * 0.2,
//         alignment: Alignment.center,
//         padding: EdgeInsets.symmetric(horizontal: mq.width * 0.03),
//         decoration: BoxDecoration(
//           color: bgColor,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color: item.isEarned ? AppColors.green : AppColors.greyBorder,
//             width: mq.width * 0.001,
//           ),
//         ),
//         child: Row(
//           children: [
//             Container(
//               alignment: Alignment.center,
//               height: mq.width * 0.08,
//               width: mq.width * 0.08,
//               padding: EdgeInsets.all(mq.width * 0.02),
//               decoration: BoxDecoration(
//                 color: imageColor.withAlpha((.1 * 255).round()),
//                 borderRadius: BorderRadius.circular(mq.width * 1),
//               ),
//               child: SvgPicture.asset(
//                 item.imageUrl,
//                 colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
//                 width: mq.width * 0.06,
//                 height: mq.width * 0.06,
//                 fit: BoxFit.scaleDown,
//               ),
//             ),
//             SizedBox(width: mq.width * 0.015),
//             SizedBox(
//               width: mq.width * 0.4,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   AppText(
//                     text: item.title,
//                     fontSize: mq.width * 0.032,
//                     fontWeight: FontWeight.w500,
//                     color: item.isEarned ? AppColors.green : AppColors.greyText,
//                     maxLines: 1,
//                   ),
//                   SizedBox(height: mq.width * 0.005),
//                   AppText(
//                     text: item.subtitle,
//                     fontSize: mq.width * 0.029,

//                     fontWeight: FontWeight.w400,
//                     color: item.isEarned ? AppColors.green : AppColors.greyText,
//                     maxLines: 2,
//                   ),
//                 ],
//               ),
//             ),
//             Spacer(),
//             if (item.isEarned)
//               Container(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: mq.width * 0.02,
//                   vertical: mq.width * 0.01,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.green.shade100,
//                   borderRadius: BorderRadius.circular(mq.width * 0.015),
//                 ),
//                 child: AppText(
//                   text: 'Earned',
//                   fontSize: mq.width * 0.027,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.green,
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class AchievementItem {
//   final String title;
//   final String subtitle;
//   final bool isEarned;
//   final String imageUrl;
//   AchievementItem({
//     required this.title,
//     required this.subtitle,
//     this.isEarned = false,
//     required this.imageUrl,
//   });
// }
