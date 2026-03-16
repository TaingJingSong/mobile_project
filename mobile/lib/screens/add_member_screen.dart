import 'package:edu_management/register.dart';

class AddMemberScreen extends StatelessWidget {
  const AddMemberScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<AddMemberController>(
      builder: (context, model, child) {
        return Scaffold(
          appBar: CustomAppBar(
            title: 'Add Members',
            actions: [
              if (model.selectedUsers.isNotEmpty)
                GestureDetector(
                  onTap: () => model.onAdd(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 0.5),
                    ),
                    child: Row(
                      spacing: 6,
                      children: [
                        const Icon(Icons.person_add_rounded, color: Colors.white, size: 14),
                        CustomText(
                          text: 'Add (${model.selectedUsers.length})',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          body: _BuildBody(model: model),
        );
      },
      model: AddMemberController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final AddMemberController model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // ── Search + selected tags ─────────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: context.secondaryContainer,
              border: Border(
                bottom: BorderSide(
                  color: context.tertiaryContainer.withValues(alpha: 0.12),
                  width: 0.5,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Selected tags
                if (model.selectedUsers.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: model.selectedUsers.map((user) {
                        return _UserTag(
                          user: user,
                          onRemove: () => model.removeUser(user),
                        );
                      }).toList(),
                    ),
                  ),

                // Search field
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.tertiaryContainer.withValues(alpha: 0.15),
                        width: 0.5,
                      ),
                    ),
                    child: TextField(
                      controller: model.searchController,
                      onChanged: model.onSearch,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search by email or name...',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: context.tertiaryContainer.withValues(alpha: 0.6),
                        ),
                        prefixIcon: Icon(Icons.search_rounded, size: 18, color: context.tertiaryContainer),
                        suffixIcon: model.searchController.text.isNotEmpty
                            ? GestureDetector(
                                onTap: model.clearSearch,
                                child: Icon(Icons.close_rounded, size: 16, color: context.tertiaryContainer),
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Results list ───────────────────────────────────────────
          Expanded(
            child: model.isLoading
                ? const Center(child: CircularProgressIndicator.adaptive())
                : model.searchResults.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                        itemCount: model.searchResults.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final user = model.searchResults[index];
                          final isSelected = model.selectedUsers.any((u) => u.id == user.id);
                          return _UserResultTile(
                            user: user,
                            isSelected: isSelected,
                            onTap: () => isSelected
                                ? model.removeUser(user)
                                : model.selectUser(user),
                            alreadyMember: model.existingMemberIds.contains(user.id),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final hasQuery = model.searchController.text.isNotEmpty;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF0B6CE0).withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasQuery ? Icons.search_off_rounded : Icons.person_search_rounded,
              size: 40,
              color: const Color(0xFF0B6CE0).withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 16),
          CustomText(
            text: hasQuery ? 'No users found' : 'Search for users',
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 4),
          CustomText(
            text: hasQuery
                ? 'Try a different email or name'
                : 'Type an email or name to get started',
            fontSize: 12,
            color: context.tertiaryContainer,
          ),
        ],
      ),
    );
  }
}

// ── Selected user tag ──────────────────────────────────────────────────────
class _UserTag extends StatelessWidget {
  const _UserTag({required this.user, required this.onRemove});
  final UserModel? user;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 6, 5),
      decoration: BoxDecoration(
        color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF0B6CE0).withValues(alpha: 0.25),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          // Mini avatar
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0B6CE0).withValues(alpha: 0.2),
            ),
            child: Center(
              child: CustomText(
                text: user?.fullName.isNotEmpty == true
                    ? user?.fullName[0].toUpperCase()
                    : '?',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0B6CE0),
              ),
            ),
          ),
          CustomText(
            text: user?.fullName ?? user?.email ?? '',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF0B6CE0),
          ),
          // Remove button
          GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0B6CE0).withValues(alpha: 0.15),
              ),
              child: const Icon(Icons.close_rounded, size: 10, color: Color(0xFF0B6CE0)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Search result tile ─────────────────────────────────────────────────────
class _UserResultTile extends StatelessWidget {
  const _UserResultTile({
    required this.user,
    required this.isSelected,
    required this.onTap,
    required this.alreadyMember,
  });

  final UserModel user;
  final bool isSelected;
  final VoidCallback onTap;

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final words = name.trim().split(' ');
    if (words.length >= 2) return '${words[0][0]}${words[1][0]}'.toUpperCase();
    return name[0].toUpperCase();
  }
  final bool alreadyMember;

  @override
  Widget build(BuildContext context) {
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF0B6CE0).withValues(alpha: 0.06)
              : context.secondaryContainer,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0B6CE0).withValues(alpha: 0.3)
                : context.tertiaryContainer.withValues(alpha: 0.12),
            width: isSelected ? 1 : 0.5,
          ),
        ),
        child: Row(
          spacing: 12,
          children: [
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFF0B6CE0).withValues(alpha: 0.1),
              ),
              child: user.imageLink?.isNotEmpty == true
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: DynamicImage(path: user.imageLink, width: 44, height: 44),
                    )
                  : Center(
                      child: Text(
                        _getInitials(user.fullName),
                        style: const TextStyle(
                          color: Color(0xFF0B6CE0),
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
            ),

            // Name + email
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  CustomText(
                    text: user.fullName,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    maxLine: 1,
                  ),
                  Row(
                    spacing: 4,
                    children: [
                      Icon(Icons.email_outlined, size: 12, color: context.tertiaryContainer),
                      Flexible(
                        child: CustomText(
                          text: user.email ?? '-',
                          fontSize: 12,
                          color: context.tertiaryContainer,
                          maxLine: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Replace the check circle with:
            if (alreadyMember)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: context.tertiaryContainer.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomText(
                  text: 'In class',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: context.tertiaryContainer,
                ),
              ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? const Color(0xFF0B6CE0)
                    : context.tertiaryContainer.withValues(alpha: 0.08),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF0B6CE0)
                      : context.tertiaryContainer.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Icon(
                isSelected ? Icons.check_rounded : Icons.add_rounded,
                size: 15,
                color: isSelected ? Colors.white : context.tertiaryContainer.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
