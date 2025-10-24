import 'package:flutter/material.dart';

class AppRes {
  late BuildContext context;
  static late double width;
  static late double height;
  static late BuildContext appContext;
  AppRes.init(this.context) {
    width = MediaQuery.sizeOf(context).width;
    height = MediaQuery.sizeOf(context).height;
    appContext = context;
  }
}

class AppSizer {
  static late double width;
  static late double height;

  AppSizer(BuildContext context) {
    width = MediaQuery.sizeOf(context).width;
    height = MediaQuery.sizeOf(context).height;
  }
  double w(double inputWidth) => width * (inputWidth / 430);

  double h(double inputHeight) => height * (inputHeight / 932);
}
