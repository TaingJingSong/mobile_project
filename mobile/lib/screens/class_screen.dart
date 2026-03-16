import 'package:edu_management/register.dart';

class ClassScreen extends StatefulWidget {
  const ClassScreen({super.key});

  @override
  State<ClassScreen> createState() => _ClassScreenState();
}

class _ClassScreenState extends State<ClassScreen>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return CoreView<ClassController>(
      builder: (context, model, child) {
        return Scaffold(
          appBar: const CustomAppBar(title: 'Classes'),
          body: _BuildBody(model: model),
          floatingActionButton: FloatingActionButton(
            onPressed: () => onAdded(context, model),
            backgroundColor: AppColor.primaryColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
      model: ClassController(),
      onModelReady: (model) => model.onLoad(context, this),
    );
  }

  void onAdded(BuildContext context, ClassController model) async {
    final item = await showModalBottomSheet<BottomSheetItem?>(
      context: GlobalKeySingleton.instance.rootNavigatorKey.currentContext!,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomBottomSheet(
        title: 'Add Class',
        items: [
          BottomSheetItem(label: 'Create Class', icon: AppImage.createClass),
          BottomSheetItem(label: 'Join Class', icon: AppImage.add),
        ],
      ),
    );

    switch (item?.label) {
      case 'Create Class':
        if (context.mounted) context.push(Routes.createClassView);
        break;
      case 'Join Class':
        if (!context.mounted) return;
        String classCode = '';
        await showDialog(
          context: context,
          builder: (_) => CustomDialog(
            type: DialogType.info,
            title: 'Join Class',
            content: CustomTextfield(
              labelText: 'Class Code',
              onChanged: (value) => classCode = value,
              isRequired: true,
            ),
            leftButton: const CustomDialogButton(label: 'Cancel'),
            rightButton: CustomDialogButton(
              label: 'Join',
              onPressed: () {
                if (classCode.isEmpty) return;
                context.pop();
              },
            ),
          ),
        );
        if (classCode.isNotEmpty && context.mounted) {
          await model.joinClass(context, classCode);
          model.onRefresh();
        }
        break;
    }
  }
}

// ── Body ───────────────────────────────────────────────────────────────────
class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final ClassController model;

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
              controller: model.classController,
              tabs: model.tabs.map((t) => Tab(text: t)).toList(),
              dividerHeight: 0,
              indicatorColor: AppColor.primaryColor,
              indicatorWeight: 2.5,
              labelColor: AppColor.primaryColor,
              unselectedLabelColor: context.tertiaryContainer,
              // labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              // unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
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
              controller: model.classController,
              children: [
                AllScreen(model: model),
                ScheduleScreen(model: model),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── All Classes tab ────────────────────────────────────────────────────────
class AllScreen extends StatelessWidget {
  const AllScreen({super.key, required this.model});
  final ClassController model;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator.adaptive(
      onRefresh: model.onRefresh,
      child: model.allClasses.isEmpty
          ? const CustomScrollView(
              slivers: [
                SliverFillRemaining(child: Center(child: EmptyWidget())),
              ],
            )
          : CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                SliverList.separated(
                  itemCount: model.allClasses.length,
                  itemBuilder: (context, index) => ClassCard(data: model.allClasses[index]),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
    );
  }
}

// ── Schedule tab ───────────────────────────────────────────────────────────
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key, required this.model});
  final ClassController model;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Date picker
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            decoration: BoxDecoration(
              color: context.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.tertiaryContainer.withValues(alpha: 0.12),
                width: 0.5,
              ),
            ),
            child: CustomTimeLine(
              onDateChange: model.onDateChanged,
              onSwitchMonth: (_, __) {},
            ),
          ),
        ),

        // Classes list or empty
        if (model.classes.isEmpty)
          const SliverFillRemaining(child: Center(child: EmptyWidget()))
        else ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B6CE0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CustomText(
                    text: '${model.classes.length} ${model.classes.length == 1 ? 'Class' : 'Classes'}',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0B6CE0),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          SliverList.separated(
            itemCount: model.classes.length,
            itemBuilder: (context, index) => ClassCard(data: model.classes[index]),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ],
    );
  }
}