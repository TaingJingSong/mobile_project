import 'package:edu_management/register.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<ProfileController>(
      builder: (context, model, child) {
        return Scaffold(
          appBar: const CustomAppBar(title: 'Profile'),
          body: _BuildBody(model: model),
        );
      },
      model: ProfileController(),
      onModelReady: (context) => {},
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final ProfileController model;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<GlobalUserSingleton>().user;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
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
                    DynamicImage(
                      path: user?.imageLink,
                      width: 56,
                      height: 56,
                      radius: 28,
                      errorPlaceholder: const DynamicImage(
                        path: AppImage.placeholderCircle,
                        width: 56,
                        height: 56,
                        radius: 28,
                      ),
                    ),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 5,
                        children: [
                          CustomText(
                            text: user?.fullName,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            maxLine: 1,
                          ),
                          if (user?.role != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: CustomText(
                                text: user!.role,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF0B6CE0),
                              ),
                            ),
                        ],
                      ),
                    ),

                    GestureDetector(
                      onTap: () => context.push(Routes.editProfileInformationView),
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0B6CE0).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.edit_outlined, color: Color(0xFF0B6CE0), size: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
            sliver: SliverList.separated(
              itemCount: model.menus.length,
              itemBuilder: (context, index) {
                final menu = model.menus[index];
                final color = menu.color ?? const Color(0xFF0B6CE0);
                final isDestructive = menu.color != null &&
                    menu.color != const Color(0xFF0B6CE0);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => model.onMenuTap(context, menu.label),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        decoration: BoxDecoration(
                          color: context.secondaryContainer,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDestructive
                                ? color.withValues(alpha: 0.15)
                                : context.tertiaryContainer.withValues(alpha: 0.12),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  menu.icon,
                                  width: 18,
                                  height: 18,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: CustomText(
                                text: menu.label,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: menu.color,
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: color.withValues(alpha: 0.4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 10),
            ),
          ),

          const SliverFillRemaining(
            child: Footer(),
          )
        ],
      ),
    );
  }
}