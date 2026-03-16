import 'package:edu_management/register.dart';

class AssignmentDetailScreen extends StatefulWidget {
  const AssignmentDetailScreen({super.key});

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return CoreView<AssignmentDetailController>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: context.scaffoldBackgroundColor,
          appBar: CustomAppBar(
            title: 'Assignment Detail',
            actions: [
              if (model.admin || model.owner)
                GestureDetector(
                  onTap: () => showSettingBottomSheet(context, model),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.settings_outlined, color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(width: 16.0), 
            ],
          ),
          body: _BuildBody(model: model),
        );
      },
      model: AssignmentDetailController(),
      onModelReady: (model) => model.onLoad(context, this),
    );
  }

  void showSettingBottomSheet(BuildContext context, AssignmentDetailController model) async {
    final result = await showModalBottomSheet<BottomSheetItem?>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomBottomSheet(title: 'Assignment Settings', items: model.settingMenus),
    );

    switch (result?.label ?? '') {
      case 'Edit':
        if (!context.mounted) return;
        break;
      case 'Delete':
        if (!context.mounted) return;
        break;
    }
  }
}

// ── Body ───────────────────────────────────────────────────────────────────
class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final AssignmentDetailController model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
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
              tabs: model.taps,
              dividerHeight: 0,
              indicatorColor: AppColor.primaryColor,
              indicatorWeight: 2.5,
              labelColor: AppColor.primaryColor,
              unselectedLabelColor: context.tertiaryContainer,
              // labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              // unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              indicatorSize: TabBarIndicatorSize.tab,
              labelPadding: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: model.tabController,
              children: [
                PreviewAssignmentDetail(model: model),
                Submissions(model: model),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Preview tab ────────────────────────────────────────────────────────────
class PreviewAssignmentDetail extends StatelessWidget {
  const PreviewAssignmentDetail({super.key, required this.model});
  final AssignmentDetailController model;

  @override
  Widget build(BuildContext context) {
    final dueMessage = DateUtil.getDueMessage(model.assignment!.date!);
    final dueColor = Helper.geColors(dueMessage);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        // ── Header card ────────────────────────────────────────────────
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomText(
                      text: model.assignment?.title,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: dueColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: CustomText(
                      text: model.assignment?.date == null ? '' : dueMessage,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: dueColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(color: context.tertiaryContainer.withValues(alpha: 0.12), thickness: 0.5, height: 1),
              const SizedBox(height: 14),
              Row(
                spacing: 10,
                children: [
                  _DateChip(
                    label: 'Assigned',
                    value: model.assignment?.createdAt ?? DateTime.now(),
                    color: const Color(0xFF0B6CE0),
                  ),
                  _DateChip(
                    label: 'Deadline',
                    value: model.assignment?.date ?? DateTime.now(),
                    color: dueColor,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Instructions ───────────────────────────────────────────────
        _SectionCard(
          title: 'Assignment Instruction',
          icon: Icons.description_outlined,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: context.tertiaryContainer.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: CustomText(
              text: model.assignment?.description,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ── Attached files ─────────────────────────────────────────────
        if (model.assignment?.fileLink != null) ...[
          _SectionCard(
            title: 'Attached Files',
            icon: Icons.attach_file_rounded,
            child: FileItem(file: File(model.assignment!.fileLink!), showDelete: false),
          ),
          const SizedBox(height: 12),
        ],

        // ── Submission form ────────────────────────────────────────────
        if (model.userSubmission == null && model.member) ...[
          _SectionCard(
            title: 'Submit Assignment',
            icon: Icons.upload_file_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                CustomTextfield(
                  controller: model.descriptionController,
                  labelText: 'Description',
                  maxLines: 4,
                ),

                // File requirement hint
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B6CE0).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF0B6CE0).withValues(alpha: 0.15),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    spacing: 10,
                    children: [
                      Icon(Icons.info_outline_rounded, size: 16, color: const Color(0xFF0B6CE0).withValues(alpha: 0.7)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(text: 'Required file format', fontSize: 11, color: context.tertiaryContainer),
                            const CustomText(text: 'PDF file — .pdf, .doc, .docx', fontSize: 13, fontWeight: FontWeight.w500),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Upload area or file preview
                model.fileSubmission == null
                    ? GestureDetector(
                        onTap: () => model.onBrowseFile(context),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF0B6CE0).withValues(alpha: 0.25),
                              width: 1,
                            ),
                            color: const Color(0xFF0B6CE0).withValues(alpha: 0.04),
                          ),
                          child: Column(
                            spacing: 8,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.cloud_upload_outlined, size: 28, color: Color(0xFF0B6CE0)),
                              ),
                              const CustomText(text: 'Tap to upload your file', fontSize: 13, color: Color(0xFF0B6CE0), fontWeight: FontWeight.w500),
                              CustomText(text: 'or drag and drop here', fontSize: 12, color: context.tertiaryContainer),
                            ],
                          ),
                        ),
                      )
                    : FileItem(file: model.fileSubmission!, onDeleted: () => model.onDeleteFile()),

                // Submit button
                BaseButtonV2(
                  onPressed: () => model.onSubmit(),
                  text: 'Submit Assignment',
                  enabled: model.fileSubmission != null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // ── Existing submission ────────────────────────────────────────
        if (model.userSubmission != null)
          _SectionCard(
            title: 'Your Submission',
            icon: Icons.check_circle_outline_rounded,
            iconColor: const Color(0xFF43C6AC),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                // Submitted badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF43C6AC).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 5,
                    children: [
                      Icon(Icons.check_rounded, size: 13, color: Color(0xFF43C6AC)),
                      CustomText(text: 'Submitted', fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF43C6AC)),
                    ],
                  ),
                ),
                if (model.userSubmission!.description?.isNotEmpty == true)
                  CustomText(text: model.userSubmission!.description, fontSize: 13),
                if (model.userSubmission!.fileLink != null)
                  FileItem(file: File(model.userSubmission!.fileLink!), showDelete: false),
              ],
            ),
          ),
      ],
    );
  }
}

