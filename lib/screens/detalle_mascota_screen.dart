import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/db_helper.dart';
import '../models/mascota.dart';
import '../models/historial_medico.dart';

class DetalleMascotaScreen extends StatefulWidget {
  final int mascotaId;

  const DetalleMascotaScreen({super.key, required this.mascotaId});

  @override
  State<DetalleMascotaScreen> createState() => _DetalleMascotaScreenState();
}

class _DetalleMascotaScreenState extends State<DetalleMascotaScreen> {
  Mascota? _mascota;
  List<HistorialMedico> _historial = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDatos();
  }

  Future<void> _loadDatos() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final db = DBHelper.instance;
      final mascota = await db.getMascota(widget.mascotaId);
      final historial = await db.getHistorialByMascota(widget.mascotaId);
      setState(() {
        _mascota = mascota;
        _historial = historial;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar datos: $e')),
      );
    }
  }

  String _getEspecieEmoji(String especie) {
    switch (especie.toLowerCase()) {
      case 'perro':
        return '🐶';
      case 'gato':
        return '🐱';
      case 'ave':
        return '🐦';
      case 'reptil':
        return '🦎';
      case 'conejo':
        return '🐰';
      case 'pez':
        return '🐟';
      case 'tortuga':
        return '🐢';
      default:
        return '🐾';
    }
  }

  Color _getEspecieColor(String especie) {
    switch (especie.toLowerCase()) {
      case 'perro':
        return Colors.indigo.shade600;
      case 'gato':
        return Colors.purple.shade600;
      case 'ave':
        return Colors.teal.shade600;
      case 'reptil':
        return Colors.green.shade700;
      case 'conejo':
        return Colors.pink.shade600;
      default:
        return Colors.blueGrey.shade600;
    }
  }

  Color _getConsultaColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'vacunación':
      case 'vacunacion':
        return Colors.blue.shade600;
      case 'desparasitación':
      case 'desparasitacion':
        return Colors.green.shade600;
      case 'chequeo':
        return Colors.orange.shade600;
      case 'cirugía':
      case 'cirugia':
        return Colors.red.shade600;
      case 'urgencia':
        return Colors.purple.shade600;
      default:
        return Colors.blueGrey.shade600;
    }
  }

  void _mostrarFormularioHistorial() {
    final formKey = GlobalKey<FormState>();
    final descripcionController = TextEditingController();
    final costoController = TextEditingController();
    final fechaController = TextEditingController(
      text: DateTime.now().toString().substring(0, 10), // Default to today's date YYYY-MM-DD
    );

    String tipoSeleccionado = 'Chequeo';
    final tipos = ['Vacunación', 'Desparasitación', 'Chequeo', 'Cirugía', 'Urgencia', 'Otro'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'Agregar Registro Médico',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      // Date selector field
                      TextFormField(
                        controller: fechaController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Fecha *',
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        onTap: () async {
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: Colors.teal.shade800,
                                    onPrimary: Colors.white,
                                    onSurface: Colors.black,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (pickedDate != null) {
                            fechaController.text =
                                pickedDate.toString().substring(0, 10);
                          }
                        },
                      ),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        initialValue: tipoSeleccionado,
                        decoration: InputDecoration(
                          labelText: 'Tipo de Consulta *',
                          prefixIcon: const Icon(Icons.assignment),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        items: tipos.map((t) {
                          return DropdownMenuItem(
                            value: t,
                            child: Text(t),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              tipoSeleccionado = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: descripcionController,
                        decoration: InputDecoration(
                          labelText: 'Descripción / Diagnóstico',
                          prefixIcon: const Icon(Icons.description),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: costoController,
                        decoration: InputDecoration(
                          labelText: 'Costo (Opcional)',
                          prefixIcon: const Icon(Icons.attach_money),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            if (newValue.text.isEmpty) return newValue;
                            if (newValue.text == '.' || (newValue.text.endsWith('.') && '.'.allMatches(newValue.text).length == 1)) {
                              return newValue;
                                  }
                            final val = double.tryParse(newValue.text);
                            return (val != null && val >= 0) ? newValue : oldValue;
                          }),
                        ],
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final val = double.tryParse(value);
                            if (val == null || val < 0) {
                              return 'Costo inválido';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 25),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            final nuevoRegistro = HistorialMedico(
                              mascotaId: widget.mascotaId,
                              fecha: fechaController.text,
                              tipoConsulta: tipoSeleccionado,
                              descripcion: descripcionController.text.trim().isEmpty
                                  ? null
                                  : descripcionController.text.trim(),
                              costo: costoController.text.isEmpty
                                  ? null
                                  : double.parse(costoController.text),
                            );

                            final messenger = ScaffoldMessenger.of(context);
                            final navigator = Navigator.of(context);
                            try {
                              await DBHelper.instance.insertHistorial(nuevoRegistro);
                              messenger.showSnackBar(
                                const SnackBar(content: Text('Registro médico agregado')),
                              );
                              navigator.pop();
                              _loadDatos();
                            } catch (e) {
                              messenger.showSnackBar(
                                SnackBar(content: Text('Error al guardar: $e')),
                              );
                            }
                          }
                        },
                        child: const Text(
                          'Agregar Registro',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _eliminarRegistroHistorial(HistorialMedico registro) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirmar Eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este registro médico? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && registro.id != null) {
      try {
        await DBHelper.instance.deleteHistorial(registro.id!);
        messenger.showSnackBar(
          const SnackBar(content: Text('Registro médico eliminado')),
        );
        _loadDatos();
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(content: Text('Error al eliminar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detalles de Mascota'),
          backgroundColor: Colors.teal.shade800,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: Colors.teal),
        ),
      );
    }

    if (_mascota == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detalles de Mascota'),
          backgroundColor: Colors.teal.shade800,
        ),
        body: const Center(
          child: Text('No se encontró la mascota seleccionada.'),
        ),
      );
    }

    final pet = _mascota!;
    final colorEspecie = _getEspecieColor(pet.especie);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          pet.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Mascot Profile Header Card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.teal.shade800,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    // Hero widget matching the list avatar
                    Hero(
                      tag: 'pet-avatar-${pet.id}',
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: colorEspecie.withValues(alpha: 0.15),
                        child: Text(
                          _getEspecieEmoji(pet.especie),
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pet.nombre,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${pet.especie}${pet.raza != null ? " • ${pet.raza}" : ""}',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (pet.edadAnios != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.cake, size: 14, color: Colors.teal.shade700),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${pet.edadAnios} ${pet.edadAnios == 1 ? "año" : "años"}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.teal.shade900,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                              if (pet.pesoKg != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.monitor_weight, size: 14, color: Colors.teal.shade700),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${pet.pesoKg} Kg',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.teal.shade900,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // History Section Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Historial Médico',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                Text(
                  '${_historial.length} ${_historial.length == 1 ? "registro" : "registros"}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          // History List
          Expanded(
            child: _historial.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history_edu,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Sin registros médicos',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Registra su primera vacuna o consulta.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _historial.length,
                    itemBuilder: (context, index) {
                      final item = _historial[index];
                      final colorTipo = _getConsultaColor(item.tipoConsulta);

                      return Card(
                        elevation: 1.5,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: colorTipo.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      item.tipoConsulta.toUpperCase(),
                                      style: TextStyle(
                                        color: colorTipo,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        item.fecha,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                        onPressed: () => _eliminarRegistroHistorial(item),
                                        tooltip: 'Eliminar registro',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (item.descripcion != null && item.descripcion!.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  item.descripcion!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade800,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                              if (item.costo != null) ...[
                                const SizedBox(height: 10),
                                Divider(height: 1, color: Colors.grey.shade200),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Costo de consulta:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                    Text(
                                      '\$${item.costo!.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal.shade900,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarFormularioHistorial,
        label: const Text('Agregar Consulta', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add_moderator),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
      ),
    );
  }
}
