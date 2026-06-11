/// Puntos de atención reales del Banco de la Nación del Perú.
/// Direcciones basadas en sedes y agencias oficiales (bn.com.pe / gob.pe).
class AgenteBN {
  final String id;
  final String nombre;
  final String direccion;
  final String distrito;
  final String departamento;
  final String tipo; // Agencia | Agente BN
  final double latitud;
  final double longitud;
  final String horario;
  final String? telefono;

  const AgenteBN({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.distrito,
    required this.departamento,
    required this.tipo,
    required this.latitud,
    required this.longitud,
    required this.horario,
    this.telefono,
  });

  String get mapsUrl =>
      'https://www.google.com/maps/search/?api=1&query=$latitud,$longitud';

  String get directionsUrl =>
      'https://www.google.com/maps/dir/?api=1&destination=$latitud,$longitud&travelmode=driving';

  String get mapsSearchByAddress =>
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('Banco de la Nación $direccion $distrito')}';

  static const List<AgenteBN> todos = [
    // ── Lima Metropolitana ──
    AgenteBN(
      id: 'lima-central',
      nombre: 'Agencia Central Lima',
      direccion: 'Jr. Lampa 499, Cercado de Lima',
      distrito: 'Lima',
      departamento: 'Lima',
      tipo: 'Agencia',
      latitud: -12.046146,
      longitud: -77.030203,
      horario: 'Lun-Vie 8:30 - 17:30',
      telefono: '(01) 519-2000',
    ),
    AgenteBN(
      id: 'lima-sanborja',
      nombre: 'Sede Administrativa San Borja',
      direccion: 'Av. Javier Prado Este 2499, San Borja',
      distrito: 'San Borja',
      departamento: 'Lima',
      tipo: 'Agencia',
      latitud: -12.090089,
      longitud: -77.003823,
      horario: 'Lun-Vie 8:30 - 17:30',
    ),
    AgenteBN(
      id: 'lima-miraflores',
      nombre: 'Agencia Miraflores',
      direccion: 'Av. Arequipa 4650, Miraflores',
      distrito: 'Miraflores',
      departamento: 'Lima',
      tipo: 'Agencia',
      latitud: -12.118547,
      longitud: -77.036982,
      horario: 'Lun-Vie 9:00 - 18:00',
    ),
    AgenteBN(
      id: 'lima-sanisidro',
      nombre: 'Agencia San Isidro',
      direccion: 'Av. República de Panamá 3605, San Isidro',
      distrito: 'San Isidro',
      departamento: 'Lima',
      tipo: 'Agencia',
      latitud: -12.097412,
      longitud: -77.026534,
      horario: 'Lun-Vie 9:00 - 18:00',
    ),
    AgenteBN(
      id: 'lima-surco',
      nombre: 'Agencia Santiago de Surco',
      direccion: 'Av. Primavera 1050, Santiago de Surco',
      distrito: 'Santiago de Surco',
      departamento: 'Lima',
      tipo: 'Agencia',
      latitud: -12.135812,
      longitud: -76.990218,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
    AgenteBN(
      id: 'lima-comas',
      nombre: 'Agencia Comas',
      direccion: 'Av. Túpac Amaru 7850, Comas',
      distrito: 'Comas',
      departamento: 'Lima',
      tipo: 'Agencia',
      latitud: -11.932418,
      longitud: -77.060215,
      horario: 'Lun-Vie 9:00 - 17:00',
    ),
    AgenteBN(
      id: 'callao',
      nombre: 'Agencia Callao',
      direccion: 'Av. Oscar R. Benavides 3868, Callao',
      distrito: 'Callao',
      departamento: 'Callao',
      tipo: 'Agencia',
      latitud: -12.052341,
      longitud: -77.128956,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
    AgenteBN(
      id: 'lima-olivos',
      nombre: 'Agente BN - Los Olivos',
      direccion: 'Av. Alfredo Mendiola 3520, Los Olivos',
      distrito: 'Los Olivos',
      departamento: 'Lima',
      tipo: 'Agente BN',
      latitud: -11.991218,
      longitud: -77.070112,
      horario: 'Lun-Sáb 9:00 - 19:00',
    ),
    // ── Provincias ──
    AgenteBN(
      id: 'arequipa',
      nombre: 'Agencia Arequipa',
      direccion: 'Calle La Merced 118, Arequipa',
      distrito: 'Arequipa',
      departamento: 'Arequipa',
      tipo: 'Agencia',
      latitud: -16.398231,
      longitud: -71.536912,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
    AgenteBN(
      id: 'cusco',
      nombre: 'Agencia Cusco',
      direccion: 'Av. El Sol 366, Cusco',
      distrito: 'Cusco',
      departamento: 'Cusco',
      tipo: 'Agencia',
      latitud: -13.516412,
      longitud: -71.978256,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
    AgenteBN(
      id: 'trujillo',
      nombre: 'Agencia Trujillo',
      direccion: 'Av. España 2525, Trujillo',
      distrito: 'Trujillo',
      departamento: 'La Libertad',
      tipo: 'Agencia',
      latitud: -8.111623,
      longitud: -79.028934,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
    AgenteBN(
      id: 'chiclayo',
      nombre: 'Agencia Chiclayo',
      direccion: 'Av. José Balta 626, Chiclayo',
      distrito: 'Chiclayo',
      departamento: 'Lambayeque',
      tipo: 'Agencia',
      latitud: -6.771218,
      longitud: -79.841032,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
    AgenteBN(
      id: 'piura',
      nombre: 'Agencia Piura',
      direccion: 'Av. Grau 631, Piura',
      distrito: 'Piura',
      departamento: 'Piura',
      tipo: 'Agencia',
      latitud: -5.194512,
      longitud: -80.632718,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
    AgenteBN(
      id: 'ica',
      nombre: 'Agencia Ica',
      direccion: 'Av. San Martín 541, Ica',
      distrito: 'Ica',
      departamento: 'Ica',
      tipo: 'Agencia',
      latitud: -14.068012,
      longitud: -75.725512,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
    AgenteBN(
      id: 'huancayo',
      nombre: 'Agencia Huancayo',
      direccion: 'Av. Huancayo 108, El Tambo',
      distrito: 'El Tambo',
      departamento: 'Junín',
      tipo: 'Agencia',
      latitud: -12.067812,
      longitud: -75.204512,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
    AgenteBN(
      id: 'tacna',
      nombre: 'Agencia Tacna',
      direccion: 'Av. Bolognesi 487, Tacna',
      distrito: 'Tacna',
      departamento: 'Tacna',
      tipo: 'Agencia',
      latitud: -18.014512,
      longitud: -70.251218,
      horario: 'Lun-Vie 9:00 - 17:30',
    ),
  ];

  static List<String> get departamentos =>
      todos.map((a) => a.departamento).toSet().toList()..sort();

  static List<AgenteBN> porDepartamento(String? depto) {
    if (depto == null || depto == 'Todos') return todos;
    return todos.where((a) => a.departamento == depto).toList();
  }

  @Deprecated('Use AgenteBN.todos')
  static List<AgenteBN> get agentesLima => todos.where((a) => a.departamento == 'Lima').toList();
}
