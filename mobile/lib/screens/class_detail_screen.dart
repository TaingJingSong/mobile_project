import 'package:edu_management/register.dart';

class ClassDetailScreen extends StatefulWidget {
  const ClassDetailScreen({super.key});

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return CoreView<ClassDetailController>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: context.scaffoldBackgroundColor,
          appBar: CustomAppBar(
            title: model.classData?.name ?? '',
            actions: [
              GestureDetector(
                onTap: () => showSettingBottomSheet(context, model),
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.settings_outlined, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          body: _BuildBody(model: model),
          floatingActionButton: ((model.owner || model.admin) && (model.tabIndex == model.taps.length - 1 || model.tabIndex == model.taps.length - 3))
              ? FloatingActionButton(
                  onPressed: () => onAdded(context, model),
                  backgroundColor: AppColor.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.add, color: Colors.white),
                )
              : null,
        );
      },
      model: ClassDetailController(),
      onModelReady: (model) => model.onLoad(context, this),
    );
  }

  void onAdded(BuildContext context, ClassDetailController model) async {
    if (model.tabIndex == model.taps.length - 1) {
      context.push(Routes.createAssignView, extra: model.classData?.id);
    }
    else if (model.tabIndex == model.taps.length - 3) {
      final refresh = await context.push<bool?>(Routes.addMemberView, extra: model.classData);
      if (refresh == true && context.mounted) model.onRefresh(context);
    }
  }

  void showSettingBottomSheet(BuildContext context, ClassDetailController model) async {
    final menu = model.owner
        ? model.settingMenus
        : model.admin ? 
        model.settingMenus.where((m) => m.label != 'Delete').toList() : 
        model.settingMenus.where((m) => m.label != 'Delete' && m.label != 'Edit').toList();

    final result = await showModalBottomSheet<BottomSheetItem?>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomBottomSheet(title: 'Class Settings', items: menu),
    );

    switch (result?.label ?? '') {
      case 'Copy Class Code':
        if (model.classData?.inviteCode != null) {
          await Clipboard.setData(ClipboardData(text: model.classData?.inviteCode ?? ''));
          showSnackBar(message: 'Class code copied to clipboard', type: SnackBarType.success);
        }
        break;
      case 'Edit':
        if (!context.mounted) return;
        final isUpdated = await context.push<bool?>(Routes.createClassView, extra: [true, model.classData]);
        if (isUpdated == true && context.mounted) model.onRefresh(context);
        break;
      case 'Delete':
        if (!context.mounted) return;
        model.onDelete(context);
        break;
    }
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final ClassDetailController model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // Tab bar
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: context.tertiaryContainer.withValues(alpha: 0.15),
                  width: 0.5,
                ),
              ),
            ),
            child: TabBar(
              controller: model.tabController,
              tabs: model.taps.map((tap) => Tab(text: tap.label)).toList(),
              dividerHeight: 0,
              indicatorColor: AppColor.primaryColor,
              indicatorWeight: 2.5,
              labelColor: AppColor.primaryColor,
              unselectedLabelColor: context.tertiaryContainer,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              isScrollable: true,
              indicatorSize: TabBarIndicatorSize.tab,
              tabAlignment: TabAlignment.start,
              labelPadding: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: model.tabController,
              children: [
                Overview(model: model),
                Students(model: model),
                Attendances(model: model),
                Assignment(model: model),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Overview extends StatelessWidget {
  const Overview({super.key, required this.model});
  final ClassDetailController model;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator.adaptive(
      onRefresh: () => model.onRefresh(context),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: [
          _buildClassOverview(context),
          const SizedBox(height: 14),
          if (!model.admin && !model.owner)
            _buildOverallAttendance(context),
          if (model.classData?.schedules?.isNotEmpty ?? false) ...[
            const SizedBox(height: 14),
            _buildAllSchedules(context),
          ],
        ],
      ),
    );
  }

  Widget _buildClassOverview(BuildContext context) {
    final data = model.classData;
    return _SectionCard(
      title: 'Class Overview',
      icon: Icons.class_outlined,
      child: Column(
        spacing: 10,
        children: [
          _InfoRow(label: 'Class Name', value: data?.name),
          _InfoRow(label: 'Subject', value: data?.subject?.firstOrNull?.name),
          _InfoRow(label: 'Class ID', value: data?.id.toString()),
          _InfoRow(label: 'Total Members', value: (data?.members?.length ?? 0).toString()),
        ],
      ),
    );
  }

  Widget _buildOverallAttendance(BuildContext context) {
    return _SectionCard(
      title: 'My Overall Attendance',
      icon: Icons.bar_chart_rounded,
      child: Row(
        spacing: 10,
        children: [
          _AttendanceChip(label: 'Present',    count: model.present, color: AppColor.green),
          _AttendanceChip(label: 'Absent',     count: model.absent, color: AppColor.absentText),
          _AttendanceChip(label: 'Permission', count: model.permission, color: AppColor.cheeseColor),
        ],
      ),
    );
  }

  // ── Schedules ────────────────────────────────────────────────────────────
  Widget _buildAllSchedules(BuildContext context) {
    return _SectionCard(
      title: 'Schedules',
      icon: Icons.calendar_month_outlined,
      child: Column(
        spacing: 10,
        children: model.classData?.schedules
                ?.map((s) => _ScheduleCard(schedule: s))
                .toList() ??
            [],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.icon, required this.child});
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.tertiaryContainer.withValues(alpha: 0.12), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            spacing: 8,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 16, color: const Color(0xFF0B6CE0)),
              ),
              CustomText(text: title, fontSize: 14, fontWeight: FontWeight.w600),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: context.tertiaryContainer.withValues(alpha: 0.12), thickness: 0.5, height: 1),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, this.value});
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(text: label, fontSize: 13, color: context.tertiaryContainer, fontWeight: FontWeight.w400),
        CustomText(text: value ?? '-', fontSize: 13, fontWeight: FontWeight.w500),
      ],
    );
  }
}

