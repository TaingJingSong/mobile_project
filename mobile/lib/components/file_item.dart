import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:edu_management/register.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

enum FileDisplayType { padIcon, fullIcon }
const _allowedExt = ['.png', '.jpg', '.jpeg'];

class FileItem extends StatelessWidget {
  const FileItem({
    super.key,
    required this.file,
    this.title, 
    this.onDeleted,
    this.showDelete = true,
    this.type = FileDisplayType.padIcon,
    this.height, 
    this.titleSize, 
    this.descSize,
    this.backgroundColor, 
    this.boxShadow,
    this.showBorder = true, 
  });

  final File file;
  final String? title;
  final void Function()? onDeleted;
  final bool showDelete;
  final FileDisplayType type;
  final double? height, titleSize, descSize; 
  final Color? backgroundColor;
  final List<BoxShadow>? boxShadow; 
  final bool showBorder; 


  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create:(context) => _OpenFileViewModel(),
      builder:(context, child) => Consumer<_OpenFileViewModel>(
        builder:(context, model, child) {
          return GestureDetector(
            onTap: () {
              if (model.isLoading) return;
              _openFile(file.path, model);
            },
            child: Container(
              height: height, 
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: showBorder ? Border.all(width: 0.5, color: AppColor.americanSilver) : null,
                color: backgroundColor, 
                boxShadow: boxShadow,
              ),
              child: Row(
                children: [
                  _BuildFilePreview(file: file, type: type, model: model),
                  const SizedBox(width: 16),
                  Expanded(child: _BuildFileInfo(file: file, titleSize: titleSize, descSize: descSize, title: title)),
                  if (showDelete) _BuildDeleteButton(onDeleted: onDeleted),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _openFile(String path, _OpenFileViewModel model) async {
  model.setLoading(true);
  try {
    String filePath = path;

    // Detect if network url
    final isNetwork = path.startsWith('http://') || path.startsWith('https://');

    if (isNetwork) {
      final networkApiService = NetworkApi();
      final dio = networkApiService.dio;
      final tempDir = await getTemporaryDirectory();
      filePath = '${tempDir.path}/${p.basename(path)}';

      // Download directly to filePath
      await dio.download(
        path,
        filePath,
        options: Options(responseType: ResponseType.bytes),
        onReceiveProgress: (count, total) {
          log('Downloading: $count/$total');
        },
      );
    }
    model.setLoading(false); 

    final result = await OpenFile.open(filePath);

    if (result.type != ResultType.done) {
      debugPrint('Could not open file: ${result.message}');
    }

  } catch (e) {
    debugPrint('Error opening file: $e');
  }
}


class _BuildFilePreview extends StatelessWidget {
  const _BuildFilePreview({required this.file, required this.type, required this.model});
  final File file; 
  final FileDisplayType type; 
  final _OpenFileViewModel model; 

  Future<FileMeta> getFileMeta(File file) async {
    final exists = await file.exists();
    final size = exists ? await file.length() : 0;
    final modified = exists ? await file.lastModified() : DateTime.now();
    return FileMeta(exists, size, modified);
  }

  @override
  Widget build(BuildContext context) {
    /// Displays thumbnail (image or pdf icon)
    final rawPath = file.path;
    final isNetwork = rawPath.startsWith('http://') || rawPath.startsWith('https://');

    // get extension correctly
    final ext = isNetwork
        ? p.extension(Uri.parse(rawPath).path).toLowerCase()
        : p.extension(rawPath).toLowerCase();

    return FutureBuilder<FileMeta>(
      future: getFileMeta(file),
      builder: (context, snapshot) {
        final exists = snapshot.data?.exists ?? false;

        if (exists && _allowedExt.contains(ext)) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(file, width: 56, height: 56, cacheWidth: 112, cacheHeight: 112),
          );
        }
        
        return Stack(
          children: [
            Container(
              decoration: type == FileDisplayType.fullIcon ? null : BoxDecoration(borderRadius: BorderRadius.circular(8.0), color: context.secondaryContainer),
              padding: type == FileDisplayType.fullIcon ? null : const EdgeInsets.all(8.0),
              child: _allowedExt.contains(ext)
                  ? CachedNetworkImage(
                      imageUrl: rawPath,
                      width: 40,
                      height: 40,
                      placeholder: (context, url) => const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: SpinKitRing(color: AppColor.primaryColor, size: 24, lineWidth: 2),
                      ),
                      errorWidget: (context, url, error) => const Icon(Icons.photo),
                    )
                  : const Icon(Icons.file_present_rounded, size: 40, color: AppColor.primaryColor),
            ),
            if (model.isLoading)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.0), color: Colors.black26),
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: SpinKitRing(color: AppColor.primaryColor, size: 24, lineWidth: 2),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class FileMeta {
  final bool exists;
  final int size;
  final DateTime modified;

  FileMeta(this.exists, this.size, this.modified);
}

class _BuildFileInfo extends StatelessWidget {
  const _BuildFileInfo({required this.file, required this.titleSize, required this.descSize, this.title});
  final File file; 
  final String? title; 
  final double? titleSize; 
  final double? descSize;

  Future<FileMeta> getFileMeta(File file) async {
    final exists = await file.exists();
    int? size;
    
    if (!exists) {
      size = await getFileSize(file.path);
    } else {
      size = await file.length();
    }

    final modified = exists ? await file.lastModified() : DateTime.now();
    return FileMeta(exists, size ?? 0, modified);
  }


  Future<int?> getFileSize(String url) async {
    final dio = Dio();

    try {
      final response = await dio.head(url);

      if (response.headers.value('content-length') != null) {
        return int.tryParse(response.headers.value('content-length')!);
      }
    } catch (e) {
      debugPrint("Error: $e");
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FileMeta>(
      future: getFileMeta(file),
      builder: (context, snapshot) {
        final size = snapshot.data?.size ?? 0;
        final modified = snapshot.data?.modified ?? DateTime.now();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            CustomText(
              text: title ?? p.basenameWithoutExtension(file.path),
              fontSize: titleSize ?? 14,
              fontWeight: FontWeight.w500,
              color: context.tertiary,
              maxLine: 1,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                CustomText(
                  text: DateFormat('MMM dd, yyyy').format(modified),
                  fontSize: descSize ?? 10,
                  fontWeight: FontWeight.w400,
                  color: context.tertiaryContainer,
                  maxLine: 1,
                ),
                const SizedBox(width: 8),
                CustomText(
                  text: '${(size / (1024 * 1024)).toStringAsFixed(2)} MB',
                  fontSize: descSize ?? 10,
                  fontWeight: FontWeight.w400,
                  color: context.tertiaryContainer,
                  maxLine: 1,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _BuildDeleteButton extends StatelessWidget {
  const _BuildDeleteButton({required this.onDeleted});
  final Function()? onDeleted; 

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final confirm = await showDialog(
          context: context, 
          builder: (context) {
            return CustomDialog(
              title: 'Delete File',
              message: 'Are you sure you want to delete this file?',
              leftButton: CustomDialogButton(label: 'Cancel', onPressed: () => context.pop(false)),
              rightButton: CustomDialogButton(label: 'Delete', onPressed: () => context.pop(true)),
            );
          }
        );
        if (onDeleted != null && confirm) {
          onDeleted!();
        }
      },
      child: SvgPicture.asset(AppImage.delete),
    );
  }
}

class _OpenFileViewModel extends ChangeNotifier {
  bool isLoading = false;

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}