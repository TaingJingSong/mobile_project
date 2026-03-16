import 'package:edu_management/register.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<ChangePasswordController>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: context.scaffoldBackgroundColor,
          appBar: const CustomAppBar(title: 'Change Password'),
          body: _BuildBody(model: model),
        );
      },
      model: ChangePasswordController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final ChangePasswordController model;

@override
Widget build(BuildContext context) {
  // Loading state
  if (model.isLoading) {
    return const Center(child: CircularProgressIndicator.adaptive());
  }

  return SafeArea(
    bottom: false,
    child: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Form(
              key: model.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Google-only banner (no password set) ────────────
                  if (model.isGoogleSignIn && !model.requiresOldPassword)
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF43C6AC).withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF43C6AC).withValues(alpha: 0.2),
                          width: 0.5,
                        ),
                      ),
                      child: Row(
                        spacing: 12,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF43C6AC).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.info, size: 18, color: Color(0xFF43C6AC)),
                          ),
                          Expanded(
                            child: Column(
                              spacing: 5,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(text: 'Google account detected', fontSize: 13, fontWeight: FontWeight.w600),
                                CustomText(
                                  text: 'You signed in with Google and have no password yet. Set one below to also enable username login.',
                                  fontSize: 12,
                                  color: context.tertiaryContainer,
                                  maxLine: 3,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (model.requiresOldPassword)
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B6CE0).withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF0B6CE0).withValues(alpha: 0.2),
                          width: 0.5,
                        ),
                      ),
                      child: Row(
                        spacing: 12,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.shield_outlined, size: 18, color: Color(0xFF0B6CE0)),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(text: 'Keep your account secure', fontSize: 13, fontWeight: FontWeight.w600),
                                const SizedBox(height: 3),
                                CustomText(
                                  text: 'Choose a strong password with at least 8 characters, including letters and numbers.',
                                  fontSize: 12,
                                  color: context.tertiaryContainer,
                                  maxLine: 3,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (model.requiresOldPassword) ...[
                    const _SectionLabel(text: 'Current Password'),
                    const SizedBox(height: 12),
                    _PasswordField(
                      controller: model.oldPasswordController,
                      label: 'Current Password',
                      hint: 'Enter your current password',
                      isObscure: model.hideOldPassword,
                      onToggle: model.toggleOldPassword,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Current password is required';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                  ],

                  const _SectionLabel(text: 'New Password'),
                  const SizedBox(height: 12),
                  _PasswordField(
                    controller: model.newPasswordController,
                    label: 'New Password',
                    hint: 'Enter your new password',
                    isObscure: model.hideNewPassword,
                    onToggle: model.toggleNewPassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'New password is required';
                      if (value.length < 8) return 'Password must be at least 8 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _PasswordField(
                    controller: model.confirmPasswordController,
                    label: 'Confirm New Password',
                    hint: 'Re-enter your new password',
                    isObscure: model.hideConfirmPassword,
                    onToggle: model.toggleConfirmPassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Please confirm your new password';
                      if (value != model.newPasswordController.text) return 'Passwords do not match';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                ],
              ),
            ),
          ),
        ),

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
              onPressed: () => model.updatePassword(context),
              text: model.requiresOldPassword ? 'Update Password' : 'Set Password',
              fontSize: 15,
            ),
          ),
        ),
      ],
    ),
  );
}
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.isObscure,
    required this.onToggle,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final bool isObscure;
  final VoidCallback onToggle;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return CustomTextfield(
      controller: controller,
      labelText: label,
      obscureText: isObscure,
      isRequired: true,
      prefixIcon: SvgPicture.asset(AppImage.password),
      suffixIcon: GestureDetector(
        onTap: onToggle,
        child: SvgPicture.asset(
          isObscure ? AppImage.hide : AppImage.show,
          width: 24,
          height: 24,
        ),
      ),
    );
  }
}

class _PasswordStrengthIndicator extends StatefulWidget {
  const _PasswordStrengthIndicator({required this.controller});
  final TextEditingController controller;

  @override
  State<_PasswordStrengthIndicator> createState() => _PasswordStrengthIndicatorState();
}

class _PasswordStrengthIndicatorState extends State<_PasswordStrengthIndicator> {
  String _password = '';

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() => _password = widget.controller.text);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  int get _strength {
    int score = 0;
    if (_password.length >= 8)                                score++;
    if (_password.contains(RegExp(r'[A-Z]')))                 score++;
    if (_password.contains(RegExp(r'[0-9]')))                 score++;
    if (_password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) score++;
    return score;
  }

  String get _label => switch (_strength) {
    0 => '',
    1 => 'Weak',
    2 => 'Fair',
    3 => 'Good',
    _ => 'Strong',
  };

  Color get _color => switch (_strength) {
    1 => const Color(0xFFFF6B6B),
    2 => const Color(0xFFFFA94D),
    3 => const Color(0xFF0B9FD8),
    _ => const Color(0xFF43C6AC),
  };

  @override
  Widget build(BuildContext context) {
    if (_password.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(text: 'Password strength', fontSize: 12, color: context.tertiaryContainer),
            CustomText(text: _label, fontSize: 12, fontWeight: FontWeight.w600, color: _color),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          spacing: 5,
          children: List.generate(4, (index) {
            final filled = index < _strength;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 4,
                decoration: BoxDecoration(
                  color: filled ? _color : context.tertiaryContainer.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),

        // Requirements checklist
        Column(
          spacing: 6,
          children: [
            _Requirement(label: 'At least 8 characters',    met: _password.length >= 8),
            _Requirement(label: 'One uppercase letter',      met: _password.contains(RegExp(r'[A-Z]'))),
            _Requirement(label: 'One number',                met: _password.contains(RegExp(r'[0-9]'))),
            _Requirement(label: 'One special character',     met: _password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))),
          ],
        ),
      ],
    );
  }
}

class _Requirement extends StatelessWidget {
  const _Requirement({required this.label, required this.met});
  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: met ? const Color(0xFF43C6AC).withValues(alpha: 0.15) : context.tertiaryContainer.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            met ? Icons.check_rounded : Icons.remove_rounded,
            size: 10,
            color: met ? const Color(0xFF43C6AC) : context.tertiaryContainer.withValues(alpha: 0.4),
          ),
        ),
        CustomText(
          text: label,
          fontSize: 12,
          color: met ? const Color(0xFF43C6AC) : context.tertiaryContainer,
          fontWeight: met ? FontWeight.w500 : FontWeight.w400,
        ),
      ],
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
          width: 3, height: 14,
          decoration: BoxDecoration(
            color: const Color(0xFF0B6CE0),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        CustomText(text: text, fontSize: 13, fontWeight: FontWeight.w600),
      ],
    );
  }
}