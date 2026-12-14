
class Ticket {
  final String id;
  final String titulo;
  final String descripcion;
  final String estado;
  final String usuarioId;
  final DateTime fechaCreacion;

  Ticket({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.estado,
    required this.usuarioId,
    required this.fechaCreacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'estado': estado,
      'usuarioId': usuarioId,
      'fechaCreacion': fechaCreacion.toIso8601String(),
    };
  }

  factory Ticket.fromMap(String id, Map<String, dynamic> map) {
    return Ticket(
      id: id,
      titulo: map['titulo'] ?? '',
      descripcion: map['descripcion'] ?? '',
      estado: map['estado'] ?? 'Pendiente',
      usuarioId: map['usuarioId'] ?? '',
      fechaCreacion: DateTime.tryParse(
        map['fechaCreacion'] ?? '',
      ) ??
          DateTime.now(),
    );
  }
}

