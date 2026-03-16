import 'package:edu_management/register.dart';

class DynamicImage extends StatelessWidget {
  const DynamicImage({
    super.key,
    this.path,
    this.width = 24,
    this.height = 24,
    this.errorPlaceholder, 
    this.radius,
    this.placeholder = AppImage.placeholder,
    this.enableEdit = false, 
  });
  final String? path;
  final double width, height;
  final String placeholder;
  final Widget? errorPlaceholder;
  final double? radius;
  final bool enableEdit;

  String get type {
    if (path?.contains('.png') ?? false) return 'png';
    if (path?.contains('.jpg') ?? false) return 'jpg';
    if (path?.contains('.jpeg') ?? false) return 'jpeg';
    if (path?.contains('.gif') ?? false) return 'gif';
    if (path?.contains('.svg') ?? false) return 'svg';
    return 'png';
  }

  bool get isNetwork {
    return (path?.startsWith('http') ?? false) ||
        (path?.startsWith('https') ?? false);
  }

  @override
  Widget build(BuildContext context) {
    Widget? image;
    if (path == null) {
      return errorPlaceholder ?? SvgPicture.asset(placeholder, width: 50);
    }
    if (type == 'svg') {
      isNetwork
          ? image = SvgPicture.network(
              path!,
              width: width,
              height: height,
              errorBuilder: (context, error, stackTrace) => errorPlaceholder ?? SvgPicture.asset(placeholder, width: width),
            )
          : image = SvgPicture.asset(
              path!,
              width: width,
              height: height,
              errorBuilder: (_, _, _) => errorPlaceholder ?? SvgPicture.asset(placeholder, width: width),
            );
    }
    isNetwork
        ? image = Image.network(
            path!,
            width: width,
            height: height,
            errorBuilder: (_, _, _) => errorPlaceholder ?? SvgPicture.asset(placeholder, width: width),
          )
        : image = Image.asset(
            path!,
            width: width,
            height: height,
            errorBuilder: (_, _, _) => errorPlaceholder ?? SvgPicture.asset(placeholder, width: width),
          );

    if (radius != null) {
      return Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius!),
          child: Stack(
            children: [
              Container(child: image),
              if (enableEdit)
                Positioned.fill(
                  child: Center(
                    child: GestureDetector(
                      onTap: () => onTap(context),
                      child: Container(
                        width: width,
                        height: height,
                        color: Colors.black26,
                        child: const Icon(Icons.edit, color: Colors.white),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return image;
  }

  void onTap(BuildContext context) async {
    final classService = getIt<ClassService>(); 

    final result = await showDialog<String?>(
      context: context, 
      builder: (context) {
        return CustomDialog(
          rightButton: null,
          leftButton: null,
          title: 'Edit Image',
          items: [
            DialogItem(
              icon: AppImage.camera,
              label: 'Camera',
              onPressed: () => context.pop('camera'),
            ),
            DialogItem(
              icon: AppImage.uploadImage,
              label: 'Gallery',
              onPressed: () => context.pop('gallery'),
            ),
            DialogItem(
              icon: AppImage.view,
              label: 'View',
              onPressed: () => context.pop('view'),
            ),
          ],
        );
      }
    );
    
    switch (result ?? '') {
      case 'camera': 
        final file = await FilePickerService().pickImage(isCamera: true);
        if (file != null) {
          GlobalOverlay.instance.showLoader(); 
          await classService.uploadFile(file, {'folder': 'users', 'user_id': GlobalUserSingleton.instance.user?.id});
          if (context.mounted) await getIt<LoginService>().me(context); 
          GlobalOverlay.instance.hideLoader(); 
        }
        break;
      case 'gallery': 
        final file = await FilePickerService().pickImage(isCamera: false);
        if (file != null) {
          GlobalOverlay.instance.showLoader(); 
          await classService.uploadFile(file, {'folder': 'users', 'user_id': GlobalUserSingleton.instance.user?.id});
          if (context.mounted) await getIt<LoginService>().me(context); 
          GlobalOverlay.instance.hideLoader(); 
        }
        break;
      case 'view': 
        if (path == null || !context.mounted) return; 
        showDialog(
          context: context,
          builder: (context) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: DynamicImage(path: path, width: context.width * 0.8, height: context.width * 0.8),
            );
          }
        );
        break;
    }
  }
}
