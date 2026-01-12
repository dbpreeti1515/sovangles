// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:go_router/go_router.dart';
// import 'package:sovangels/features/home_section/controllers/map_controller.dart';
// import 'package:sovangels/utils/components/buttons/app_button.dart';
// import 'package:sovangels/utils/components/text/app_text.dart';
// import 'package:sovangels/utils/constants/app_colors.dart';
// import 'package:sovangels/utils/constants/app_sizer.dart';

// class RouteDetailsSheet {
//   static void showRouteDetailsSheet(
//     BuildContext context,
//     MapController mapController,
//   ) {
//     final sizer = AppSizer(context);

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(sizer.w(20))),
//       ),
//       builder: (context) {
//         return ConstrainedBox(
//           constraints: BoxConstraints(maxHeight: sizer.h(500)),
//           child: Container(
//             decoration: BoxDecoration(
//               color: AppColors.white1,
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(sizer.w(20)),
//                 topRight: Radius.circular(sizer.w(20)),
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.black.withAlpha((0.1 * 255).round()),
//                   blurRadius: 10,
//                   offset: const Offset(0, -2),
//                 ),
//               ],
//             ),
//             child: SafeArea(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // Handle bar
//                   Container(
//                     margin: EdgeInsets.only(top: sizer.h(12)),
//                     width: sizer.w(40),
//                     height: sizer.h(4),
//                     decoration: BoxDecoration(
//                       color: AppColors.grey2,
//                       borderRadius: BorderRadius.circular(sizer.w(2)),
//                     ),
//                   ),

