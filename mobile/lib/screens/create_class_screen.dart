import 'package:edu_management/register.dart';

class CreateClassScreen extends StatelessWidget {
  const CreateClassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<CreateClassController>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: context.scaffoldBackgroundColor,
          appBar: CustomAppBar(title: model.title), 
          body: _BuildBody(model: model), 
          bottomSheet: Container(
            padding: const EdgeInsets.all(16.0), 
            child: SafeArea(child: BaseButtonV2(onPressed: () => model.createClass(context), text: model.isEdited ? 'Edit' : 'Create', fontSize: 16))
          ),
        ); 
      },
      model: CreateClassController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final CreateClassController model; 

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: model.globalKey, 
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  const CustomText(text: 'Class Information', fontSize: 16, fontWeight: FontWeight.w500), 
                  const SizedBox(height: 10.0), 
                  CustomTextfield(controller: model.nameController, labelText: 'Name',), 
                  const SizedBox(height: 10.0), 
                  CustomTextfield(controller: model.subjectNameController, labelText: 'Subject Name', isRequired: false), 
                  const SizedBox(height: 10.0), 
                  CustomTextfield(controller: model.descriptionController, labelText: 'Description', maxLines: 3, isRequired: false), 
                  const SizedBox(height: 10.0), 
                  const CustomText(text: 'Schedules', fontSize: 16, fontWeight: FontWeight.w500), 
                  const SizedBox(height: 10.0), 
                  ...List.generate(model.schedules.length, (index) {
                    return _buildScheduleCard(context, model.schedules[index], model, index);
                  }),
                  BaseButtonV2(onPressed: () => showInputDialog(context, model), text: 'Add +', isOutline: true, fontSize: 14),
                  const SizedBox(height: 32.0), 
                ]
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard(BuildContext context, Schedules? schedule, CreateClassController model, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10), 
      padding: const EdgeInsets.all(12.0), 
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0), 
        color: context.scaffoldBackgroundColor, 
        border: Border.all(width: 0.5, color: context.tertiaryContainer.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(text: DateUtil.getDayFromWeekday(schedule?.dayOfWeek ?? 0)),
              GestureDetector(
                onTap: () => model.onRemoveSchedule(index), 
                child: const Icon(Icons.close, color: AppColor.dayColor),
              )
            ],
          ),
          const SizedBox(height: 10.0), 
          Row(
            spacing: 20, 
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(text: '${DateUtil.format12Time(schedule?.startTime ?? '')} - ${DateUtil.format12Time(schedule?.endTime ?? '')}', fontWeight: FontWeight.w500, fontSize: 16),
                    CustomText(text: 'Time', color: context.tertiaryContainer, fontSize: 12),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(text: schedule?.room, fontWeight: FontWeight.w500, fontSize: 16),
                    CustomText(text: 'Room', color: context.tertiaryContainer, fontSize: 12),
                  ]
                )
              )
            ],
          ),
        ]
      )
    );
  }

  void showInputDialog(BuildContext context, CreateClassController model) {
    showDialog(context: context, builder: (context) {
      return Dialog(
        backgroundColor: context.secondaryContainer,
        child: Container(
        decoration: BoxDecoration(
          color: context.secondaryContainer,
          borderRadius: BorderRadius.circular(16.0)
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: model.scheduleKey,
            child: Column(
              spacing: 10,
              mainAxisSize: MainAxisSize.min, 
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomText(text: 'Schedule Information', fontSize: 16, fontWeight: FontWeight.w500), 
                // CustomTextfield(controller: model.dayOfWeekController, labelText: 'Day Of Week'),
                    CustomDropdownField(
                      items: dayOfWeek.map((e) => e.keys.first).toList(),
                      controller: model.dayOfWeekController,
                      isRequired: true,
                      disabledItems: model.schedules
                          .map((e) => DateUtil.getDayFromWeekday(e.dayOfWeek ?? 0))
                          .toList(),
                    ),
                Row(
                  spacing: 10, 
                  children: [
                    Expanded(child: CustomTextfield(controller: model.startTimeController, labelText: 'Start Time', type: TextFieldType.time, isRequired: true)),
                    Expanded(child: CustomTextfield(controller: model.endTimeController, labelText: 'End Time', type: TextFieldType.time, isRequired: true)),
                  ],
                ),
                CustomTextfield(controller: model.roomController, labelText: 'Room'),
                Row(
                  children: [
                    Expanded(child: BaseButtonV2(onPressed: () {
                      if (model.scheduleKey.currentState!.validate() == false) return; 
                      Logger.log('Day of Week : ${DateUtil.getWeekday(model.dayOfWeekController.text)}, ${model.dayOfWeekController.text}');
                      model.addSchedule(
                        Schedules(
                          dayOfWeek: DateUtil.getWeekday(model.dayOfWeekController.text), 
                          startTime: model.startTimeController.text, 
                          endTime: model.endTimeController.text,
                          room: model.roomController.text,
                        )
                      );
                      context.pop();
                    }, text: 'Confirm')),
                  ]
                )
              ]
            ),
          ),
        )
              ),
      );
    });
  }
}