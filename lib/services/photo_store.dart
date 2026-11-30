import 'dart:io';
import 'dart:typed_data';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class PhotoItem {
  final int id;
  final String path;
  final String frame;
  final int createdAt;
  PhotoItem(this.id, this.path, this.frame, this.createdAt);
}

class PhotoStore {
  static Database? _db;

  static Future<Database> _open() async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'booth.db');
    _db = await openDatabase(path, version: 1, onCreate: (db, _) {
      return db.execute('''
        CREATE TABLE photos(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          path TEXT NOT NULL,
          frame TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )''');
    });
    return _db!;
  }

  /// Return: (item di galeri aplikasi, apakah berhasil masuk galeri HP)
  static Future<(PhotoItem, bool)> save(Uint8List png, String frame) async {
    final dir = Directory(
        p.join((await getApplicationDocumentsDirectory()).path, 'strips'));
    await dir.create(recursive: true);

    final ts = DateTime.now().millisecondsSinceEpoch;
    final file = File(p.join(dir.path, 'booth_$ts.png'));
    await file.writeAsBytes(png);

    var galleryOk = true;
    try {
      await Gal.putImageBytes(png, album: 'SweetBooth', name: 'booth_$ts');
    } catch (_) {
      galleryOk = false;
    }

    final db = await _open();
    final id = await db.insert('photos', {
      'path': file.path,
      'frame': frame,
      'created_at': ts,
    });
    return (PhotoItem(id, file.path, frame, ts), galleryOk);
  }

  static Future<List<PhotoItem>> list() async {
    final db = await _open();
    final rows = await db.query('photos', orderBy: 'created_at DESC');
    return rows
        .map((r) => PhotoItem(r['id'] as int, r['path'] as String,
        r['frame'] as String, r['created_at'] as int))
        .toList();
  }

  static Future<void> delete(PhotoItem item) async {
    final f = File(item.path);
    if (await f.exists()) await f.delete();
    final db = await _open();
    await db.delete('photos', where: 'id = ?', whereArgs: [item.id]);
  }
}