// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_util.dart';
// Imports other custom actions
// Imports custom functions
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!


/// Converts a list of MediaFilePickerStruct to a list of FFUploadedFile
Future<List<FFUploadedFile>> convertMediaFilesToFFUploadedFilesAction(
    List<MediaFilePickerStruct> mediaFiles) async {
  // Skip files with empty bytesList and convert to FFUploadedFile
  return mediaFiles
      .where((file) => file.bytesList.isNotEmpty)
      .map((file) => FFUploadedFile(
            name: file.filename,
            bytes: Uint8List.fromList(file.bytesList),
          ))
      .toList();
}
// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!
