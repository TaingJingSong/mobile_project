import 'package:edu_management/register.dart';

class CheckAttendanceScreen extends StatelessWidget {
  const CheckAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<CheckAttendanceController>(
      builder: (context, model, child) {
        return Scaffold(
          appBar: CustomAppBar(
            title: 'Take Attendance',
            actions: [
              if (model.selectedMembers.isNotEmpty)
                GestureDetector(
                  onTap: () => model.onSubmit(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 0.5),
                    ),
                    child: const CustomText(
                      text: 'Submit',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          body: _BuildBody(model: model),
        );
      },
      model: CheckAttendanceController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final CheckAttendanceController model;

  @override
  Widget build(BuildContext context) {
    final members = model.classData?.members
            ?.where((e) => e.role == 'MEMBER')
            .toList() ??
        [];

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // ── Class info + date picker ──────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: context.secondaryContainer,
              border: Border(
                bottom: BorderSide(
                  color: context.tertiaryContainer.withValues(alpha: 0.12),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              spacing: 12,
              children: [
                // Class initials badge
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      model.classData?.name?.trim().split(' ').take(2).map((w) => w[0]).join().toUpperCase() ?? '?',
                      style: const TextStyle(
                        color: Color(0xFF0B6CE0),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      CustomText(
                        text: model.classData?.name,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        maxLine: 1,
                      ),
                      if (model.schedule != null)
                        Row(
                          spacing: 6,
                          children: [
                            Icon(Icons.access_time_rounded, size: 12, color: context.tertiaryContainer),
                            CustomText(
                              text: '${DateUtil.format12Time(model.schedule?.startTime ?? '')} – ${DateUtil.format12Time(model.schedule?.endTime ?? '')}',
                              fontSize: 12,
                              color: context.tertiaryContainer,
                            ),
                            if (model.schedule?.room != null) ...[
                              Container(
                                width: 3, height: 3,
                                decoration: BoxDecoration(
                                  color: context.tertiaryContainer.withValues(alpha: 0.4),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Icon(Icons.meeting_room_outlined, size: 12, color: context.tertiaryContainer),
                              CustomText(
                                text: model.schedule!.room!,
                                fontSize: 12,
                                color: context.tertiaryContainer,
                              ),
                            ],
                          ],
                        )
                      else
                        const CustomText(
                          text: 'No schedule matched',
                          fontSize: 11,
                          color: Color(0xFFFF6B6B),
                        ),
                    ],
                  ),
                ),

                GestureDetector(
                  onTap: () => model.onPickDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: model.schedule != null
                          ? const Color(0xFF0B6CE0).withValues(alpha: 0.08)
                          : const Color(0xFFFF6B6B).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: model.schedule != null
                            ? const Color(0xFF0B6CE0).withValues(alpha: 0.2)
                            : const Color(0xFFFF6B6B).withValues(alpha: 0.2),
                        width: 0.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        CustomText(
                          text: DateFormat('dd').format(model.attendanceDate ?? DateTime.now()),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: model.schedule != null
                              ? const Color(0xFF0B6CE0)
                              : const Color(0xFFFF6B6B),
                        ),
                        CustomText(
                          text: DateFormat('MMM').format(model.attendanceDate ?? DateTime.now()).toUpperCase(),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: model.schedule != null
                              ? const Color(0xFF0B6CE0)
                              : const Color(0xFFFF6B6B),
                        ),
                        // const SizedBox(height: 2),
                        // Icon(
                        //   Icons.edit_calendar_outlined,
                        //   size: 10,
                        //   color: model.schedule != null
                        //       ? const Color(0xFF0B6CE0).withValues(alpha: 0.6)
                        //       : const Color(0xFFFF6B6B).withValues(alpha: 0.6),
                        // ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (model.schedule == null)
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFFF6B6B).withValues(alpha: 0.2),
                  width: 0.5,
                ),
              ),
              child: Row(
                spacing: 10,
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.event_busy_outlined, size: 16, color: Color(0xFFFF6B6B)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        const CustomText(
                          text: 'No schedule on this day',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFF6B6B),
                        ),
                        CustomText(
                          text: model.availableDays.isEmpty
                              ? 'No schedules configured for this class'
                              : 'This class runs on: ${model.availableDays}',
                          fontSize: 11,
                          color: const Color(0xFFFF6B6B),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Row(
              children: [
                Container(
                  width: 3, height: 14,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B6CE0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                CustomText(
                  text: '${members.length} Students',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => model.markAll(AttendanceStatus.present),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColor.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      spacing: 4,
                      children: [
                        Icon(Icons.check_circle_rounded, size: 13, color: AppColor.green),
                        CustomText(
                          text: 'Mark All Present',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColor.green,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Student list ──────────────────────────────────────────────
          Expanded(
            child: members.isEmpty
                ? const Center(child: EmptyWidget(text: 'No members in this class'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                    itemCount: members.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final member = members[index];
                      final status = model.records[member.id];
                      return _AttendanceTile(
                        member: member,
                        status: status,
                        onStatusChanged: (s) => model.setStatus(member.id!, s),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceTile extends StatelessWidget {
  const _AttendanceTile({
    required this.member,
    required this.status,
    required this.onStatusChanged,
  });

  final Members member;
  final AttendanceStatus? status;
  final ValueChanged<AttendanceStatus> onStatusChanged;

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final words = name.trim().split(' ');
    if (words.length >= 2) return '${words[0][0]}${words[1][0]}'.toUpperCase();
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final name = member.memberUser?.fullName;
    final hasImage = member.memberUser?.imageLink?.isNotEmpty ?? false;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: context.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
        // border: Border.all(
        //   color: status != null
        //       ? status!.color.withValues(alpha: 0.25)
        //       : context.tertiaryContainer.withValues(alpha: 0.12),
        //   width: status != null ? 1 : 0.5,
        // ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Status color bar
              // AnimatedContainer(
              //   duration: const Duration(milliseconds: 200),
              //   width: 4,
              //   color: selectedColor,
              // ),

              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    spacing: 12,
                    children: [
                      // Avatar
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          color: const Color(0xFF3D5FA0).withValues(alpha: 0.1),
                        ),
                        child: hasImage
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: DynamicImage(
                                  path: member.memberUser?.imageLink,
                                  width: 42,
                                  height: 42,
                                ),
                              )
                            : Center(
                                child: Text(
                                  _getInitials(name),
                                  style: const TextStyle(
                                    color: Color(0xFF3D5FA0),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                      ),

                      // Name
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 3,
                          children: [
                            CustomText(text: name, fontSize: 14, fontWeight: FontWeight.w500, maxLine: 1),
                            if (status != null)
                              Row(
                                key: ValueKey(status),
                                spacing: 4,
                                children: [
                                  Icon(status!.icon, size: 11, color: status!.color),
                                  CustomText(text: status!.label, fontSize: 11, fontWeight: FontWeight.w500, color: status!.color),
                                ],
                              )
                            else
                              CustomText(text: 'Not marked', fontSize: 11, color: context.tertiaryContainer.withValues(alpha: 0.5)),
                          ],
                        ),
                      ),

                      // Status buttons
                      Row(
                        spacing: 6,
                        children: AttendanceStatus.values.map((s) {
                          final isSelected = status == s;
                          return GestureDetector(
                            onTap: () => onStatusChanged(s),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? s.color.withValues(alpha: 0.15)
                                    : context.tertiaryContainer.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: isSelected
                                      ? s.color.withValues(alpha: 0.4)
                                      : Colors.transparent,
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                s.icon,
                                size: 17,
                                color: isSelected
                                    ? s.color
                                    : context.tertiaryContainer.withValues(alpha: 0.35),
                              ),
                            ),
                          );
                        }).toList(),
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

enum AttendanceStatus {
  present,
  absent,
  late,
  permission;

  String get label => switch (this) {
    AttendanceStatus.present    => 'Present',
    AttendanceStatus.absent     => 'Absent',
    AttendanceStatus.late       => 'Late',
    AttendanceStatus.permission => 'Permission',
  };

  IconData get icon => switch (this) {
    AttendanceStatus.present    => Icons.check_circle_rounded,
    AttendanceStatus.absent     => Icons.cancel_rounded,
    AttendanceStatus.late       => Icons.watch_later_rounded,
    AttendanceStatus.permission => Icons.assignment_ind_rounded,
  };

  Color get color => switch (this) {
    AttendanceStatus.present    => AppColor.green,
    AttendanceStatus.absent     => AppColor.absentText,
    AttendanceStatus.late       => AppColor.cheeseColor,
    AttendanceStatus.permission => const Color(0xFF0B9FD8),
  };

  String get apiValue => switch (this) {
    AttendanceStatus.present    => 'PRESENT',
    AttendanceStatus.absent     => 'ABSENT',
    AttendanceStatus.late       => 'LATE',
    AttendanceStatus.permission => 'PERMISSION',
  };
}