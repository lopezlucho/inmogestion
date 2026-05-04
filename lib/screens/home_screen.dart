import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/inmueble.dart';
import '../services/database_service.dart';
import '../services/share_service.dart';
import '../services/backup_service.dart';
import '../widgets/inmueble_card.dart';
import 'registro_inmueble_screen.dart';
import 'detalle_inmueble_screen.dart';
import 'map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Inmueble> _inmuebles = [];
  List<Inmueble> _filtrados = [];
  bool _isLoading = true;
  String _filtroTexto = "";
  String _filtroTipo = "Todos";

  @override
  void initState() {
    super.initState();
    _cargarInmuebles();
  }

  Future<void> _cargarInmuebles() async {
    setState(() => _isLoading = true);
    final datos = await DatabaseService().getInmuebles();
    setState(() {
      _inmuebles = datos;
      _filtrados = datos;
      _isLoading = false;
    });
  }

  void _aplicarFiltros(String texto) {
    setState(() {
      _filtroTexto = texto.toLowerCase();
      _filtrados = _inmuebles.where((i) {
        final coincideTexto = i.clienteNombre.toLowerCase().contains(_filtroTexto) || 
                              i.referencia.toLowerCase().contains(_filtroTexto) ||
                              i.tipoInmueble.toLowerCase().contains(_filtroTexto);
        final coincideTipo = _filtroTipo == "Todos" || i.tipoTransaccion == _filtroTipo;
        return coincideTexto && coincideTipo;
      }).toList();
    });
  }

  Future<void> _restaurarBackup() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result != null && result.files.single.path != null) {
      bool exito = await BackupService.restaurarBackup(result.files.single.path!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(exito ? 'Base de datos restaurada correctamente' : 'Error al restaurar backup')),
        );
        if (exito) _cargarInmuebles();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('InmoGestión'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: _aplicarFiltros,
              decoration: InputDecoration(
                hintText: 'Buscar por cliente, tipo o zona...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MapScreen(inmuebles: _filtrados)),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (val) {
              setState(() => _filtroTipo = val);
              _aplicarFiltros(_filtroTexto);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: "Todos", child: Text("Ver Todos")),
              const PopupMenuItem(value: "Venta", child: Text("Solo Ventas")),
              const PopupMenuItem(value: "Alquiler", child: Text("Solo Alquileres")),
              const PopupMenuItem(value: "Anticrético", child: Text("Solo Anticréticos")),
            ],
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1F1F1F)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.home_work, size: 50, color: Colors.indigoAccent),
                  SizedBox(height: 10),
                  Text('InmoGestión v1.0', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.backup, color: Colors.greenAccent),
              title: const Text('Crear Backup'),
              subtitle: const Text('Exportar base de datos'),
              onTap: () {
                Navigator.pop(context);
                BackupService.crearBackup();
              },
            ),
            ListTile(
              leading: const Icon(Icons.restore, color: Colors.orangeAccent),
              title: const Text('Restaurar Backup'),
              subtitle: const Text('Importar archivo .db'),
              onTap: () {
                Navigator.pop(context);
                _restaurarBackup();
              },
            ),
          ],
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _filtrados.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.home_work_outlined, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    _inmuebles.isEmpty ? 'No hay captaciones registradas' : 'No se encontraron resultados',
                    style: const TextStyle(color: Colors.grey, fontSize: 18),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _cargarInmuebles,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filtrados.length,
                itemBuilder: (context, index) {
                  final inmueble = _filtrados[index];
                  return InmuebleCard(
                    inmueble: inmueble,
                    onTap: () {
                      _mostrarOpciones(inmueble);
                    },
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegistroInmuebleScreen()),
          );
          _cargarInmuebles(); // Recargar al volver
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _mostrarOpciones(Inmueble i) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.visibility, color: Colors.indigoAccent),
              title: const Text('Ver Detalle Completo'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => DetalleInmuebleScreen(inmueble: i)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: Colors.greenAccent),
              title: const Text('Compartir por WhatsApp'),
              onTap: () {
                Navigator.pop(context);
                ShareService.compartirInmueble(i);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.redAccent),
              title: const Text('Eliminar'),
              onTap: () async {
                await DatabaseService().deleteInmueble(i.id!);
                Navigator.pop(context);
                _cargarInmuebles();
              },
            ),
          ],
        );
      },
    );
  }
}
