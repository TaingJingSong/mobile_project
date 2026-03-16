
import "package:edu_management/register.dart";

class BaseButtonV2 extends StatefulWidget {
  const BaseButtonV2({
    super.key,
    this.backgroundColor,
    this.foregroundColor = Colors.transparent,
    this.textColor,
    this.text,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w400,
    this.borderRadius = 8,
    required this.onPressed,
    this.onLongPress,
    this.focusNode,
    this.borderColor,
    this.borderWidth = 1,
    this.elevation = 0,
    this.shape,
    this.style,
    this.isOutline = false,
    this.enabled = true,
    this.paddings = const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
    this.enabledLoading = false, 
    this.loadingWidget,
    this.widget,
  });
  final Color? backgroundColor;
  final Color foregroundColor;
  final Color? textColor;
  final String? text;
  final TextStyle? style;
  final double? fontSize;
  final FontWeight? fontWeight;
  final double borderRadius;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final FocusNode? focusNode;
  final Color? borderColor;
  final double borderWidth;
  final double elevation;
  final WidgetStateProperty<OutlinedBorder?>? shape;
  final EdgeInsets paddings;
  final bool isOutline;
  final bool enabled;
  final bool enabledLoading; 
  final Widget? loadingWidget;
  final Widget? widget;

  @override
  State<BaseButtonV2> createState() => _BaseButtonV2State();
}

class _BaseButtonV2State extends State<BaseButtonV2> with LoadingStateMixin {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: isLoading,
      builder: (_, isLoading, _) {
        return ElevatedButton(
          onPressed: !widget.enabled
              ? null
              : () {
                  try {
                    if (widget.onPressed != null) {
                      withLoading(() => widget.onPressed!());
                    }
                  } catch (e) {
                    debugPrint("Button Pressed Error: $e");
                  }
                },

          onLongPress: widget.onLongPress,
          focusNode: widget.focusNode,
          clipBehavior: Clip.hardEdge,
          style: ButtonStyle(
            elevation: WidgetStateProperty.resolveWith(
              (Set<WidgetState> states) => widget.elevation,
            ),
            backgroundColor: WidgetStateProperty.resolveWith(
              (Set<WidgetState> states) => !widget.enabled
                  ? AppColor.disableColor
                  : widget.isOutline == true
                  ? AppColor.primaryColor.withAlpha(0)
                  : widget.backgroundColor ?? AppColor.primaryColor,
            ),
            foregroundColor: WidgetStateProperty.resolveWith(
              (Set<WidgetState> states) => widget.foregroundColor,
            ),
            overlayColor: WidgetStatePropertyAll(
              widget.backgroundColor == null
                  ? AppColor.primaryColor.withAlpha(10)
                  : widget.backgroundColor!.withAlpha(10),
            ),
            shape:
                widget.shape ??
                WidgetStateProperty.resolveWith(
                  (Set<WidgetState> states) => RoundedRectangleBorder(
                    side: BorderSide(
                      color: !widget.enabled
                          ? AppColor.disableColor
                          : widget.borderColor ?? AppColor.primaryColor,
                      width: widget.borderWidth,
                    ),
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                  ),
                ),
            padding: WidgetStatePropertyAll(widget.paddings),
          ),
          child: Stack(
            children: [
              if(isLoading && widget.enabledLoading) widget.loadingWidget ?? const CircularProgressIndicator.adaptive(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ?widget.widget,
                  Text(
                    widget.text?.tr(context) ?? "",
                    style:
                        widget.style ??
                        TextStyle(
                          fontFamily: 'Poppin',
                          color: widget.isOutline == true
                              ? widget.textColor ?? AppColor.primaryColor
                              : widget.textColor ?? Colors.white,
                          fontWeight: widget.fontWeight,
                          fontSize: widget.fontSize,
                        ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

mixin LoadingStateMixin<T extends StatefulWidget> on State<T> {
  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  Future<R?> withLoading<R>(FutureOr<R> Function() callback) async {
    if (isLoading.value) return null;

    isLoading.value = true;
    try {
      return await callback();
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void dispose() {
    isLoading.dispose();
    super.dispose();
  }
}
