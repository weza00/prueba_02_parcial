class Mascota {
  final int? id;
  final String nombre;
  final String especie;
  final String? raza;
  final int? edadAnios;
  final double? pesoKg;

  Mascota({
    this.id,
    required this.nombre,
    required this.especie,
    this.raza,
    this.edadAnios,
    this.pesoKg,
  });

  // Convert a Mascota into a Map. The keys must correspond to the
  // names of the columns in the database.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'especie': especie,
      'raza': raza,
      'edad_anios': edadAnios,
      'peso_kg': pesoKg,
    };
  }

  // Extract a Mascota object from a Map.
  factory Mascota.fromMap(Map<String, dynamic> map) {
    return Mascota(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      especie: map['especie'] as String,
      raza: map['raza'] as String?,
      edadAnios: map['edad_anios'] as int?,
      pesoKg: map['peso_kg'] != null ? (map['peso_kg'] as num).toDouble() : null,
    );
  }

  Mascota copyWith({
    int? id,
    String? nombre,
    String? especie,
    String? raza,
    int? edadAnios,
    double? pesoKg,
  }) {
    return Mascota(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      especie: especie ?? this.especie,
      raza: raza ?? this.raza,
      edadAnios: edadAnios ?? this.edadAnios,
      pesoKg: pesoKg ?? this.pesoKg,
    );
  }
}
