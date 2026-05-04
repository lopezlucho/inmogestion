import 'package:share_plus/share_plus.dart';
import '../models/inmueble.dart';

class ShareService {
  static void compartirInmueble(Inmueble i) {
    String mensaje = '''
🏠 *DETALLES DE LA PROPIEDAD* 🏠
-------------------------------------------
📍 *Tipo:* ${i.tipoInmueble} en ${i.tipoTransaccion}
💰 *Precio:* Bs ${i.precioBs.toStringAsFixed(0)} / \$us ${i.precioSus.toStringAsFixed(0)}
📏 *Superficie:* ${i.superficie} m²

🛏️ *Habitaciones:* ${i.habitaciones}
🚿 *Baños:* ${i.banos}
🚗 *Garaje:* ${i.garaje}

✨ *Áreas Adicionales:*
${i.tienePatio ? '✅ Patio' : ''}
${i.tieneSala ? '✅ Sala' : ''}
${i.tieneComedor ? '✅ Comedor' : ''}
${i.tieneCocina ? '✅ Cocina' : ''}
${i.tieneAlacena ? '✅ Alacena' : ''}
${i.tieneEscritorio ? '✅ Escritorio' : ''}

🚍 *Transporte:* ${i.transporte}
📍 *Referencia:* ${i.referencia}

---
📱 *Contacto:* ${i.clienteNombre} (${i.clienteCelular})
Generado por InmoGestión
''';

    Share.share(mensaje, subject: 'Información de Propiedad');
  }
}
