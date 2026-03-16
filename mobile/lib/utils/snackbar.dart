import 'package:edu_management/register.dart';

enum SnackBarType { success, error, info, warning }

void showSnackBar({required String message, SnackBarType type = SnackBarType.info}) {
  final context = GlobalKeySingleton.instance.rootNavigatorKey.currentContext;
  if (context == null) return;

  ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      content: _SnackBarContent(message: message, type: type),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      duration: const Duration(seconds: 3),
    ),
  );
}

class _SnackBarContent extends StatelessWidget {
  const _SnackBarContent({required this.message, required this.type});

  final String message;
  final SnackBarType type;

  _SnackBarStyle get _style => switch (type) {
    SnackBarType.success => const _SnackBarStyle(
        icon: Icons.check_circle_rounded,
        color: Color(0xFF43C6AC),
        label: 'Success',
      ),
    SnackBarType.error => const _SnackBarStyle(
        icon: Icons.cancel_rounded,
        color: Color(0xFFFF6B6B),
        label: 'Error',
      ),
    SnackBarType.warning => const _SnackBarStyle(
        icon: Icons.warning_amber_rounded,
        color: Color(0xFFFFA94D),
        label: 'Warning',
      ),
    SnackBarType.info => const _SnackBarStyle(
        icon: Icons.info_rounded,
        color: Color(0xFF0B6CE0),
        label: 'Info',
      ),
  };

  @override
  Widget build(BuildContext context) {
    final style = _style;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      margin: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      decoration: BoxDecoration(
        color: context.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: style.color.withValues(alpha: 0.25),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: style.color.withValues(alpha: 0.12),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        spacing: 12,
        children: [
          // Icon badge
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: style.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(style.icon, color: style.color, size: 20),
          ),

          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  style.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: style.color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: context.tertiaryContainer,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Dismiss button
          GestureDetector(
            onTap: () => ScaffoldMessenger.maybeOf(context)?.clearSnackBars(),
            child: Icon(
              Icons.close_rounded,
              size: 16,
              color: context.tertiaryContainer.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SnackBarStyle {
  final IconData icon;
  final Color color;
  final String label;
  const _SnackBarStyle({required this.icon, required this.color, required this.label});
}