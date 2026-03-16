import 'package:edu_management/register.dart';

class EditProfileInformationScreen extends StatelessWidget {
  const EditProfileInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<EditProfileInformationController>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: context.scaffoldBackgroundColor,
          appBar: const CustomAppBar(title: 'Edit Profile'),
          body: _BuildBody(model: model),
        );
      },
      model: EditProfileInformationController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final EditProfileInformationController model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // ── Form ──────────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Form(
                key: model.globalKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section label
                    const _SectionLabel(text: 'Basic Info'),
                    const SizedBox(height: 14),

                    // Name row
                    Row(
                      spacing: 10,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextfield(
                            labelText: 'First Name',
                            controller: model.firstNameController,
                            isRequired: false,
                          ),
                        ),
                        Expanded(
                          child: CustomTextfield(
                            labelText: 'Last Name',
                            controller: model.lastNameController,
                            isRequired: false,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Phone
                    CustomTextfield(
                      labelText: 'Phone',
                      controller: model.phoneController,
                      isRequired: true,
                    ),
                    const SizedBox(height: 24),

                    // Section label
                    const _SectionLabel(text: 'Personal Details'),
                    const SizedBox(height: 14),

                    // Gender + DOB
                    Row(
                      spacing: 10,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomDropdownField(
                            labelText: 'Gender',
                            controller: model.genderController,
                            items: gender,
                          ),
                        ),
                        Expanded(
                          child: CustomTextfield(
                            labelText: 'Date of Birth',
                            controller: model.dateOfBirthController,
                            type: TextFieldType.date,
                            isRequired: false,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Save button ───────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            decoration: BoxDecoration(
              color: context.scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(
                  color: context.tertiaryContainer.withValues(alpha: 0.12),
                  width: 0.5,
                ),
              ),
            ),
            child: SafeArea(
              child: BaseButtonV2(
                onPressed: () => model.updateProfile(context),
                text: 'Save Changes',
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section label ──────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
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
          text: text,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }
}