class Submissions extends StatelessWidget {
  const Submissions({super.key, required this.model});
  final AssignmentDetailController model;

  @override
  Widget build(BuildContext context) {
    if (model.submissions.isEmpty) {
      return const Center(child: EmptyWidget(text: 'No submissions yet'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      itemCount: model.submissions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final submission = model.submissions[index];
        final submittedAt = DateTime.tryParse(submission.submittedAt ?? '') ?? DateTime.now();

        return Container(
          decoration: BoxDecoration(
            color: context.secondaryContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.tertiaryContainer.withValues(alpha: 0.12),
              width: 0.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              children: [
                // Colored top bar
                // Container(
                //   height: 3,
                //   decoration: const BoxDecoration(
                //     gradient: LinearGradient(
                //       colors: [Color(0xFF43C6AC), Color(0xFF0B9FD8)],
                //     ),
                //   ),
                // ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      // Student name + timestamp
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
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
                                child: const Icon(Icons.person_outline_rounded, size: 16, color: Color(0xFF0B6CE0)),
                              ),
                              CustomText(
                                text: submission.member?.fullName ?? 'Student',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
                          ),
                          CustomText(
                            text: DateFormat('dd MMM, h:mm a').format(submittedAt),
                            fontSize: 11,
                            color: context.tertiaryContainer,
                          ),
                        ],
                      ),

                      if (submission.description?.isNotEmpty == true) ...[
                        Divider(color: context.tertiaryContainer.withValues(alpha: 0.1), thickness: 0.5, height: 1),
                        CustomText(text: submission.description, fontSize: 13),
                      ],

                      if (submission.fileLink != null)
                        FileItem(file: File(submission.fileLink!), showDelete: false),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({this.title, this.icon, this.iconColor, required this.child});
  final String? title;
  final IconData? icon;
  final Color? iconColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.tertiaryContainer.withValues(alpha: 0.12),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              spacing: 8,
              children: [
                if (icon != null)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: (iconColor ?? const Color(0xFF0B6CE0)).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 16, color: iconColor ?? const Color(0xFF0B6CE0)),
                  ),
                CustomText(text: title, fontSize: 14, fontWeight: FontWeight.w600),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: context.tertiaryContainer.withValues(alpha: 0.1), thickness: 0.5, height: 1),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.label, required this.value, required this.color});
  final String label;
  final DateTime value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2), width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(text: label, fontSize: 11, color: color, fontWeight: FontWeight.w600),
                Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              ],
            ),
            CustomText(
              text: DateFormat('dd MMM yyyy').format(value),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}