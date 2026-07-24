import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';
import '../models/mascota.dart';
import '../models/historial_medico.dart';
import 'web_storage_stub.dart' if (dart.library.html) 'web_storage_web.dart' as web_storage;

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  // Web in-memory state fallback
  final List<Mascota> _webMascotas = [];
  final List<HistorialMedico> _webHistorial = [];
  int _webNextMascotaId = 1;
  int _webNextHistorialId = 1;

  DBHelper._init() {
    if (kIsWeb) {
      _seedWebData();
    }
  }

  void _seedWebData() {
    final loadedMascotas = web_storage.loadWebMascotas();
    final loadedHistorial = web_storage.loadWebHistorial();

    if (loadedMascotas.isEmpty) {
      _webMascotas.addAll([
        Mascota(id: 1, nombre: 'Firulais', especie: 'Perro', raza: 'Labrador', edadAnios: 5, pesoKg: 25.5),
        Mascota(id: 2, nombre: 'Michi', especie: 'Gato', raza: 'Siamés', edadAnios: 2, pesoKg: 4.2),
      ]);
      _webNextMascotaId = 3;
      web_storage.saveWebMascotas(_webMascotas);
    } else {
      _webMascotas.addAll(loadedMascotas);
      _webNextMascotaId = _webMascotas.fold<int>(0, (max, m) => (m.id ?? 0) > max ? m.id! : max) + 1;
    }

    if (loadedHistorial.isEmpty && loadedMascotas.isEmpty) {
      _webHistorial.addAll([
        HistorialMedico(id: 1, mascotaId: 1, fecha: '2026-01-15', tipoConsulta: 'Vacunación', descripcion: 'Vacuna contra la rabia', costo: 45.0),
        HistorialMedico(id: 2, mascotaId: 1, fecha: '2026-03-20', tipoConsulta: 'Desparasitación', descripcion: 'Pastilla antiparasitaria anual', costo: 15.5),
        HistorialMedico(id: 3, mascotaId: 2, fecha: '2026-02-10', tipoConsulta: 'Chequeo', descripcion: 'Control general y peso', costo: 30.0),
        HistorialMedico(id: 4, mascotaId: 2, fecha: '2026-05-12', tipoConsulta: 'Vacunación', descripcion: 'Vacuna triple felina', costo: 50.0),
      ]);
      _webNextHistorialId = 5;
      web_storage.saveWebHistorial(_webHistorial);
    } else {
      _webHistorial.addAll(loadedHistorial);
      _webNextHistorialId = _webHistorial.fold<int>(0, (max, h) => (h.id ?? 0) > max ? h.id! : max) + 1;
    }
  }

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('Database is not available on Web. Use in-memory operations.');
    }
    if (_database != null) return _database!;
    _database = await _initDB('mascotas_historial.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // If on desktop (Windows, macOS, Linux), initialize FFI
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE mascotas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        especie TEXT NOT NULL,
        raza TEXT,
        edad_anios INTEGER,
        peso_kg REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE historial_medico (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mascota_id INTEGER NOT NULL,
        fecha TEXT NOT NULL,
        tipo_consulta TEXT NOT NULL,
        descripcion TEXT,
        costo REAL,
        FOREIGN KEY (mascota_id) REFERENCES mascotas (id) ON DELETE CASCADE
      )
    ''');

    await _seedDatabase(db);
  }

  Future _seedDatabase(Database db) async {
    final firulaisId = await db.insert('mascotas', {
      'nombre': 'Firulais',
      'especie': 'Perro',
      'raza': 'Labrador',
      'edad_anios': 5,
      'peso_kg': 25.5
    });

    await db.insert('historial_medico', {
      'mascota_id': firulaisId,
      'fecha': '2026-01-15',
      'tipo_consulta': 'Vacunación',
      'descripcion': 'Vacuna contra la rabia',
      'costo': 45.0
    });

    await db.insert('historial_medico', {
      'mascota_id': firulaisId,
      'fecha': '2026-03-20',
      'tipo_consulta': 'Desparasitación',
      'descripcion': 'Pastilla antiparasitaria anual',
      'costo': 15.5
    });

    final michiId = await db.insert('mascotas', {
      'nombre': 'Michi',
      'especie': 'Gato',
      'raza': 'Siamés',
      'edad_anios': 2,
      'peso_kg': 4.2
    });

    await db.insert('historial_medico', {
      'mascota_id': michiId,
      'fecha': '2026-02-10',
      'tipo_consulta': 'Chequeo',
      'descripcion': 'Control general y peso',
      'costo': 30.0
    });

    await db.insert('historial_medico', {
      'mascota_id': michiId,
      'fecha': '2026-05-12',
      'tipo_consulta': 'Vacunación',
      'descripcion': 'Vacuna triple felina',
      'costo': 50.0
    });
  }

  // --- CRUD MASCOTAS ---

  Future<int> insertMascota(Mascota mascota) async {
    if (kIsWeb) {
      final id = _webNextMascotaId++;
      final nueva = mascota.copyWith(id: id);
      _webMascotas.add(nueva);
      web_storage.saveWebMascotas(_webMascotas);
      return id;
    }
    final db = await instance.database;
    return await db.insert('mascotas', mascota.toMap());
  }

  Future<List<Mascota>> getMascotas() async {
    if (kIsWeb) {
      final list = List<Mascota>.from(_webMascotas);
      list.sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
      return list;
    }
    final db = await instance.database;
    final result = await db.query('mascotas', orderBy: 'nombre ASC');
    return result.map((json) => Mascota.fromMap(json)).toList();
  }

  Future<Mascota?> getMascota(int id) async {
    if (kIsWeb) {
      try {
        return _webMascotas.firstWhere((element) => element.id == id);
      } catch (_) {
        return null;
      }
    }
    final db = await instance.database;
    final maps = await db.query(
      'mascotas',
      columns: ['id', 'nombre', 'especie', 'raza', 'edad_anios', 'peso_kg'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Mascota.fromMap(maps.first);
    } else {
      return null;
    }
  }

  Future<int> updateMascota(Mascota mascota) async {
    if (kIsWeb) {
      final index = _webMascotas.indexWhere((element) => element.id == mascota.id);
      if (index != -1) {
        _webMascotas[index] = mascota;
        web_storage.saveWebMascotas(_webMascotas);
        return 1;
      }
      return 0;
    }
    final db = await instance.database;
    return db.update(
      'mascotas',
      mascota.toMap(),
      where: 'id = ?',
      whereArgs: [mascota.id],
    );
  }

  Future<int> deleteMascota(int id) async {
    if (kIsWeb) {
      _webMascotas.removeWhere((element) => element.id == id);
      _webHistorial.removeWhere((element) => element.mascotaId == id);
      web_storage.saveWebMascotas(_webMascotas);
      web_storage.saveWebHistorial(_webHistorial);
      return 1;
    }
    final db = await instance.database;
    return await db.delete(
      'mascotas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- CRUD HISTORIAL MEDICO ---

  Future<int> insertHistorial(HistorialMedico historial) async {
    if (kIsWeb) {
      final id = _webNextHistorialId++;
      final nuevo = historial.copyWith(id: id);
      _webHistorial.add(nuevo);
      web_storage.saveWebHistorial(_webHistorial);
      return id;
    }
    final db = await instance.database;
    return await db.insert('historial_medico', historial.toMap());
  }

  Future<List<HistorialMedico>> getHistorialByMascota(int mascotaId) async {
    if (kIsWeb) {
      final list = _webHistorial.where((element) => element.mascotaId == mascotaId).toList();
      list.sort((a, b) => b.fecha.compareTo(a.fecha));
      return list;
    }
    final db = await instance.database;
    final result = await db.query(
      'historial_medico',
      where: 'mascota_id = ?',
      whereArgs: [mascotaId],
      orderBy: 'fecha DESC',
    );
    return result.map((json) => HistorialMedico.fromMap(json)).toList();
  }

  Future<int> deleteHistorial(int id) async {
    if (kIsWeb) {
      final initialLength = _webHistorial.length;
      _webHistorial.removeWhere((element) => element.id == id);
      web_storage.saveWebHistorial(_webHistorial);
      return initialLength - _webHistorial.length;
    }
    final db = await instance.database;
    return await db.delete(
      'historial_medico',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    if (kIsWeb) return;
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}