//                   Padding(
//                     padding: EdgeInsets.all(sizer.w(16)),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Header with close button
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             AppText(
//                               text: 'Directions',
//                               fontSize: sizer.w(20),
//                               fontWeight: FontWeight.bold,
//                               color: AppColors.black,
//                             ),
//                             GestureDetector(
//                               onTap: () => context.pop(),
//                               child: Icon(
//                                 CupertinoIcons.xmark_circle,
//                                 size: sizer.w(24),
//                                 color: AppColors.grey1,
//                               ),
//                             ),
//                           ],
//                         ),

//                         SizedBox(height: sizer.h(20)),

//                         // Travel Mode Selection
//                         AppText(
//                           text: 'Travel Mode',
//                           fontSize: sizer.w(16),
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.black,
//                         ),
//                         SizedBox(height: sizer.h(12)),

//                         Obx(
//                           () => Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               _buildTravelModeButton(
//                                 sizer: sizer,
//                                 icon: Icons.directions_car,
//                                 label: 'Drive',
//                                 isSelected:
//                                     mapController.selectedTravelMode.value ==
//                                     TravelMode.driving,
//                                 onTap: () => mapController.setTravelMode(
//                                   TravelMode.driving,
//                                 ),
//                               ),
//                               _buildTravelModeButton(
//                                 sizer: sizer,
//                                 icon: Icons.two_wheeler,
//                                 label: 'Two-wheeler',
//                                 isSelected:
//                                     mapController.selectedTravelMode.value ==
//                                     TravelMode.twoWheeler,
//                                 onTap: () => mapController.setTravelMode(
//                                   TravelMode.twoWheeler,
//                                 ),
//                               ),
//                               _buildTravelModeButton(
//                                 sizer: sizer,
//                                 icon: Icons.directions_walk,
//                                 label: 'Walk',
//                                 isSelected:
//                                     mapController.selectedTravelMode.value ==
//                                     TravelMode.walking,
//                                 onTap: () => mapController.setTravelMode(
//                                   TravelMode.walking,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),

//                         SizedBox(height: sizer.h(24)),

//                         // Route Details
//                         Obx(() {
//                           if (mapController.routeDistance.value.isEmpty &&
//                               mapController.routeDuration.value.isEmpty) {
//                             return const SizedBox.shrink();
//                           }

//                           return Container(
//                             padding: EdgeInsets.all(sizer.w(16)),
//                             decoration: BoxDecoration(
//                               color: AppColors.lightWhite,
//                               borderRadius: BorderRadius.circular(sizer.w(12)),
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(
//                                   Icons.access_time,
//                                   size: sizer.w(20),
//                                   color: AppColors.primary,
//                                 ),
//                                 SizedBox(width: sizer.w(12)),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       AppText(
//                                         text: mapController.routeDuration.value,
//                                         fontSize: sizer.w(16),
//                                         fontWeight: FontWeight.bold,
//                                         color: AppColors.black,
//                                       ),
//                                       SizedBox(height: sizer.h(4)),
//                                       AppText(
//                                         text: mapController.routeDistance.value,
//                                         fontSize: sizer.w(14),
//                                         color: AppColors.greyText,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//                         }),

//                         SizedBox(height: sizer.h(20)),

//                         // Action Buttons
//                         Row(
//                           children: [
//                             Expanded(
//                               child: AppButton(
//                                 onPressed: () {
//                                   // Show directions functionality
//                                   _showDirections(context, mapController);
//                                 },
//                                 width: double.infinity,
//                                 height: sizer.h(48),
//                                 text: 'Directions',
//                                 textColor: AppColors.white,
//                                 color: AppColors.primary,
//                                 borderRadius: sizer.w(12),
//                               ),
//                             ),
//                             SizedBox(width: sizer.w(12)),
//                             Expanded(
//                               child: AppButton(
//                                 onPressed: () {
//                                   // Save route functionality
//                                   _saveRoute(context, mapController);
//                                 },
//                                 width: double.infinity,
//                                 height: sizer.h(48),
//                                 text: 'Save',
//                                 textColor: AppColors.primary,
//                                 color: AppColors.white,
//                                 borderRadius: sizer.w(12),
//                                 borderColor: AppColors.primary,
//                               ),
//                             ),
//                           ],
//                         ),

//                         SizedBox(height: sizer.h(12)),

//                         // Start Navigation Button
//                         Obx(
//                           () => AppButton(
//                             onPressed:
//                                 (mapController
//                                             .selectedRouteId
//                                             .value
//                                             .isNotEmpty ||
//                                         mapController.polylines.isNotEmpty) &&
//                                     mapController.pickupLocation.value !=
//                                         null &&
//                                     mapController.destinationLocation.value !=
//                                         null
//                                 ? () {
//                                     if (!mapController.isNavigating.value) {
//                                       mapController.startAutomaticTracking();
//                                       context.pop();
//                                     } else {
//                                       mapController.stopNavigation();
//                                     }
//                                   }
//                                 : null,
//                             width: double.infinity,
//                             height: sizer.h(48),
//                             text: mapController.isNavigating.value
//                                 ? 'Stop Navigation'
//                                 : 'Start',
//                             textColor: AppColors.white,
//                             color: mapController.isNavigating.value
//                                 ? AppColors.red
//                                 : AppColors.goldenAmber,
//                             borderRadius: sizer.w(12),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   static Widget _buildTravelModeButton({
//     required AppSizer sizer,
//     required IconData icon,
//     required String label,
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     return Expanded(
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           margin: EdgeInsets.symmetric(horizontal: sizer.w(4)),
//           padding: EdgeInsets.symmetric(
//             vertical: sizer.h(16),
//             horizontal: sizer.w(12),
//           ),
//           decoration: BoxDecoration(
//             color: isSelected
//                 ? AppColors.primary.withOpacity(0.1)
//                 : AppColors.white,
//             borderRadius: BorderRadius.circular(sizer.w(12)),
//             border: Border.all(
//               color: isSelected ? AppColors.primary : AppColors.grey2,
//               width: isSelected ? 2 : 1,
//             ),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(
//                 icon,
//                 size: sizer.w(28),
//                 color: isSelected ? AppColors.primary : AppColors.greyText,
//               ),
//               SizedBox(height: sizer.h(8)),
//               AppText(
//                 text: label,
//                 fontSize: sizer.w(12),
//                 fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//                 color: isSelected ? AppColors.primary : AppColors.greyText,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   static void _showDirections(
//     BuildContext context,
//     MapController mapController,
//   ) {
//     // You can implement directions view here
//     // For now, just show a snackbar or navigate to a directions screen
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Directions feature coming soon')),
//     );
//   }

//   static void _saveRoute(BuildContext context, MapController mapController) {
//     // You can implement save route functionality here
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text('Route saved successfully')));
//   }
// }
