import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';


class StorageService {
  final _storage = FirebaseStorage.instance;


  Future<String> uploadImage(File file, String path) async {
    final ref = _storage.ref().child(path);
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }


  Future<void> deleteByUrl(String url) async {
    try {
      await FirebaseStorage.instance.refFromURL(url).delete();
    } catch (_) {
      // ignore
    }
  }
}

