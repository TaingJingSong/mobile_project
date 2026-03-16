import 'package:edu_management/register.dart';

class AssignmentDetailController extends CoreViewModel {
  final assignmentService = getIt<AssignmentService>();
  final classService = getIt<ClassService>();

  List<SubmissionModel> submissions = [];
  SubmissionModel? userSubmission;

  late final TabController tabController;
  final taps = [
    const Tab(text: 'Preview'),
    const Tab(text: 'Submissions'),
  ];
  final settingMenus = [
    BottomSheetItem(label: 'Edit', icon: AppImage.edit), 
    BottomSheetItem(label: 'Delete', color: AppColor.dayColor, icon: AppImage.delete), 
  ];

  Class? classData;
  AssignmentModel? assignment;
  File? fileSubmission;

  late final descriptionController = create(TextEditingController());

  bool get admin => classData?.members?.any((member) => member.memberUser?.id == GlobalUserSingleton.instance.user?.id && member.role == 'ADMIN') ?? false;
  bool get owner => classData?.members?.any((member) => member.memberUser?.id == GlobalUserSingleton.instance.user?.id && member.role == 'OWNER') ?? false;
  bool get member => classData?.members?.any((member) => member.memberUser?.id == GlobalUserSingleton.instance.user?.id && member.role == 'MEMBER') ?? false;

  void onLoad(BuildContext context, TickerProvider vsync) async {
    tabController = TabController(length: taps.length, vsync: vsync);
    setBusy(true, useOverlayLoader: true);
    final data = GoRouter.of(context).state.extra as List;
    classData = data[0];
    assignment = data[1];

    submissions = await assignmentService.getAssignmentSubmissions(assignment!.id!);
    userSubmission = submissions.firstWhereOrNull((submission) => submission.userId == GlobalUserSingleton.instance.user?.id);
    setBusy(false, useOverlayLoader: true);
  }

  void loadData() async {
    showLoader();
    submissions = await assignmentService.getAssignmentSubmissions(assignment!.id!);
    userSubmission = submissions.firstWhereOrNull((submission) => submission.userId == GlobalUserSingleton.instance.user?.id);
    hideLoader();
    notifyListeners();
  }

  void onSubmit() async {
    final submission = SubmissionModel(
      assignmentId: assignment!.id,
      userId: GlobalUserSingleton.instance.user?.id,
      description: descriptionController.text,
    );
    final submissionModel = await assignmentService.submitAssignment(assignment!.id!, submission);
    if (fileSubmission != null) {
      final success = await classService.uploadFile(fileSubmission!, {'folder': 'submissions', 'assignment_id': assignment?.id, 'submission_id': submissionModel?.id});
      if (success) {
        showSnackBar(message: 'Assignment submitted successfully');
      }
    }
    if (submissionModel != null) {
      showSnackBar(message: 'Assignment submitted successfully');
      loadData();
    }
  }

  void onBrowseFile(BuildContext context) async {
    final option = await showModalBottomSheet<BottomSheetItem?>(
      context: context,
      builder: (context) => CustomBottomSheet(
        items: [
          BottomSheetItem(label: 'Browse File', icon: AppImage.file),
          BottomSheetItem(label: 'Photo', icon: AppImage.gallery),
        ]
      ),
    );
    if (option == null) return;
    if (option.label == 'Browse File') {
      final file = await FilePickerService.pickFile();
      if (file != null) {
        fileSubmission = file;
        notifyListeners();
      }
    } else if (option.label == 'Photo') {
      final file = await FilePickerService().pickImage();
      if (file != null) {
        fileSubmission = file;
        notifyListeners();
      }
    }
  }

  void onDeleteFile() {
    fileSubmission = null;
    notifyListeners();
  }
}