import 'package:edu_management/register.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<HomeController>(
      builder: (context, model, child) {
        return Scaffold(
          appBar: const CustomAppBar(
            title: 'EduManager',
            center: false,
          ),
          body: _BuildBody(model: model),
        );
      },
      model: HomeController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final HomeController model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          _buildWelcome(context),
          _buildSchedule(context),
          _buildAssignment(context),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  // ── Welcome banner ──────────────────────────────────────────────────────
  Widget _buildWelcome(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.secondaryContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.tertiaryContainer.withValues(alpha: 0.12),
              width: 0.5,
            ),
          ),
          child: Row(
            spacing: 14,
            children: [
              // Avatar
              DynamicImage(
                path: GlobalUserSingleton.instance.user?.imageLink,
                width: 48,
                height: 48,
                radius: 24,
                errorPlaceholder: const DynamicImage(
                  path: AppImage.placeholderCircle,
                  width: 48,
                  height: 48,
                  radius: 24,
                ),
              ),

              // Greeting
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    CustomText(
                      text: 'Hello, ${GlobalUserSingleton.instance.user?.fullName ?? ''}!',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      maxLine: 1,
                    ),
                    CustomText(
                      text: 'Hope you\'re doing well today.',
                      fontSize: 12,
                      color: context.tertiaryContainer,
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

  // ── Section header ──────────────────────────────────────────────────────
  Widget _buildSectionHeader(BuildContext context, {required String title, required VoidCallback onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFF0B6CE0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            CustomText(text: title, fontSize: 15, fontWeight: FontWeight.w600),
          ],
        ),
        // GestureDetector(
        //   onTap: onSeeAll,
        //   child: Container(
        //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        //     decoration: BoxDecoration(
        //       color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
        //       borderRadius: BorderRadius.circular(20),
        //     ),
        //     child: const CustomText(
        //       text: 'See All',
        //       fontSize: 12,
        //       fontWeight: FontWeight.w600,
        //       color: Color(0xFF0B6CE0),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  // ── Today's Schedule ────────────────────────────────────────────────────
  Widget _buildSchedule(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context, title: 'Today\'s Schedule', onSeeAll: () => context.go(Routes.classView)),
            const SizedBox(height: 12),
            if (model.todaySchedules.isEmpty)
              _buildEmpty('No schedules for today!')
            else
              ...model.todaySchedules.map((data) => _buildScheduleCard(context, data)),
          ],
        ),
      ),
    );
  }

  // ── Assignments ─────────────────────────────────────────────────────────
  Widget _buildAssignment(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context, title: 'Incoming Assignments', onSeeAll: () => context.go(Routes.classView)),
            const SizedBox(height: 12),
            if (model.todaySchedules.isEmpty)
              _buildEmpty('No assignments yet!')
            else
              ...model.todaySchedules.map((data) => _buildScheduleCard(context, data)),
          ],
        ),
      ),
    );
  }

  // ── Empty state ─────────────────────────────────────────────────────────
  Widget _buildEmpty(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: const Color(0xFF0B6CE0).withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 36, color: const Color(0xFF0B6CE0).withValues(alpha: 0.4)),
          const SizedBox(height: 8),
          CustomText(text: message, fontSize: 13, color: const Color(0xFF3D5FA0).withValues(alpha: 0.7)),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(BuildContext context, Class data) {
    final className = data.name;
    final owner = data.members?.firstWhereOrNull((e) => e.role == 'OWNER')?.memberUser?.fullName;
    final initials = owner == null
        ? owner?.trim().split(' ').take(2).map((w) => w[0]).join().toUpperCase()
        : 'A';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: context.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(width: 0.5, color: context.tertiaryContainer.withValues(alpha: 0.15)),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: CustomText(
                text: initials,
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: const Color(0xFF0B6CE0),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: CustomText(text: className, fontWeight: FontWeight.w600, fontSize: 14, maxLine: 1),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B6CE0).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: CustomText(
                        text: '${DateUtil.format12Time(data.schedules?.firstOrNull?.startTime ?? '')} - ${DateUtil.format12Time(data.schedules?.firstOrNull?.endTime ?? '')}',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF0B6CE0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      spacing: 4,
                      children: [
                        Icon(Icons.person_outline_rounded, size: 13, color: context.tertiaryContainer),
                        CustomText(text: owner, fontSize: 12, color: context.tertiaryContainer),
                      ],
                    ),
                    Row(
                      spacing: 4,
                      children: [
                        Icon(Icons.meeting_room_outlined, size: 13, color: context.tertiaryContainer),
                        CustomText(text: data.schedules?.firstOrNull?.room, fontSize: 12, color: context.tertiaryContainer),
                      ],
                    ),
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