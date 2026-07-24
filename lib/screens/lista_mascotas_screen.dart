import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/db_helper.dart';
import '../models/mascota.dart';
import 'detalle_mascota_screen.dart';

class ListaMascotasScreen extends StatefulWidget {
  const ListaMascotasScreen({super.key});

  @override
  State<ListaMascotasScreen> createState() => _ListaMascotasScreenState();
}

class _ListaMascotasScreenState extends State<ListaMascotasScreen> {
  List<Mascota> _mascotas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMascotas();
  }

  Future<void> _loadMascotas() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final mascotas = await DBHelper.instance.getMascotas();
      setState(() {
        _mascotas = mascotas;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar mascotas: $e')),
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

  void _mostrarFormularioMascota({Mascota? mascota}) {
    final formKey = GlobalKey<FormState>();
    final nombreController = TextEditingController(text: mascota?.nombre ?? '');
    final razaController = TextEditingController(text: mascota?.raza ?? '');
    final edadController = TextEditingController(
        text: mascota?.edadAnios != null ? mascota!.edadAnios.toString() : '');
    final pesoController = TextEditingController(
        text: mascota?.pesoKg != null ? mascota!.pesoKg.toString() : '');

    final predefinedSpecies = ['Perro', 'Gato', 'Ave', 'Reptil'];
    final isPredefined = mascota == null || predefinedSpecies.contains(mascota.especie);

    String especieSeleccionada = isPredefined ? (mascota?.especie ?? 'Perro') : 'Otro';
    bool mostrarEspeciePersonalizada = mascota != null && !isPredefined;
    final especies = ['Perro', 'Gato', 'Ave', 'Reptil', 'Otro'];

    final especiePersonalizadaController = TextEditingController(
      text: isPredefined ? '' : mascota.especie,
    );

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
                        mascota == null ? 'Registrar Nueva Mascota' : 'Editar Mascota',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: nombreController,
                        decoration: InputDecoration(
                          labelText: 'Nombre *',
                          prefixIcon: const Icon(Icons.badge),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El nombre es obligatorio';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        initialValue: especieSeleccionada,
                        decoration: InputDecoration(
                          labelText: 'Especie *',
                          prefixIcon: const Icon(Icons.category),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        items: especies.map((esp) {
                          return DropdownMenuItem(
                            value: esp,
                            child: Text(esp),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              especieSeleccionada = val;
                              mostrarEspeciePersonalizada = (val == 'Otro');
                            });
                          }
                        },
                      ),
                      if (mostrarEspeciePersonalizada) ...[
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: especiePersonalizadaController,
                          decoration: InputDecoration(
                            labelText: 'Especie Personalizada *',
                            prefixIcon: const Icon(Icons.edit_note),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          validator: (value) {
                            if (mostrarEspeciePersonalizada && (value == null || value.trim().isEmpty)) {
                              return 'Por favor escribe la especie';
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: razaController,
                        decoration: InputDecoration(
                          labelText: 'Raza (Opcional)',
                          prefixIcon: const Icon(Icons.science),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: edadController,
                              decoration: InputDecoration(
                                labelText: 'Edad (Años)',
                                prefixIcon: const Icon(Icons.cake),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final val = int.tryParse(value);
                                  if (val == null || val < 0) {
                                    return 'Edad inválida';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: TextFormField(
                              controller: pesoController,
                              decoration: InputDecoration(
                                labelText: 'Peso (Kg)',
                                prefixIcon: const Icon(Icons.monitor_weight),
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
                                    return 'Peso inválido';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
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
                            final especieFinal = especieSeleccionada == 'Otro'
                                ? especiePersonalizadaController.text.trim()
                                : especieSeleccionada;

                            final nuevaMascota = Mascota(
                              id: mascota?.id,
                              nombre: nombreController.text.trim(),
                              especie: especieFinal,
                              raza: razaController.text.trim().isEmpty ? null : razaController.text.trim(),
                              edadAnios: edadController.text.isEmpty ? null : int.parse(edadController.text),
                              pesoKg: pesoController.text.isEmpty ? null : double.parse(pesoController.text),
                            );

                            final messenger = ScaffoldMessenger.of(context);
                            final navigator = Navigator.of(context);
                            try {
                              if (mascota == null) {
                                await DBHelper.instance.insertMascota(nuevaMascota);
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Mascota registrada correctamente')),
                                );
                              } else {
                                await DBHelper.instance.updateMascota(nuevaMascota);
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Mascota actualizada correctamente')),
                                );
                              }
                              navigator.pop();
                              _loadMascotas();
                            } catch (e) {
                              messenger.showSnackBar(
                                SnackBar(content: Text('Error al guardar: $e')),
                              );
                            }
                          }
                        },
                        child: Text(
                          mascota == null ? 'Registrar' : 'Guardar Cambios',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  Future<void> _eliminarMascota(Mascota mascota) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirmar Eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar a ${mascota.nombre}? Esto borrará permanentemente todo su historial médico en cascada.'),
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

    if (confirmed == true && mascota.id != null) {
      try {
        await DBHelper.instance.deleteMascota(mascota.id!);
        messenger.showSnackBar(
          SnackBar(content: Text('${mascota.nombre} y su historial fueron eliminados')),
        );
        _loadMascotas();
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(content: Text('Error al eliminar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          'Registro de Mascotas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMascotas,
            tooltip: 'Actualizar lista',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.teal),
            )
          : _mascotas.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.pets,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hay mascotas registradas',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Presiona el botón + para registrar una.',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _mascotas.length,
                  itemBuilder: (context, index) {
                    final pet = _mascotas[index];
                    final colorEspecie = _getEspecieColor(pet.especie);

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          // Navigate to detail page. When returning, reload data.
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetalleMascotaScreen(mascotaId: pet.id!),
                            ),
                          );
                          _loadMascotas();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              // Hero tag ensures smooth transition when looking at pet details
                              Hero(
                                tag: 'pet-avatar-${pet.id}',
                                child: CircleAvatar(
                                  radius: 28,
                                  backgroundColor: colorEspecie.withValues(alpha: 0.15),
                                  child: Text(
                                    _getEspecieEmoji(pet.especie),
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pet.nombre,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${pet.especie}${pet.raza != null ? " • ${pet.raza}" : ""}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        if (pet.edadAnios != null) ...[
                                          Icon(Icons.cake, size: 14, color: Colors.teal.shade600),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${pet.edadAnios} ${pet.edadAnios == 1 ? "año" : "años"}',
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                          const SizedBox(width: 12),
                                        ],
                                        if (pet.pesoKg != null) ...[
                                          Icon(Icons.monitor_weight, size: 14, color: Colors.teal.shade600),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${pet.pesoKg} Kg',
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                    onPressed: () => _mostrarFormularioMascota(mascota: pet),
                                    tooltip: 'Editar mascota',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => _eliminarMascota(pet),
                                    tooltip: 'Eliminar mascota',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormularioMascota(),
        label: const Text('Nueva Mascota', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
      ),
    );
  }
}
