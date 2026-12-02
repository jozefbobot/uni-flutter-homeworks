import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/image_comparison.dart';

class SavedComparisonsStore {
  SavedComparisonsStore({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file() async {
    final directory = await _directory();
    return File(path.join(directory.path, 'earth_rewind_comparisons.json'));
  }

  Future<List<ImageComparison>> load() async {
    var file = await _file();
    if (!await file.exists()) {
      // Read comparisons saved before the app was renamed.
      file = File(path.join(file.parent.path, 'zem_zhora_comparisons.json'));
      if (!await file.exists()) return const [];
    }

    final json = jsonDecode(await file.readAsString());
    if (json is! List) {
      throw const FormatException('Uložené porovnania musia byť v zozname.');
    }

    final comparisons = <ImageComparison>[];
    for (final item in json) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Neplatné uložené porovnanie.');
      }
      comparisons.add(ImageComparison.fromJson(item));
    }
    return List.unmodifiable(comparisons);
  }

  Future<void> save(List<ImageComparison> comparisons) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');

    // Keep the previous file intact until the new contents are written.
    final json = jsonEncode(comparisons.map((item) => item.toJson()).toList());
    await temporary.writeAsString(json, flush: true);
    await temporary.rename(file.path);
  }
}
