import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../models/inmueble.dart';
import '../services/database_service.dart';

class RegistroInmuebleScreen extends StatefulWidget {
  const RegistroInmuebleScreen({super.key});

  @override
  State<RegistroInmuebleScreen> createState() => _RegistroInmuebleScreenState();
}

class _RegistroInmuebleScreenState extends State<RegistroInmuebleScreen> {
  // ... (controllers remain same)
  final _formKey = GlobalKey<FormState>();
  
  final _nombreCtrl = TextEditingController();
  final _celularCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _precioBsCtrl = TextEditingController();
  final _precioSusCtrl = TextEditingController();
  final _tipoCambioCtrl = TextEditingController(text: "6.96");
  final _superficieCtrl = TextEditingController();
  final _transporteCtrl = TextEditingController();
  final _referenciaCtrl = TextEditingController();
  final _latitudCtrl = TextEditingController();
  final _longitudCtrl = TextEditingController();

  // ... (state variables remain same)
  String _tipoTransaccion = 'Venta';
  String _tipoInmueble = 'Casa';
  int _habitaciones = 0;
  int _banos = 0;
  int _garaje = 0;
  
  bool _tienePatio = false;
  bool _tieneSala = false;
  bool _tieneComedor = false;
  bool _tieneCocina = false;
  bool _tieneAlacena = false;
  bool _tieneEscritorio = false;

  List<String> _fotosPaths = [];
  final ImagePicker _picker = ImagePicker();

  void _calcularPrecios(String value, bool isBs) {
    double tc = double.tryParse(_tipoCambioCtrl.text) ?? 1.0;
    if (isBs) {
      double bs = double.tryParse(value) ?? 0;
      _precioSusCtrl.text = (bs / tc).toStringAsFixed(2);
    } else {
      double sus = double.tryParse(value) ?? 0;
      _precioBsCtrl.text = (sus * tc).toStringAsFixed(2);
    }
  }

