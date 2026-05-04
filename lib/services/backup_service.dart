import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'database_service.dart';

class BackupService {
  static Future<void> crearBackup() async {
    try {
      final dbService = DatabaseService();
      await dbService.closeDatabase();
      
      String dbPath = await dbService.getDbPath();
      File dbFile = File(dbPath);
      
      if (await dbFile.exists()) {
        final directory = await getTemporaryDirectory();
        final backupPath = '${directory.path}/InmoGestion_Backup_${DateTime.now().millisecondsSinceEpoch}.db';
        
        await dbFile.copy(backupPath);
        
        // Compartir el archivo para que el usuario lo guarde
        await Share.shareXFiles([XFile(backupPath)], text: 'Respaldo de InmoGestión');
      }
    } catch (e) {
      print('Error en backup: $e');
    }
  }

  static Future<bool> restaurarBackup(String sourcePath) async {
    try {
      final dbService = DatabaseService();
      await dbService.closeDatabase();
      
      String dbPath = await dbService.getDbPath();
      File sourceFile = File(sourcePath);
      
      if (await sourceFile.exists()) {
        await sourceFile.copy(dbPath);
        return true;
      }
      return false;
    } catch (e) {
      print('Error en restauración: $e');
      return false;
    }
  }
}
