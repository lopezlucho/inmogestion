import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/inmueble.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'inmogestion.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE inmuebles(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente_nombre TEXT,
        cliente_celular TEXT,
        cliente_correo TEXT,
        tipo_transaccion TEXT,
        tipo_inmueble TEXT,
        precio_bs REAL,
        precio_sus REAL,
        tipo_cambio REAL,
        habitaciones INTEGER,
        banos INTEGER,
        garaje INTEGER,
        tiene_patio INTEGER,
        tiene_sala INTEGER,
        tiene_comedor INTEGER,
        tiene_cocina INTEGER,
        tiene_alacena INTEGER,
        tiene_escritorio INTEGER,
        superficie REAL,
        transporte TEXT,
        referencia TEXT,
        latitud REAL,
        longitud REAL,
        fotos TEXT,
        fecha_creacion TEXT
      )
    ''');
  }

  Future<int> insertInmueble(Inmueble inmueble) async {
    Database db = await database;
    return await db.insert('inmuebles', inmueble.toMap());
  }

  Future<List<Inmueble>> getInmuebles() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('inmuebles', orderBy: 'fecha_creacion DESC');
    return List.generate(maps.length, (i) {
      return Inmueble.fromMap(maps[i]);
    });
  }

  Future<int> updateInmueble(Inmueble inmueble) async {
    Database db = await database;
    return await db.update(
      'inmuebles',
      inmueble.toMap(),
      where: 'id = ?',
      whereArgs: [inmueble.id],
    );
  }

  Future<int> deleteInmueble(int id) async {
    Database db = await database;
    return await db.delete(
      'inmuebles',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<String> getDbPath() async {
    return join(await getDatabasesPath(), 'inmogestion.db');
  }
}
