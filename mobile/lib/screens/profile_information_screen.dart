import 'package:edu_management/register.dart';
import 'package:provider/provider.dart';

class ProfileInformationScreen extends StatelessWidget {
  const ProfileInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<ProfileInformationController>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: context.scaffoldBackgroundColor,
          appBar: CustomAppBar(title: 'Profile Information', actions: [
            GestureDetector(
              onTap: () => context.push(Routes.editProfileInformationView),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(7.0),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 0.5),
                ),
                child: const Row(
                  spacing: 6,
                  children: [
                    Icon(Icons.edit_outlined, color: Colors.white, size: 14),
                    CustomText(text: 'Edit', fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16.0), 
          ]),
          body: _BuildBody(model: model),
        );
      },
      model: ProfileInformationController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final ProfileInformationController model;

  @override
  Widget build(BuildContext context) {
    final me = context.watch<GlobalUserSingleton>().user;
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, statusBarHeight + 16, 20, 32),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Avatar
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
                child: DynamicImage(
                  path: me?.imageLink,
                  width: 88,
                  height: 88,
                  radius: 44,
                  enableEdit: true,
                  errorPlaceholder: const DynamicImage(
                    path: AppImage.placeholderCircle,
                    width: 88,
                    height: 88,
                    radius: 44,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Name
              CustomText(
                text: me?.fullName ?? '-',
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              const SizedBox(height: 6),

              // Role pill
              if (me?.role != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 0.5),
                  ),
                  child: CustomText(
                    text: me!.role,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section label
                Row(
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
                    const CustomText(text: 'Personal Information', fontSize: 13, fontWeight: FontWeight.w600),
                  ],
                ),
                const SizedBox(height: 14),

                // Info card
                Container(
                  decoration: BoxDecoration(
                    color: context.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.tertiaryContainer.withValues(alpha: 0.12),
                      width: 0.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      _InfoTile(
                        icon: Icons.person_outline_rounded,
                        label: 'Full Name',
                        value: me?.fullName,
                        isFirst: true,
                      ),
                      _InfoTile(
                        icon: Icons.transgender_rounded,
                        label: 'Gender',
                        value: me?.gender,
                      ),
                      _InfoTile(
                        icon: Icons.cake_outlined,
                        label: 'Date of Birth',
                        value: me?.birthDate != null
                            ? DateFormat('dd MMM yyyy').format(me!.birthDate!)
                            : null,
                      ),
                      _InfoTile(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: me?.email,
                      ),
                      _InfoTile(
                        icon: Icons.phone_outlined,
                        label: 'Phone',
                        value: me?.phone,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    this.value,
    this.isFirst = false,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            spacing: 12,
            children: [
              // Icon badge
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF0B6CE0).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 16, color: const Color(0xFF0B6CE0)),
              ),

              // Label + value
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: label,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.tertiaryContainer,
                    ),
                    const SizedBox(height: 2),
                    CustomText(
                      text: value?.isNotEmpty == true ? value! : '-',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            indent: 64,
            color: context.tertiaryContainer.withValues(alpha: 0.1),
            thickness: 0.5,
            height: 1,
          ),
      ],
    );
  }
}