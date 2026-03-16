import 'package:edu_management/register.dart';
import 'package:image_picker/image_picker.dart';

class FilePickerService {
  Future<File?> pickImage({bool? isCamera}) async {
    final XFile? selectedImage = await ImagePicker().pickImage(
      source: isCamera == null ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (selectedImage != null) {
      return File(selectedImage.path);
    }
    return null;
  }

  static Future<File?> pickFile({
    List<String>? allowedExtensions, 
    bool allowMultiple = false,       
    FileType fileType = FileType.any, 
  }) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: fileType,
        allowMultiple: allowMultiple,
        allowedExtensions: allowedExtensions,
      );

      if (result != null) {
        if (allowMultiple) {
          return File(result.files.first.path!);
        } else {
          return File(result.files.single.path!);
        }
      } else {
        return null;
      }
    } catch (e) {
      Logger.log('Error picking file: $e');
      return null;
    }
  }

  static Future<List<File>?> pickMultipleFiles({
    List<String>? allowedExtensions,
    FileType fileType = FileType.any,
  }) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: fileType,
        allowMultiple: true,
        allowedExtensions: allowedExtensions,
      );

      if (result != null) {
        return result.paths.map((path) => File(path!)).toList();
      } else {
        return null;
      }
    } catch (e) {
      Logger.log('Error picking multiple files: $e');
      return null;
    }
  }
}