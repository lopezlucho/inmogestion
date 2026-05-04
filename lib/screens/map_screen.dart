import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/inmueble.dart';
import 'detalle_inmueble_screen.dart';

class MapScreen extends StatelessWidget {
  final List<Inmueble> inmuebles;

  const MapScreen({super.key, required this.inmuebles});

  @override
  Widget build(BuildContext context) {
    // Filtrar inmuebles que tengan coordenadas válidas
    final inmueblesConGPS = inmuebles.where((i) => i.latitud != 0 && i.longitud != 0).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de Captaciones')),
      body: FlutterMap(
        options: MapOptions(
          center: inmueblesConGPS.isNotEmpty 
              ? LatLng(inmueblesConGPS.first.latitud, inmueblesConGPS.first.longitud)
              : LatLng(-16.5000, -68.1500), // La Paz, Bolivia por defecto
          zoom: 13.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.inmogestion.app',
          ),
          MarkerLayer(
            markers: inmueblesConGPS.map((i) {
              return Marker(
                point: LatLng(i.latitud, i.longitud),
                width: 40,
                height: 40,
                builder: (context) => GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DetalleInmuebleScreen(inmueble: i)),
                    );
                  },
                  child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
