import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'map_screen.dart';

class LugarDetailScreen extends StatelessWidget {
  final DocumentSnapshot lugar;

  const LugarDetailScreen({super.key, required this.lugar});

  @override
  Widget build(BuildContext context) {
    final data = lugar.data() as Map<String, dynamic>;

    final nombre = data['nombre'] ?? 'Sin nombre';
    final descripcion = data['descripcion'] ?? '';
    final imagenUrl = data['imagen_url'] ?? '';
    final direccion = data['direccion'];
    final horario = data['horario'];
    final sitioWeb = data['sitio_web'];
    final categoria = data['categoria'];
    final lat = data['latitud'];
    final lng = data['longitud'];

    return Scaffold(
      appBar: AppBar(title: Text(nombre)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imagenUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imagenUrl,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(descripcion, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            if (direccion != null) ...[
              const Text(
                'Dirección:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(direccion),
              const SizedBox(height: 8),
            ],
            if (horario != null) ...[
              const Text(
                'Horario:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(horario),
              const SizedBox(height: 8),
            ],
            if (categoria != null) ...[
              const Text(
                'Categoría:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(categoria),
              const SizedBox(height: 8),
            ],
            if (sitioWeb != null) ...[
              const Text(
                'Sitio web:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(sitioWeb),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 16),
            if (lat != null && lng != null)
              ElevatedButton.icon(
                icon: const Icon(Icons.map),
                label: const Text('Ver en Mapa'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MapScreen(
                        initialPosition: LatLng(lat, lng),
                        highlightedLugarId: lugar.id,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
