import 'package:edu_management/register.dart';
import 'package:provider/provider.dart';

/// Enum to control the behavior of CoreView
enum CoreViewMode {
  /// Default mode, wrap whole widget with Consumer
  reactive, 
  /// No Consumer wrapper, no rebuild
  stateless, 
  /// Wrap with ChangeNotifierProvider only, and can implement with Consumer, or Selector
  selective, 
}

typedef CoreViewBuilder<T> = Widget Function(BuildContext context, T model, Widget? child);

class CoreView<T extends ChangeNotifier> extends StatefulWidget {
  final CoreViewMode mode; 
  final CoreViewBuilder<T> builder;
  final T model;
  final Widget? child;
  final Function(T) onModelReady;
  final Function(T)? onDispose;
  final bool shareState;

  const CoreView({
    super.key,
    this.mode = CoreViewMode.reactive,
    required this.builder,
    required this.model,
    this.child,
    required this.onModelReady,
    this.onDispose,
    this.shareState = false,
  });

  @override
  State<CoreView<T>> createState() => _CoreViewState<T>();
}

class _CoreViewState<T extends ChangeNotifier> extends State<CoreView<T>> {
  late T model;

  @override
  void initState() {
    super.initState();
    Logger.log(name: '${widget.runtimeType}', 'Init State');

    model = widget.model;

    // Set up global loading
    if (model is LoadingControllerMixin) {
      (model as LoadingControllerMixin).bindLoader(GlobalOverlay.instance.showLoader, GlobalOverlay.instance.hideLoader); 
    }
    widget.onModelReady(model);
  }

  @override
  void dispose() {
    Logger.log(name: '${widget.runtimeType}', 'Disposed');
    if (widget.onDispose != null && !widget.shareState) {
      widget.onDispose!(model);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    switch (widget.mode) {
      case CoreViewMode.stateless: 
        content = Builder(
          builder: (context) => widget.builder(context, model, widget.child)
        );
        break;
      case CoreViewMode.selective: 
        content = Builder(
          builder: (context) => widget.builder(context, model, widget.child)
        );
      break;
        case CoreViewMode.reactive: 
        content = Consumer<T>(builder: widget.builder, child: widget.child);
        break;
    }

    if (widget.shareState) {
      return content;
    }

    return ChangeNotifierProvider<T>(
      create: (context) => model,
      child: content,
    );
  }
}