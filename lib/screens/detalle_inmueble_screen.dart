import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/inmueble.dart';
import '../services/share_service.dart';

class DetalleInmuebleScreen extends StatelessWidget {
  final Inmueble inmueble;

  const DetalleInmuebleScreen({super.key, required this.inmueble});

  Future<void> _abrirWhatsApp() async {
    String numero = inmueble.clienteCelular.replaceAll(RegExp(r'\D'), '');
    if (!numero.startsWith('591')) numero = '591$numero'; // Asumiendo Bolivia
    final Uri url = Uri.parse("https://wa.me/$numero?text=Hola ${inmueble.clienteNombre}, le contacto por la propiedad en ${inmueble.referencia}");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('No se pudo abrir WhatsApp');
    }
  }

  Future<void> _verEnMaps() async {
    final Uri url = Uri.parse("https://www.google.com/maps/search/?api=1&query=${inmueble.latitud},${inmueble.longitud}");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('No se pudo abrir Google Maps');
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> listaFotos = inmueble.fotos.isNotEmpty ? inmueble.fotos.split(',') : [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Captación'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => ShareService.compartirInmueble(inmueble),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Galería de Fotos (Header)
            if (listaFotos.isNotEmpty)
              SizedBox(
                height: 250,
                child: PageView.builder(
                  itemCount: listaFotos.length,
                  itemBuilder: (context, index) {
                    return Image.file(File(listaFotos[index]), fit: BoxFit.cover);
                  },
                ),
              )
            else
              Container(
                height: 200,
                color: Colors.grey[900],
                child: const Center(child: Icon(Icons.no_photography, size: 80, color: Colors.grey)),
              ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${inmueble.tipoInmueble} en ${inmueble.tipoTransaccion}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigoAccent),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          '\$us ${inmueble.precioSus.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.greenAccent),
                        ),
                      ),
                    ],
                  ),
                  Text('Bs ${inmueble.precioBs.toStringAsFixed(0)} (T/C: ${inmueble.tipoCambio})', style: const TextStyle(color: Colors.grey)),
                  
                  const Divider(height: 30),
                  
                  _buildSectionTitle('Información del Cliente'),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(inmueble.clienteNombre),
                    subtitle: Text(inmueble.clienteCelular),
                    trailing: IconButton(
                      icon: const Icon(Icons.message, color: Colors.green),
                      onPressed: _abrirWhatsApp,
                    ),
                  ),

                  const Divider(height: 30),

                  _buildSectionTitle('Características Técnicas'),
                  Wrap(
                    spacing: 20,
                    runSpacing: 10,
                    children: [
                      _buildInfoIcon(Icons.king_bed, '${inmueble.habitaciones} Habitaciones'),
                      _buildInfoIcon(Icons.bathtub, '${inmueble.banos} Baños'),
                      _buildInfoIcon(Icons.straighten, '${inmueble.superficie} m² Superficie'),
                      _buildInfoIcon(Icons.directions_car, '${inmueble.garaje} Garaje(s)'),
                    ],
                  ),

                  const SizedBox(height: 20),
                  _buildSectionTitle('Áreas Incluidas'),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (inmueble.tienePatio) _buildAreaChip('Patio'),
                      if (inmueble.tieneSala) _buildAreaChip('Sala'),
                      if (inmueble.tieneComedor) _buildAreaChip('Comedor'),
                      if (inmueble.tieneCocina) _buildAreaChip('Cocina'),
                      if (inmueble.tieneAlacena) _buildAreaChip('Alacena'),
                      if (inmueble.tieneEscritorio) _buildAreaChip('Escritorio'),
                    ],
                  ),

                  const Divider(height: 30),

                  _buildSectionTitle('Ubicación y Referencias'),
                  _buildInfoIcon(Icons.directions_bus, 'Transporte: ${inmueble.transporte}'),
                  const SizedBox(height: 8),
                  _buildInfoIcon(Icons.map, 'Referencia: ${inmueble.referencia}'),
                  const SizedBox(height: 10),
                  if (inmueble.latitud != 0)
                    ElevatedButton.icon(
                      onPressed: _verEnMaps,
                      icon: const Icon(Icons.directions),
                      label: const Text('Ver en Google Maps'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800]),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigoAccent)),
    );
  }

  Widget _buildInfoIcon(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: Colors.indigoAccent),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 15)),
      ],
    );
  }

  Widget _buildAreaChip(String label) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: Colors.indigoAccent.withOpacity(0.1),
      side: const BorderSide(color: Colors.indigoAccent),
    );
  }
}