// ── Attendance chip ────────────────────────────────────────────────────────
class _AttendanceChip extends StatelessWidget {
  const _AttendanceChip({required this.label, required this.count, required this.color});
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2), width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: count.toString(),
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            const SizedBox(height: 2),
            CustomText(text: label, fontSize: 11, fontWeight: FontWeight.w500, color: color),
          ],
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.schedule});
  final Schedules? schedule;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.tertiaryContainer.withValues(alpha: 0.1), width: 0.5),
      ),
      child: Row(
        children: [
          // Day badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: CustomText(
              text: DateUtil.getDayFromWeekday(schedule?.dayOfWeek ?? 0).substring(0, 3).toUpperCase(),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0B6CE0),
            ),
          ),
          const SizedBox(width: 14),
          // Time + room
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: '${DateUtil.format12Time(schedule?.startTime ?? '')} – ${DateUtil.format12Time(schedule?.endTime ?? '')}',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(height: 3),
                Row(
                  spacing: 4,
                  children: [
                    Icon(Icons.meeting_room_outlined, size: 12, color: context.tertiaryContainer),
                    CustomText(text: schedule?.room ?? '-', fontSize: 12, color: context.tertiaryContainer),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Attendances extends StatelessWidget {
  const Attendances({super.key, required this.model});
  final ClassDetailController model;

  bool get _isAdminOrOwner {
    final me = GlobalUserSingleton.instance.user;
    return model.classData?.members?.any(
          (m) => m.memberUser?.id == me?.id &&
              (m.role == 'ADMIN' || m.role == 'OWNER'),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return _isAdminOrOwner
        ? _AdminAttendanceView(model: model)
        : _MemberAttendanceView(model: model);
  }
}

// ── Admin / Owner view ─────────────────────────────────────────────────────
class _AdminAttendanceView extends StatelessWidget {
  const _AdminAttendanceView({required this.model});
  final ClassDetailController model;

  @override
  Widget build(BuildContext context) {
    final members = model.classData?.members
            ?.where((m) => m.role == 'MEMBER')
            .toList() ??
        [];

    // Group attendances by userId
    final Map<String, List<AttendanceModel>> attendanceByUser = {};
    for (final a in model.classData?.attendances ?? <AttendanceModel>[]) {
      attendanceByUser.putIfAbsent(a.userId, () => []).add(a);
    }

    return RefreshIndicator.adaptive(
      onRefresh: () => model.onRefresh(context),
      child: CustomScrollView(
        slivers: [
          // ── Take attendance button ───────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: GestureDetector(
                onTap: () => context.push(Routes.checkAttendanceView, extra: model.classData),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0B6CE0), Color(0xFF0B9FD8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(Icons.how_to_reg_rounded, color: Colors.white, size: 18),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            const CustomText(text: 'Take Attendance', fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                            CustomText(text: 'Mark attendance for today\'s session', fontSize: 12, color: Colors.white.withValues(alpha: 0.75)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),

          if (members.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
                child: Row(
                  children: [
                    Container(
                      width: 3, height: 14,
                      decoration: BoxDecoration(color: const Color(0xFF0B6CE0), borderRadius: BorderRadius.circular(2)),
                    ),
                    const SizedBox(width: 8),
                    const CustomText(text: 'Attendance by Member', fontSize: 13, fontWeight: FontWeight.w600),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: CustomText(text: '${members.length}', fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF0B6CE0)),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.separated(
                itemCount: members.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final member = members[index];
                  final userAttendances = attendanceByUser[member.memberUser?.id] ?? [];
                  return _MemberAttendanceCard(member: member, attendances: userAttendances);
                },
              ),
            ),
          ] else
            const SliverFillRemaining(child: Center(child: EmptyWidget(text: 'No members yet'))),
        ],
      ),
    );
  }
}

class _MemberAttendanceView extends StatelessWidget {
  const _MemberAttendanceView({required this.model});
  final ClassDetailController model;

  @override
  Widget build(BuildContext context) {
    final me = GlobalUserSingleton.instance.user;
    final myAttendances = model.classData?.attendances
            ?.where((a) => a.userId == me?.id)
            .toList() ??
        [];

    if (myAttendances.isEmpty) {
      return RefreshIndicator.adaptive(
        onRefresh: () => model.onRefresh(context),
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B6CE0).withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.how_to_reg_outlined, size: 40, color: Color(0xFF0B6CE0)),
                    ),
                    const SizedBox(height: 16),
                    const CustomText(text: 'No attendance records yet', fontSize: 14, fontWeight: FontWeight.w500),
                    const SizedBox(height: 4),
                    CustomText(text: 'Your records will appear here after class sessions', fontSize: 12, color: context.tertiaryContainer),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final present    = myAttendances.where((a) => a.status == 'PRESENT').length;
    final absent     = myAttendances.where((a) => a.status == 'ABSENT').length;
    final late       = myAttendances.where((a) => a.status == 'LATE').length;
    final permission = myAttendances.where((a) => a.status == 'PERMISSION').length;
    final total      = myAttendances.length;

    return RefreshIndicator.adaptive(
      onRefresh: () => model.onRefresh(context),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0B6CE0), Color(0xFF0B9FD8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  spacing: 16,
                  children: [
                    // Container(
                    //   width: 64,
                    //   height: 64,
                    //   decoration: BoxDecoration(
                    //     shape: BoxShape.circle,
                    //     color: Colors.white.withValues(alpha: 0.15),
                    //     border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
                    //   ),
                    //   child: Column(
                    //     mainAxisAlignment: MainAxisAlignment.center,
                    //     children: [
                    //       Text('$rate%', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                    //       Text('rate', style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.7))),
                    //     ],
                    //   ),
                    // ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _RateChip(label: 'Present',    count: present,    color: Colors.white),
                          _RateChip(label: 'Absent',     count: absent,     color: Colors.white.withValues(alpha: 0.75)),
                          _RateChip(label: 'Late',       count: late,       color: Colors.white.withValues(alpha: 0.75)),
                          _RateChip(label: 'Permission', count: permission, color: Colors.white.withValues(alpha: 0.75)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── History label ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
              child: Row(
                children: [
                  Container(
                    width: 3, height: 14,
                    decoration: BoxDecoration(color: const Color(0xFF0B6CE0), borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(width: 8),
                  const CustomText(text: 'History', fontSize: 13, fontWeight: FontWeight.w600),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: CustomText(text: '$total', fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF0B6CE0)),
                  ),
                ],
              ),
            ),
          ),

          // ── Records list ─────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.separated(
              itemCount: myAttendances.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _AttendanceRecordTile(attendance: myAttendances[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberAttendanceCard extends StatelessWidget {
  const _MemberAttendanceCard({required this.member, required this.attendances});
  final Members member;
  final List<AttendanceModel> attendances;

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final words = name.trim().split(' ');
    if (words.length >= 2) return '${words[0][0]}${words[1][0]}'.toUpperCase();
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final name       = member.memberUser?.fullName;
    final hasImage   = member.memberUser?.imageLink?.isNotEmpty ?? false;
    final total      = attendances.length;
    final present    = attendances.where((a) => a.status == 'PRESENT').length;
    final absent     = attendances.where((a) => a.status == 'ABSENT').length;
    final late       = attendances.where((a) => a.status == 'LATE').length;
    final permission = attendances.where((a) => a.status == 'PERMISSION').length;
    // final rate       = total > 0 ? (present / total * 100).toStringAsFixed(0) : '-';

    return Container(
      decoration: BoxDecoration(
        color: context.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.tertiaryContainer.withValues(alpha: 0.12), width: 0.5),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 12,
              children: [
                // Avatar
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    color: const Color(0xFF3D5FA0).withValues(alpha: 0.1),
                  ),
                  child: hasImage
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: DynamicImage(path: member.memberUser?.imageLink, width: 42, height: 42),
                        )
                      : Center(
                          child: Text(_getInitials(name),
                            style: const TextStyle(color: Color(0xFF3D5FA0), fontWeight: FontWeight.w700, fontSize: 14)),
                        ),
                ),

                // Name + sessions
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      CustomText(text: name, fontSize: 14, fontWeight: FontWeight.w600, maxLine: 1),
                      CustomText(text: '$total session${total != 1 ? 's' : ''}', fontSize: 11, color: context.tertiaryContainer),
                    ],
                  ),
                ),

                // Rate badge
                // Container(
                //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                //   decoration: BoxDecoration(
                //     color: total == 0
                //         ? context.tertiaryContainer.withValues(alpha: 0.08)
                //         : AppColor.green.withValues(alpha: 0.1),
                //     borderRadius: BorderRadius.circular(20),
                //   ),
                //   child: CustomText(
                //     text: total == 0 ? 'No data' : '$rate%',
                //     fontSize: 12,
                //     fontWeight: FontWeight.w700,
                //     color: total == 0 ? context.tertiaryContainer : AppColor.green,
                //   ),
                // ),
              ],
            ),
          ),

          if (total > 0) ...[
            Divider(color: context.tertiaryContainer.withValues(alpha: 0.1), thickness: 0.5, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                spacing: 8,
                children: [
                  _StatChip(label: 'Present',    count: present,    color: AppColor.green),
                  _StatChip(label: 'Absent',     count: absent,     color: AppColor.absentText),
                  _StatChip(label: 'Late',       count: late,       color: AppColor.cheeseColor),
                  _StatChip(label: 'Permission', count: permission, color: const Color(0xFF0B9FD8)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Stat chip ──────────────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.count, required this.color});
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(count.toString(), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
            const SizedBox(height: 1),
            CustomText(text: label, fontSize: 10, color: color, fontWeight: FontWeight.w500),
          ],
        ),
      ),
    );
  }
}

