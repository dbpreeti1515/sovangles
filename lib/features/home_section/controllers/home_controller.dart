// import 'package:get/get.dart';

// class HomeController extends GetxController {
//   // Observable variables
//   final RxString _welcomeMessage = 'Welcome to Home'.obs;
//   final RxInt _visitCount = 0.obs;
//   final RxBool _isLoading = false.obs;

//   // Getters
//   String get welcomeMessage => _welcomeMessage.value;
//   int get visitCount => _visitCount.value;
//   bool get isLoading => _isLoading.value;

//   @override
//   void onInit() {
//     super.onInit();
//     _incrementVisitCount();
//   }

//   // Method to increment visit count
//   void _incrementVisitCount() {
//     _visitCount.value++;
//   }

//   // Method to update welcome message
//   void updateWelcomeMessage(String message) {
//     _welcomeMessage.value = message;
//   }

//   // Method to simulate loading
//   void simulateLoading() {
//     _isLoading.value = true;
//     Future.delayed(const Duration(seconds: 2), () {
//       _isLoading.value = false;
//     });
//   }

//   // Method to get personalized greeting
//   String get personalizedGreeting {
//     final hour = DateTime.now().hour;
//     if (hour < 12) {
//       return 'Good Morning!';
//     } else if (hour < 17) {
//       return 'Good Afternoon!';
//     } else {
//       return 'Good Evening!';
//     }
//   }
// }
