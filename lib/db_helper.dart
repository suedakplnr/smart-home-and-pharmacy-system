import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  initDb() async {
    String path = join(await getDatabasesPath(), 'saglik.db');
    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute(
          "CREATE TABLE alarmlar(id INTEGER PRIMARY KEY AUTOINCREMENT, ilac TEXT, saat TEXT)");
    });
  }

  // Alarm Kaydet
  Future<int> alarmKaydet(String ilac, String saat) async {
    var dbClient = await db;
    return await dbClient.insert('alarmlar', {'ilac': ilac, 'saat': saat});
  }

  // Alarmları Getir
  Future<List<Map<String, dynamic>>> alarmlariGetir() async {
    var dbClient = await db;
    return await dbClient.query('alarmlar');
  }

  // Alarm Sil
  Future<int> alarmSil(int id) async {
    var dbClient = await db;
    return await dbClient.delete('alarmlar', where: 'id = ?', whereArgs: [id]);
  }
}