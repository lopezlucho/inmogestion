class Inmueble {
  final int? id;
  final String clienteNombre;
  final String clienteCelular;
  final String clienteCorreo;
  final String tipoTransaccion; // Venta, Alquiler, Anticretico
  final String tipoInmueble; // Casa, Departamento, Local, Tienda
  final double precioBs;
  final double precioSus;
  final double tipoCambio;
  final int habitaciones;
  final int banos;
  final int garaje;
  final bool tienePatio;
  final bool tieneSala;
  final bool tieneComedor;
  final bool tieneCocina;
  final bool tieneAlacena;
  final bool tieneEscritorio;
  final double superficie;
  final String transporte;
  final String referencia;
  final double latitud;
  final double longitud;
  final String fotos; // Rutas separadas por comas
  final String fechaCreacion;

  Inmueble({
    this.id,
    required this.clienteNombre,
    required this.clienteCelular,
    required this.clienteCorreo,
    required this.tipoTransaccion,
    required this.tipoInmueble,
    required this.precioBs,
    required this.precioSus,
    required this.tipoCambio,
    required this.habitaciones,
    required this.banos,
    required this.garaje,
    required this.tienePatio,
    required this.tieneSala,
    required this.tieneComedor,
    required this.tieneCocina,
    required this.tieneAlacena,
    required this.tieneEscritorio,
    required this.superficie,
    required this.transporte,
    required this.referencia,
    required this.latitud,
    required this.longitud,
    required this.fotos,
    required this.fechaCreacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente_nombre': clienteNombre,
      'cliente_celular': clienteCelular,
      'cliente_correo': clienteCorreo,
      'tipo_transaccion': tipoTransaccion,
      'tipo_inmueble': tipoInmueble,
      'precio_bs': precioBs,
      'precio_sus': precioSus,
      'tipo_cambio': tipoCambio,
      'habitaciones': habitaciones,
      'banos': banos,
      'garaje': garaje,
      'tiene_patio': tienePatio ? 1 : 0,
      'tiene_sala': tieneSala ? 1 : 0,
      'tiene_comedor': tieneComedor ? 1 : 0,
      'tiene_cocina': tieneCocina ? 1 : 0,
      'tiene_alacena': tieneAlacena ? 1 : 0,
      'tiene_escritorio': tieneEscritorio ? 1 : 0,
      'superficie': superficie,
      'transporte': transporte,
      'referencia': referencia,
      'latitud': latitud,
      'longitud': longitud,
      'fotos': fotos,
      'fecha_creacion': fechaCreacion,
    };
  }

  factory Inmueble.fromMap(Map<String, dynamic> map) {
    return Inmueble(
      id: map['id'],
      clienteNombre: map['cliente_nombre'],
      clienteCelular: map['cliente_celular'],
      clienteCorreo: map['cliente_correo'],
      tipoTransaccion: map['tipo_transaccion'],
      tipoInmueble: map['tipo_inmueble'],
      precioBs: map['precio_bs'],
      precioSus: map['precio_sus'],
      tipoCambio: map['tipo_cambio'],
      habitaciones: map['habitaciones'],
      banos: map['banos'],
      garaje: map['garaje'],
      tienePatio: map['tiene_patio'] == 1,
      tieneSala: map['tiene_sala'] == 1,
      tieneComedor: map['tiene_comedor'] == 1,
      tieneCocina: map['tiene_cocina'] == 1,
      tieneAlacena: map['tiene_alacena'] == 1,
      tieneEscritorio: map['tiene_escritorio'] == 1,
      superficie: map['superficie'],
      transporte: map['transporte'],
      referencia: map['referencia'],
      latitud: map['latitud'],
      longitud: map['longitud'],
      fotos: map['fotos'],
      fechaCreacion: map['fecha_creacion'],
    );
  }
}
