import 'package:flutter/material.dart';
import '../models/inmueble.dart';

class InmuebleCard extends StatelessWidget {
  final Inmueble inmueble;
  final VoidCallback onTap;

  const InmuebleCard({super.key, required this.inmueble, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.indigoAccent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      inmueble.tipoTransaccion.toUpperCase(),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    'Bs ${inmueble.precioBs.toStringAsFixed(0)} / \$us ${inmueble.precioSus.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${inmueble.tipoInmueble} - ${inmueble.clienteNombre}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      inmueble.referencia.isEmpty ? 'Sin referencia de ubicación' : inmueble.referencia,
                      style: const TextStyle(color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildIconInfo(Icons.king_bed, '${inmueble.habitaciones}'),
                  _buildIconInfo(Icons.bathtub, '${inmueble.banos}'),
                  _buildIconInfo(Icons.straighten, '${inmueble.superficie} m²'),
                  _buildIconInfo(Icons.directions_car, '${inmueble.garaje}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconInfo(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.indigoAccent),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}
