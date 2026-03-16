import 'package:flutter/material.dart';

mixin LoadingControllerMixin on ChangeNotifier {
  late void Function() showLoader;
  late void Function() hideLoader;
  bool isShowingLoader = false;

  void bindLoader(void Function() show, void Function() hide) {
    showLoader = () {
      isShowingLoader = true;
      show();
    };
    hideLoader = () {
      isShowingLoader = false;
      hide();
    };
  }
}