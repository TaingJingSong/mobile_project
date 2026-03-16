import 'package:edu_management/register.dart';

class CustomBottomSheet extends StatelessWidget {
  const CustomBottomSheet({
    super.key,
    this.items = const [],
    this.title,
  });

  final List<BottomSheetItem> items;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.tertiaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Optional title
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Row(
                  children: [
                    CustomText(
                      text: title,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.tertiaryContainer,
                    ),
                  ],
                ),
              ),
              Divider(
                color: context.tertiaryContainer.withValues(alpha: 0.12),
                thickness: 0.5,
                height: 1,
              ),
            ] else
              const SizedBox(height: 8),

            // Items
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isLast = index == items.length - 1;
                  final itemColor = item.color ?? const Color(0xFF0B6CE0);

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            spacing: 14,
                            children: [
                              // Icon badge
                              if (item.icon != null)
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: itemColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      item.icon!,
                                      width: 18,
                                      height: 18,
                                      color: itemColor,
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: itemColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: itemColor,
                                    ),
                                  ),
                                ),

                              // Label
                              Expanded(
                                child: CustomText(
                                  text: item.label,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: item.color,
                                ),
                              ),

                              // Chevron
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 13,
                                color: context.tertiaryContainer.withValues(alpha: 0.35),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!isLast)
                        Divider(
                          indent: 64,
                          color: context.tertiaryContainer.withValues(alpha: 0.1),
                          thickness: 0.5,
                          height: 1,
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BottomSheetItem {
  String? id;
  String label;
  String? icon;
  Color? color;

  BottomSheetItem({this.id, required this.label, this.icon, this.color});
}