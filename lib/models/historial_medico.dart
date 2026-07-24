class HistorialMedico {
  final int? id;
  final int mascotaId;
  final String fecha; // YYYY-MM-DD
  final String tipoConsulta; // "Vacunación", "Desparasitación", "Chequeo", etc.
  final String? descripcion;
  final double? costo;

  HistorialMedico({
    this.id,
    required this.mascotaId,
    required this.fecha,
    required this.tipoConsulta,
    this.descripcion,
    this.costo,
  });

  // Convert a HistorialMedico into a Map.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'mascota_id': mascotaId,
      'fecha': fecha,
      'tipo_consulta': tipoConsulta,
      'descripcion': descripcion,
      'costo': costo,
    };
  }

  // Extract a HistorialMedico object from a Map.
  factory HistorialMedico.fromMap(Map<String, dynamic> map) {
    return HistorialMedico(
      id: map['id'] as int?,
      mascotaId: map['mascota_id'] as int,
      fecha: map['fecha'] as String,
      tipoConsulta: map['tipo_consulta'] as String,
      descripcion: map['descripcion'] as String?,
      costo: map['costo'] != null ? (map['costo'] as num).toDouble() : null,
    );
  }

  HistorialMedico copyWith({
    int? id,
    int? mascotaId,
    String? fecha,
    String? tipoConsulta,
    String? descripcion,
    double? costo,
  }) {
    return HistorialMedico(
      id: id ?? this.id,
      mascotaId: mascotaId ?? this.mascotaId,
      fecha: fecha ?? this.fecha,
      tipoConsulta: tipoConsulta ?? this.tipoConsulta,
      descripcion: descripcion ?? this.descripcion,
      costo: costo ?? this.costo,
    );
  }
}
