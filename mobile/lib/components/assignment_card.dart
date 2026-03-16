import 'package:edu_management/register.dart';

class AssignmentCard extends StatelessWidget {
  const AssignmentCard({super.key, required this.assignment});
  final AssignmentModel? assignment;

  @override
  Widget build(BuildContext context) {
    final dueMessage = DateUtil.getDueMessage(assignment!.date!);
    final dueColor = Helper.geColors(dueMessage);
    final formattedDate = DateFormat('dd MMM yyyy').format(assignment?.date ?? DateTime.now());

    return Container(
      decoration: BoxDecoration(
        color: context.secondaryContainer,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: context.tertiaryContainer.withValues(alpha: 0.15),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Left accent bar
              // Container(
              //   width: 4,
              //   color: dueColor,
              // ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomText(
                              text: assignment?.title,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              maxLine: 2,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 4.0),
                            decoration: BoxDecoration(
                              color: dueColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20.0),
                            ),
                            child: CustomText(
                              text: assignment?.date == null ? '' : dueMessage,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: dueColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12.0),
                      Divider(
                        color: context.tertiaryContainer.withValues(alpha: 0.15),
                        thickness: 0.5,
                        height: 1,
                      ),
                      const SizedBox(height: 12.0),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: dueColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SvgPicture.asset(
                              AppImage.datePicker,
                              color: dueColor,
                              width: 14,
                              height: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          CustomText(
                            text: formattedDate,
                            color: context.tertiaryContainer,
                            fontSize: 13,
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: context.tertiaryContainer.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12,
                              color: context.tertiaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}