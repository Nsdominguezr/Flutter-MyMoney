class Categoria {
  final int? id;
  final String nombre;
  final int? idUsuario;

  Categoria({
    this.id,
    required this.nombre,
    this.idUsuario,
  });

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      id: json['id_categoria'] ?? json['id'],
      nombre: json['nombre'] ?? '',
      idUsuario: json['id_usuario'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      if (idUsuario != null) 'id_usuario': idUsuario,
    };
  }
}

class Saldo {
  final int idUsuario;
  final double totalIngresos;
  final double totalGastos;
  final double saldoActual;

  Saldo({
    required this.idUsuario,
    required this.totalIngresos,
    required this.totalGastos,
    required this.saldoActual,
  });

  factory Saldo.fromJson(Map<String, dynamic> json) {
    return Saldo(
      idUsuario: json['id_usuario'] ?? 0,
      totalIngresos: (json['total_ingresos'] as num?)?.toDouble() ?? 0.0,
      totalGastos: (json['total_gastos'] as num?)?.toDouble() ?? 0.0,
      saldoActual: (json['saldo_actual'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class SaldoCategoria {
  final String categoria;
  final double totalIngresos;
  final double totalGastos;
  final double saldoTotal;

  SaldoCategoria({
    required this.categoria,
    required this.totalIngresos,
    required this.totalGastos,
    required this.saldoTotal,
  });

  factory SaldoCategoria.fromJson(Map<String, dynamic> json) {
    return SaldoCategoria(
      categoria: json['nombre'] ?? '',
      totalIngresos: (json['total_ingresos'] as num?)?.toDouble() ?? 0.0,
      totalGastos: (json['total_gastos'] as num?)?.toDouble() ?? 0.0,
      saldoTotal: (json['saldo_total'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Estadistica {
  final String categoria;
  final double total;

  Estadistica({
    required this.categoria,
    required this.total,
  });

  factory Estadistica.fromJson(Map<String, dynamic> json) {
    return Estadistica(
      categoria: json['categoria'] ?? '',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Usuario {
  final int? id;
  final String nombre;
  final String email;
  final String? password;

  Usuario({
    this.id,
    required this.nombre,
    required this.email,
    this.password,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] ?? json['id_usuario'],
      nombre: json['nombre'] ?? '',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'email': email,
      if (password != null) 'password': password,
    };
  }
}

class Transaccion {
  final int? id;
  final double monto;
  final String descripcion;
  final String tipo;
  final int? idCategoria;
  final String? fecha;
  final String? categoria;

  Transaccion({
    this.id,
    required this.monto,
    required this.descripcion,
    required this.tipo,
    this.idCategoria,
    this.fecha,
    this.categoria,
  });

  factory Transaccion.fromJson(Map<String, dynamic> json) {
    return Transaccion(
      id: json['id'] ?? json['id_transaccion'],
      monto: (json['monto'] as num).toDouble(),
      descripcion: json['descripcion'] ?? '',
      tipo: json['tipo'] ?? 'gasto',
      idCategoria: json['id_categoria'],
      fecha: json['fecha'],
      categoria: json['categoria'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'monto': monto,
      'descripcion': descripcion,
      'tipo': tipo,
      if (idCategoria != null) 'id_categoria': idCategoria,
    };
  }
}