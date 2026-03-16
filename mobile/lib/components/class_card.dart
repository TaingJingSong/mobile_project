import 'package:edu_management/register.dart';

class ClassCard extends StatelessWidget {
  const ClassCard({super.key, required this.data});
  final Class data;

  Color _generateColor(String name) {
    final colors = [
      const Color(0xFF0B6CE0), // primary blue
      const Color(0xFF0B9FD8), // cyan-blue
      const Color(0xFF0B8FA0), // teal-blue
      const Color(0xFF3D5FA0), // slate-blue
      const Color(0xFF5B6CE0), // periwinkle
      const Color(0xFF0B7ACC), // mid blue
      const Color(0xFF1A8FD1), // sky blue
      const Color(0xFF2E6DB4), // steel blue
    ];
    final index = name.isNotEmpty ? name.codeUnitAt(0) % colors.length : 0;
    return colors[index];
  }

  String _getInitials(String name) {
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = _generateColor(data.name ?? '');
    final adminName = data.members
        ?.firstWhereOrNull((m) => m.role == 'OWNER')
        ?.memberUser
        ?.fullName;
    final schedule = data.schedules?.firstOrNull;
    final timeRange =
        '${DateUtil.format12Time(schedule?.startTime ?? '')} - ${DateUtil.format12Time(schedule?.endTime ?? '')}';
    final room = schedule?.room ?? '-';

    return GestureDetector(
      onTap: () => context.push(Routes.classDetailView, extra: data.id),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.0),
          color: context.secondaryContainer,
          border: Border.all(
            width: 0.5,
            color: context.tertiaryContainer.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.08),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.0),
          child: Column(
            children: [
              // Accent top bar
              // Container(
              //   height: 4,
              //   decoration: BoxDecoration(
              //     gradient: LinearGradient(
              //       colors: [accentColor, accentColor.withValues(alpha: 0.4)],
              //     ),
              //   ),
              // ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                child: Column(
                  children: [
                    // Header row: avatar + name + teacher
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Avatar circle with initials
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(
                              _getInitials(data.name ?? ''),
                              style: TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: data.name,
                                fontWeight: FontWeight.w600,
                                maxLine: 1,
                                fontSize: 17,
                              ),
                              if (adminName != null) ...[
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person_outline_rounded,
                                      size: 13,
                                      color: context.tertiaryContainer,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: CustomText(
                                        text: adminName,
                                        color: context.tertiaryContainer,
                                        fontSize: 13,
                                        maxLine: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Divider(
                      color: context.tertiaryContainer.withValues(alpha: 0.2),
                      thickness: 0.5,
                      height: 1,
                    ),
                    const SizedBox(height: 16),

                    // Info chips row
                    Row(
                      children: [
                        _InfoChip(
                          icon: Icons.access_time_rounded,
                          label: timeRange,
                          accentColor: accentColor,
                        ),
                        const SizedBox(width: 10),
                        _InfoChip(
                          icon: Icons.meeting_room_outlined,
                          label: room,
                          accentColor: accentColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: accentColor),
            const SizedBox(width: 6),
            Flexible(
              child: CustomText(
                text: label,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                maxLine: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}