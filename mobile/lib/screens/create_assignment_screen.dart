import 'package:edu_management/register.dart';

class CreateAssignmentScreen extends StatelessWidget {
  const CreateAssignmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<CreateAssignmentController>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: context.scaffoldBackgroundColor,
          appBar: const CustomAppBar(title: 'New Assignment'),
          body: _BuildBody(model: model),
          bottomSheet: Container(
            padding: const EdgeInsets.all(16.0), 
            child: SafeArea(child: BaseButtonV2(onPressed: () => model.onCreateAssignment(context), text: 'Create', fontSize: 16, borderRadius: 20,))
          ),
        );
      },
      model: CreateAssignmentController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final CreateAssignmentController model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false, 
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          spacing: 12, 
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.0), color: context.secondaryContainer),
              padding: const EdgeInsets.all(16.0), 
              child: Column(
                spacing: 12, 
                children: [
                  CustomTextfield(controller: model.titleController, labelText: 'Assignment Title'), 
                  CustomTextfield(controller: model.deadlineController, labelText: 'Deadline', type: TextFieldType.date), 
                ]
              )
            ),
            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.0), color: context.secondaryContainer),
              padding: const EdgeInsets.all(16.0), 
              child: Column(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  const CustomText(text: 'Assignment Instruction', fontWeight: FontWeight.w500, fontSize: 15),
                  CustomTextfield(controller: model.descriptionController, labelText: 'Description', maxLines: 4), 
                ]
              )
            ),
            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.0), color: context.secondaryContainer),
              padding: const EdgeInsets.all(16.0), 
              child: Column(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  const CustomText(text: 'Reference', fontWeight: FontWeight.w500, fontSize: 15),
                  if (model.files.isNotEmpty) 
                    ...model.files.map((file) => FileItem(file: file, onDeleted: model.deleteFile)),
                  if (model.files.isEmpty) BaseButtonV2(onPressed: model.addFile, text: 'Upload File', isOutline: true, fontSize: 14)
                ]
              )
            ),
          ],
        ),
      ),
    );
  }
}