// ── Rate chip (member summary card) ───────────────────────────────────────
class _RateChip extends StatelessWidget {
  const _RateChip({required this.label, required this.count, required this.color});
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(count.toString(), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

// ── Attendance record tile ─────────────────────────────────────────────────
class _AttendanceRecordTile extends StatelessWidget {
  const _AttendanceRecordTile({required this.attendance});
  final AttendanceModel attendance;

  Color get _statusColor => switch (attendance.status) {
    'PRESENT'    => AppColor.green,
    'ABSENT'     => AppColor.absentText,
    'LATE'       => AppColor.cheeseColor,
    'PERMISSION' => const Color(0xFF0B9FD8),
    _            => AppColor.primaryColor,
  };

  IconData get _statusIcon => switch (attendance.status) {
    'PRESENT'    => Icons.check_circle_rounded,
    'ABSENT'     => Icons.cancel_rounded,
    'LATE'       => Icons.watch_later_rounded,
    'PERMISSION' => Icons.assignment_ind_rounded,
    _            => Icons.help_rounded,
  };

  String get _statusLabel => switch (attendance.status) {
    'PRESENT'    => 'Present',
    'ABSENT'     => 'Absent',
    'LATE'       => 'Late',
    'PERMISSION' => 'Permission',
    _            => attendance.status,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.tertiaryContainer.withValues(alpha: 0.12), width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Status bar
              Container(width: 4, color: _statusColor),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      // Date badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            CustomText(
                              text: DateFormat('dd').format(attendance.date),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: _statusColor,
                            ),
                            CustomText(
                              text: DateFormat('MMM').format(attendance.date).toUpperCase(),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _statusColor,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Day + remark
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 4,
                          children: [
                            CustomText(
                              text: DateFormat('EEEE').format(attendance.date),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            if (attendance.remark?.isNotEmpty ?? false)
                              CustomText(text: attendance.remark, fontSize: 12, color: context.tertiaryContainer, maxLine: 1),
                          ],
                        ),
                      ),

                      // Status pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          spacing: 4,
                          children: [
                            Icon(_statusIcon, size: 12, color: _statusColor),
                            CustomText(text: _statusLabel, fontSize: 11, fontWeight: FontWeight.w600, color: _statusColor),
                          ],
                        ),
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

// ── Assignment tab ─────────────────────────────────────────────────────────
class Assignment extends StatelessWidget {
  const Assignment({super.key, required this.model});
  final ClassDetailController model;

  @override
  Widget build(BuildContext context) {
    final assignments = model.classData?.assignments ?? [];

    return RefreshIndicator.adaptive(
      onRefresh: () => model.onRefresh(context),
      child: assignments.isEmpty
          ? ListView(
              children: const [
                Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: EmptyWidget(text: 'No assignments yet!')),
                ),
              ],
            )
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList.separated(
                    itemCount: assignments.length,
                    itemBuilder: (context, index) {
                      final assignment = assignments[index];
                      return GestureDetector(
                        onTap: () => context.push(Routes.assignmentDetailView, extra: [model.classData, assignment]),
                        child: AssignmentCard(assignment: assignment),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                  ),
                ),
              ],
            ),
    );
  }
}

