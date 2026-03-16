import 'package:edu_management/register.dart';

class AssignmentScreen extends StatelessWidget {
  const AssignmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<AssignmentController>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: context.scaffoldBackgroundColor,
          appBar: const CustomAppBar(title: 'Assignments'),
          body: RefreshIndicator.adaptive(
            onRefresh: () => model.fetchAssignments(context),
            child: _BuildBody(model: model),
          ),
        );
      },
      model: AssignmentController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final AssignmentController model;

  @override
  Widget build(BuildContext context) {
    if (model.busy) {
      return const Center(child: CircularProgressIndicator());
    }

    final groups = model.groups;

    if (groups.isEmpty) {
      return Center(
        child: CustomText(text: 'No assignments found', color: context.tertiaryContainer),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final group = groups[index];
          return _ClassAssignmentSection(group: group);
        },
      ),
    );
  }
}

class _ClassAssignmentSection extends StatelessWidget {
  const _ClassAssignmentSection({required this.group});
  final ClassAssignmentGroup group;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Class Header
        Padding(
          padding: const EdgeInsets.only(bottom: 10.0, top: 6.0),
          child: Row(
            children: [
              Expanded(
                child: CustomText(
                  text: group.className,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              if (group.semester != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                  decoration: BoxDecoration(
                    color: context.tertiaryContainer.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  child: CustomText(
                    text: group.semester!,
                    fontSize: 11,
                    color: context.tertiaryContainer,
                  ),
                ),
            ],
          ),
        ),

        // Assignments list or empty state
        if (group.assignments.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: context.secondaryContainer,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(
                  color: context.tertiaryContainer.withValues(alpha: 0.2),
                  width: 0.5,
                ),
              ),
              child: CustomText(
                text: 'No assignments yet',
                fontSize: 13,
                color: context.tertiaryContainer,
              ),
            ),
          )
        else
          ...group.assignments.map(
            (assignment) => Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: GestureDetector(
                onTap: () => context.push(Routes.assignmentDetailView, extra: [assignment]),
                child: AssignmentCard(assignment: assignment),
              ),
            ),
          ),

        const SizedBox(height: 8.0),
      ],
    );
  }
}