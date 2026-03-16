
import 'package:edu_management/register.dart';

class CoreViewModel extends ChangeNotifier 
  with 
    LoadingControllerMixin, 
    AutoDisposeMixin
  {

  bool _busy = false;
  bool get busy => _busy;
  bool _disposed = false;

  bool get disposed => _disposed;

  CoreViewModel() {
    bindLoader(GlobalOverlay.instance.showLoader, GlobalOverlay.instance.hideLoader);
    initModel();
  }

  void setBusy(bool value, {bool useOverlayLoader = false}) {
    _busy = value;
    notifyListeners();

    // Optional: automatically connect busy state to overlay
    if (useOverlayLoader) {
      if (value) {
        showLoader();
      } else {
        hideLoader();
      }
    }
  }

  /// Initialize model, only for initial setup, like late variables, not for heavy tasks
  void initModel() {}
  void onDispose() {}

  @override
  void dispose() {
    Logger.log(name: '$runtimeType', 'Disposed');
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }
}


mixin AutoDisposeMixin on ChangeNotifier {
  final List _resources = [];

  /// Register controller to dispose automatically
  T create<T>(T controller) {
    _resources.add(controller);
    return controller;
  }

  @override
  void dispose() {
    for (final res in _resources) {
      try {
        if (res is ChangeNotifier) {
          res.dispose();
        } 
        else if (res is TextEditingController) {
          res.dispose();
        } 
        else if (res is ScrollController) {
          res.dispose();
        } 
        else if (res is PageController) {
          res.dispose();
        } 
        else if (res is TabController) {
          res.dispose();
        } 
        else if (res is AnimationController) {
          res.dispose();
        } 
        else if (res is FocusNode) {
          res.dispose();
        } 
        else if (res is OverlayEntry) {
          res.remove();
        } 
        else if (res is StreamSubscription) {
          res.cancel();
        } 
        else if (res is Timer) {
          res.cancel();
        }

        Logger.log(name: res.runtimeType.toString(), 'Disposed');
      } catch (e) {
        Logger.log(name: 'AutoDisposeMixin', 'Dispose error: $e');
      }
    }

    _resources.clear();
    super.dispose();
  }
}