  Future<void> _tomarFoto() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() {
        _fotosPaths.add(photo.path);
      });
    }
  }

  Future<void> _seleccionarFoto() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _fotosPaths.addAll(images.map((e) => e.path));
      });
    }
  }

  Future<void> _obtenerUbicacion() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Los servicios de ubicación están desactivados.')),
        );
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Los permisos de ubicación fueron denegados.')),
          );
        }
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Los permisos de ubicación están denegados permanentemente.')),
        );
      }
      return;
    } 

    try {
      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _latitudCtrl.text = position.latitude.toString();
        _longitudCtrl.text = position.longitude.toString();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ubicación capturada correctamente')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al capturar ubicación: $e')),
        );
      }
    }
  }

  void _guardar() async {
    if (_formKey.currentState!.validate()) {
      final nuevoInmueble = Inmueble(
        clienteNombre: _nombreCtrl.text,
        clienteCelular: _celularCtrl.text,
        clienteCorreo: _correoCtrl.text,
        tipoTransaccion: _tipoTransaccion,
        tipoInmueble: _tipoInmueble,
        precioBs: double.tryParse(_precioBsCtrl.text) ?? 0,
        precioSus: double.tryParse(_precioSusCtrl.text) ?? 0,
        tipoCambio: double.tryParse(_tipoCambioCtrl.text) ?? 6.96,
        habitaciones: _habitaciones,
        banos: _banos,
        garaje: _garaje,
        tienePatio: _tienePatio,
        tieneSala: _tieneSala,
        tieneComedor: _tieneComedor,
        tieneCocina: _tieneCocina,
        tieneAlacena: _tieneAlacena,
        tieneEscritorio: _tieneEscritorio,
        superficie: double.tryParse(_superficieCtrl.text) ?? 0,
        transporte: _transporteCtrl.text,
        referencia: _referenciaCtrl.text,
        latitud: double.tryParse(_latitudCtrl.text) ?? 0,
        longitud: double.tryParse(_longitudCtrl.text) ?? 0,
        fotos: _fotosPaths.join(','),
        fechaCreacion: DateTime.now().toIso8601String(),
      );

      await DatabaseService().insertInmueble(nuevoInmueble);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Captación')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionTitle('Datos del Cliente'),
            TextFormField(controller: _nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre Completo')),
            TextFormField(controller: _celularCtrl, decoration: const InputDecoration(labelText: 'Celular / WhatsApp'), keyboardType: TextInputType.phone),
            
            const SizedBox(height: 20),
            _buildSectionTitle('Tipo de Negocio'),
            DropdownButtonFormField<String>(
              value: _tipoTransaccion,
              items: ['Venta', 'Alquiler', 'Anticrético'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _tipoTransaccion = v!),
            ),
            DropdownButtonFormField<String>(
              value: _tipoInmueble,
              items: ['Casa', 'Departamento', 'Local Comercial', 'Tienda'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _tipoInmueble = v!),
            ),

            const SizedBox(height: 20),
            _buildSectionTitle('Precio y Moneda'),
            Row(
              children: [
                Expanded(child: TextFormField(controller: _tipoCambioCtrl, decoration: const InputDecoration(labelText: 'T/C'), keyboardType: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: TextFormField(controller: _precioBsCtrl, decoration: const InputDecoration(labelText: 'Precio Bs'), keyboardType: TextInputType.number, onChanged: (v) => _calcularPrecios(v, true))),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: TextFormField(controller: _precioSusCtrl, decoration: const InputDecoration(labelText: 'Precio \$us'), keyboardType: TextInputType.number, onChanged: (v) => _calcularPrecios(v, false))),
              ],
            ),

            const SizedBox(height: 20),
            _buildSectionTitle('Galería de Fotos'),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _fotosPaths.length + 1,
                itemBuilder: (context, index) {
                  if (index == _fotosPaths.length) {
                    return _buildAddPhotoButton();
                  }
                  return _buildPhotoItem(index);
                },
              ),
            ),

            const SizedBox(height: 20),
            _buildSectionTitle('Detalles Técnicos'),
            Row(
              children: [
                _buildCounter('Habitaciones', _habitaciones, (v) => setState(() => _habitaciones = v)),
                _buildCounter('Baños', _banos, (v) => setState(() => _banos = v)),
                _buildCounter('Garajes', _garaje, (v) => setState(() => _garaje = v)),
              ],
            ),
            
            const SizedBox(height: 10),
            TextFormField(controller: _superficieCtrl, decoration: const InputDecoration(labelText: 'Superficie (m²)'), keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                _buildChip('Patio', _tienePatio, (v) => setState(() => _tienePatio = v)),
                _buildChip('Sala', _tieneSala, (v) => setState(() => _tieneSala = v)),
                _buildChip('Comedor', _tieneComedor, (v) => setState(() => _tieneComedor = v)),
                _buildChip('Cocina', _tieneCocina, (v) => setState(() => _tieneCocina = v)),
                _buildChip('Alacena', _tieneAlacena, (v) => setState(() => _tieneAlacena = v)),
                _buildChip('Escritorio', _tieneEscritorio, (v) => setState(() => _tieneEscritorio = v)),
              ],
            ),

            const SizedBox(height: 20),
            _buildSectionTitle('Ubicación'),
            TextFormField(controller: _transporteCtrl, decoration: const InputDecoration(labelText: 'Transporte Cercano')),
            TextFormField(controller: _referenciaCtrl, decoration: const InputDecoration(labelText: 'Referencia / Dirección')),
            const SizedBox(height: 10),
            ElevatedButton.icon(onPressed: _obtenerUbicacion, icon: const Icon(Icons.my_location), label: const Text('Capturar Ubicación Actual')),
            
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _guardar,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.indigoAccent),
              child: const Text('GUARDAR CAPTACIÓN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigoAccent)),
    );
  }

  Widget _buildPhotoItem(int index) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        image: DecorationImage(image: FileImage(File(_fotosPaths[index])), fit: BoxFit.cover),
      ),
      child: Align(
        alignment: Alignment.topRight,
        child: IconButton(
          icon: const Icon(Icons.remove_circle, color: Colors.red),
          onPressed: () => setState(() => _fotosPaths.removeAt(index)),
        ),
      ),
    );
  }

  Widget _buildAddPhotoButton() {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          builder: (context) => Wrap(
            children: [
              ListTile(leading: const Icon(Icons.camera_alt), title: const Text('Tomar Foto'), onTap: () { Navigator.pop(context); _tomarFoto(); }),
              ListTile(leading: const Icon(Icons.photo_library), title: const Text('Galería'), onTap: () { Navigator.pop(context); _seleccionarFoto(); }),
            ],
          ),
        );
      },
      child: Container(
        width: 100,
        decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.indigoAccent, style: BorderStyle.solid)),
        child: const Icon(Icons.add_a_photo, color: Colors.indigoAccent),
      ),
    );
  }

  Widget _buildCounter(String label, int value, Function(int) onChanged) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(icon: const Icon(Icons.remove, size: 20), onPressed: () => value > 0 ? onChanged(value - 1) : null),
              Text('$value'),
              IconButton(icon: const Icon(Icons.add, size: 20), onPressed: () => onChanged(value + 1)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildChip(String label, bool selected, Function(bool) onSelected) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: Colors.indigoAccent.withOpacity(0.3),
      checkmarkColor: Colors.indigoAccent,
    );
  }
}
