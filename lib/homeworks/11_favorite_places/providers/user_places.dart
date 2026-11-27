import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/place.dart';
import '../services/place_database.dart';

final userPlacesProvider = NotifierProvider<UserPlacesNotifier, List<Place>>(
  UserPlacesNotifier.new,
);

class UserPlacesNotifier extends Notifier<List<Place>> {
  Future<void> _pendingOperation = Future<void>.value();

  @override
  List<Place> build() => [];

  // Serialize loads and writes so a load cannot overwrite a newly saved place.
  Future<void> _enqueue(Future<void> Function() operation) {
    final result = _pendingOperation.then((_) => operation());
    _pendingOperation = result.catchError((Object _) {});
    return result;
  }

  Future<void> addPlace(String title, File image, PlaceLocation location) {
    return _enqueue(() async {
      final id = uuid.v4();
      final documents = await getApplicationDocumentsDirectory();
      final extension = path.extension(image.path).toLowerCase();
      final relativePath = path.join(
        'place_images',
        '$id${extension.isEmpty ? '.jpg' : extension}',
      );
      final savedImage = File(path.join(documents.path, relativePath));
      final place = Place(
        id: id,
        title: title,
        image: savedImage,
        location: location,
      );

      try {
        await savedImage.parent.create(recursive: true);
        await image.copy(savedImage.path);
        final db = await PlaceDatabase.database;
        await db.insert('user_places', {
          'id': place.id,
          'title': place.title,
          'image': relativePath,
          'lat': location.latitude,
          'lng': location.longitude,
          'address': location.address,
        });
      } catch (_) {
        try {
          if (await savedImage.exists()) await savedImage.delete();
        } on FileSystemException {
          // Preserve the original save error if cleanup also fails.
        }
        rethrow;
      }

      state = [place, ...state];
    });
  }

  Future<void> loadPlaces() {
    return _enqueue(() async {
      final db = await PlaceDatabase.database;
      final rows = await db.query('user_places', orderBy: 'rowid DESC');
      final documents = await getApplicationDocumentsDirectory();
      final places = <Place>[];

      for (final row in rows) {
        final storedPath = row['image'] as String;
        final image = File(
          path.isAbsolute(storedPath)
              ? storedPath
              : path.join(documents.path, storedPath),
        );
        if (!await image.exists()) continue;

        places.add(
          Place(
            id: row['id'] as String,
            title: row['title'] as String,
            image: image,
            location: PlaceLocation(
              latitude: (row['lat'] as num).toDouble(),
              longitude: (row['lng'] as num).toDouble(),
              address: row['address'] as String,
            ),
          ),
        );
      }

      state = places;
    });
  }
}