class Students extends StatelessWidget {
  const Students({super.key, required this.model});
  final ClassDetailController model;

  @override
  Widget build(BuildContext context) {
    final owners = model.classData?.members?.where((m) => m.role == 'OWNER').toList();
    final admins = model.classData?.members?.where((m) => m.role == 'ADMIN').toList();
    final members = model.classData?.members?.where((m) => m.role == 'MEMBER').toList();

    return RefreshIndicator.adaptive(
      onRefresh: () => model.onRefresh(context),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: CustomScrollView(
          slivers: [
            if (owners?.isNotEmpty ?? false) ...[
              _SectionHeader(title: 'Owners', count: owners!.length, color: const Color(0xFF0B6CE0)),
              SliverList.builder(
                itemCount: owners.length,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => _showMemberMenu(context, model.classData?.id ?? '', owners[index].memberUser?.id ?? ''),
                  child: _MemberTile(
                    member: owners[index],
                    role: 'Owner',
                    roleColor: const Color(0xFF0B6CE0),
                  ),
                ),
              ),
            ],
            if (admins?.isNotEmpty ?? false) ...[
              _SectionHeader(title: 'Admins', count: admins!.length, color: const Color(0xFF0B9FD8)),
              SliverList.builder(
                itemCount: admins.length,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => _showMemberMenu(context, model.classData?.id ?? '', admins[index].memberUser?.id ?? ''),
                  child: _MemberTile(
                    member: admins[index],
                    role: 'Admin',
                    roleColor: const Color(0xFF0B9FD8),
                  ),
                ),
              ),
            ],
            if (members?.isNotEmpty ?? false) ...[
              _SectionHeader(title: 'Members', count: members!.length, color: const Color(0xFF3D5FA0)),
              SliverList.builder(
                itemCount: members.length,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => _showMemberMenu(context, model.classData?.id ?? '', members[index].memberUser?.id ?? ''),
                  child: _MemberTile(
                    member: members[index],
                    role: 'Member',
                    roleColor: const Color(0xFF3D5FA0),
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  void _showMemberMenu(BuildContext context, String classId, String memberId) async {
    if (memberId == GlobalUserSingleton.instance.user?.id) return;
    final userRole = model.classData?.members?.firstWhere((m) => m.memberUser?.id == memberId).role;
    final meRole = model.classData?.members?.firstWhere((m) => m.memberUser?.id == GlobalUserSingleton.instance.user?.id).role;

    Logger.log('userRole: $userRole, meRole: $meRole');

    List<BottomSheetItem> menus = [];
    if (userRole == 'OWNER' || meRole == 'MEMBER') {
      return;
    }
    
    if (userRole == 'MEMBER') {
      menus = [
        BottomSheetItem(label: 'Remove', icon: AppImage.delete, color: AppColor.dayColor),
        BottomSheetItem(label: 'Promote to Admin', icon: AppImage.delete),
      ];
    }
    else if (userRole == 'ADMIN') {
      menus = [
        BottomSheetItem(label: 'Remove', icon: AppImage.delete, color: AppColor.dayColor),
        BottomSheetItem(label: 'Demote to Member', icon: AppImage.delete),
      ];
    }
    else {
      menus = model.memberMenus;
    }
    if (meRole == 'ADMIN' || meRole == 'MEMBER') {
      menus.removeWhere((m) => m.label == 'Demote to Member' || m.label == 'Promote to Admin');
    }
    final item = await showModalBottomSheet<BottomSheetItem?>(
      context: context, 
      builder: (context) {
        return CustomBottomSheet(
          title: 'Member Settings',
          items: menus,
        );
      }
    );

    if (item != null && context.mounted) {
      switch (item.label) {
        case 'Remove':
          await model.onRemoveMember(memberId);
          break;
        case 'Promote to Admin':
          await model.onPromoteMember(memberId, 'ADMIN');
          break;
        case 'Demote to Member':
          await model.onPromoteMember(memberId, 'MEMBER');
          break;
      }
    }
  } 
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count, required this.color});
  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
        child: Row(
          children: [
            Container(width: 3, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 8),
            CustomText(text: title, fontSize: 14, fontWeight: FontWeight.w600),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: CustomText(text: '$count', fontSize: 11, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member, required this.role, required this.roleColor});
  final Members member;
  final String role;
  final Color roleColor;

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

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.tertiaryContainer.withValues(alpha: 0.12), width: 0.5),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: roleColor.withValues(alpha: 0.12),
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: DynamicImage(
                      path: member.memberUser?.imageLink,
                      width: 44,
                      height: 44,
                      errorPlaceholder: _InitialsAvatar(initials: _getInitials(name), color: roleColor),
                    ),
                  )
                : Center(
                    child: Text(
                      _getInitials(name),
                      style: TextStyle(color: roleColor, fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          // Name
          Expanded(
            child: CustomText(text: name, fontWeight: FontWeight.w500, fontSize: 14, maxLine: 1),
          ),
          // Role badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: roleColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: CustomText(text: role, fontSize: 11, fontWeight: FontWeight.w600, color: roleColor),
          ),
        ],
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.initials, required this.color});
  final String initials;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initials,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 15),
      ),
    );
  }
}