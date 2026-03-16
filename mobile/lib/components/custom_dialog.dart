import 'package:edu_management/register.dart';

class CustomDialog extends StatelessWidget {
  const CustomDialog({
    super.key,
    this.title,
    this.message,
    this.content,
    this.leftButton,
    this.rightButton = const CustomDialogButton(label: 'Confirm'),
    this.items = const [],
    this.type = DialogType.none,
  });

  final String? title;
  final String? message;
  final Widget? content;
  final CustomDialogButton? leftButton;
  final CustomDialogButton? rightButton;
  final List<DialogItem> items;
  final DialogType type;

  // Icon + color per type
  _DialogStyle get _style => switch (type) {
    DialogType.success => const _DialogStyle(icon: Icons.check_circle_rounded,  color: Color(0xFF43C6AC)),
    DialogType.error   => const _DialogStyle(icon: Icons.cancel_rounded,        color: Color(0xFFFF6B6B)),
    DialogType.warning => const _DialogStyle(icon: Icons.warning_amber_rounded, color: Color(0xFFFFA94D)),
    DialogType.info    => const _DialogStyle(icon: Icons.info_rounded,          color: Color(0xFF0B6CE0)),
    DialogType.none    => const _DialogStyle(icon: null,                        color: Color(0xFF0B6CE0)),
  };

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          color: context.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: items.isEmpty
              ? _buildContent(context)
              : _buildItems(context),
        ),
      ),
    );
  }

  // ── Standard dialog ────────────────────────────────────────────────────
  Widget _buildContent(BuildContext context) {
    final style = _style;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Gradient top bar
        // Container(
        //   height: 4,
        //   decoration: BoxDecoration(
        //     gradient: LinearGradient(
        //       colors: [style.color, style.color.withValues(alpha: 0.3)],
        //     ),
        //   ),
        // ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon + title row
              Row(
                spacing: 12,
                children: [
                  if (style.icon != null)
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: style.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(style.icon, color: style.color, size: 22),
                    ),
                  Expanded(
                    child: CustomText(
                      text: title,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              if (title != null) const SizedBox(height: 12),

              // Divider
              Divider(
                color: context.tertiaryContainer.withValues(alpha: 0.15),
                thickness: 0.5,
                height: 1,
              ),
              const SizedBox(height: 14),

              // Message / content
              content ??
                  CustomText(
                    text: message,
                    fontSize: 14,
                    color: context.tertiaryContainer,
                    fontWeight: FontWeight.w400,
                  ),

              const SizedBox(height: 20),

              // Buttons
              Row(
                spacing: 10,
                children: [
                  if (leftButton != null)
                    Expanded(
                      child: _DialogActionButton(
                        label: leftButton!.label,
                        icon: leftButton!.icon,
                        onPressed: () => leftButton?.onPressed != null
                            ? leftButton?.onPressed?.call()
                            : context.pop(),
                        isPrimary: false,
                        color: context.tertiaryContainer,
                      ),
                    ),
                  if (rightButton != null)
                    Expanded(
                      child: _DialogActionButton(
                        label: rightButton!.label,
                        icon: rightButton!.icon,
                        onPressed: () => rightButton?.onPressed != null
                            ? rightButton?.onPressed?.call()
                            : context.pop(),
                        isPrimary: true,
                        color: style.color,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Items list dialog ──────────────────────────────────────────────────
  Widget _buildItems(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        if (title != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: context.tertiaryContainer.withValues(alpha: 0.12),
                  width: 0.5,
                ),
              ),
            ),
            child: CustomText(text: title, fontSize: 13, fontWeight: FontWeight.w600, color: context.tertiaryContainer),
          ),
        ],
        // Items
        ...items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isLast = index == items.length - 1;

          return GestureDetector(
            onTap: item.onPressed,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom: BorderSide(
                          color: context.tertiaryContainer.withValues(alpha: 0.1),
                          width: 0.5,
                        ),
                      ),
              ),
              child: Row(
                spacing: 14,
                children: [
                  if (item.icon != null)
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B6CE0).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: SvgPicture.asset(item.icon!, width: 18, height: 18, color: const Color(0xFF0B6CE0)),
                      ),
                    ),
                  Expanded(
                    child: CustomText(text: item.label, fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, size: 13, color: context.tertiaryContainer.withValues(alpha: 0.4)),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ── Action button ──────────────────────────────────────────────────────────
class _DialogActionButton extends StatelessWidget {
  const _DialogActionButton({
    required this.label,
    required this.onPressed,
    required this.isPrimary,
    required this.color,
    this.icon,
  });

  final String label;
  final String? icon;
  final VoidCallback onPressed;
  final bool isPrimary;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: isPrimary ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            if (icon != null)
              SvgPicture.asset(icon!, width: 16, height: 16, color: isPrimary ? Colors.white : color),
            CustomText(
              text: label,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isPrimary ? Colors.white : color,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Supporting types ───────────────────────────────────────────────────────
enum DialogType { none, success, error, warning, info }

class _DialogStyle {
  final IconData? icon;
  final Color color;
  const _DialogStyle({required this.icon, required this.color});
}

class CustomDialogButton {
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  const CustomDialogButton({required this.label, this.icon, this.onPressed});
}

class DialogItem {
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  const DialogItem({required this.label, this.icon, this.onPressed});
}