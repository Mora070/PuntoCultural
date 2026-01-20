import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:location/location.dart';
import 'lugar_detail_screen.dart';

class MapScreen extends StatefulWidget {
  final LatLng? initialPosition;
  final String? highlightedLugarId;

  const MapScreen({super.key, this.initialPosition, this.highlightedLugarId});

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController mapController;
  final LatLng _defaultCenter = const LatLng(5.535, -73.367); // Centro de Tunja
  final Set<Marker> _markers = {};
  LatLng? _userLocation;
  final Location _location = Location();

  @override
  void initState() {
    super.initState();
    _checkLocationPermissionAndFetch();
  }

  Future<void> _checkLocationPermissionAndFetch() async {
    var status = await Permission.location.status;
    if (!status.isGranted) {
      status = await Permission.location.request();
    }

    if (status.isGranted) {
      final currentLocation = await _location.getLocation();
      setState(() {
        _userLocation = LatLng(
          currentLocation.latitude!,
          currentLocation.longitude!,
        );
      });
    }
  }

  void _centerMapOnUser() {
    if (_userLocation != null) {
      mapController.animateCamera(
        CameraUpdate.newLatLngZoom(_userLocation!, 16),
      );
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;

    if (widget.initialPosition != null) {
      mapController.animateCamera(
        CameraUpdate.newLatLngZoom(widget.initialPosition!, 16.0),
      );
    } else if (_userLocation != null) {
      _centerMapOnUser();
    }
  }

  void _showLugarBottomSheet({required DocumentSnapshot lugar}) {
    final nombre = lugar['nombre'] ?? 'Sin nombre';
    final descripcion = lugar['descripcion'] ?? '';
    final imagenUrl = lugar['imagen_url'] ?? '';

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: 340,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nombre,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              imagenUrl.isNotEmpty
                  ? Image.network(
                      imagenUrl,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 150,
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: const Center(child: Text("Sin imagen")),
                    ),
              const SizedBox(height: 8),
              Text(descripcion, maxLines: 2, overflow: TextOverflow.ellipsis),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.info),
                  label: const Text("Ver más detalles"),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LugarDetailScreen(lugar: lugar),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('lugares')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text("Error al cargar los puntos"));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final lugares = snapshot.data!.docs;
              _markers.clear();

              for (var lugar in lugares) {
                final id = lugar.id;
                final lat = lugar['latitud'];
                final lng = lugar['longitud'];

                if (lat != null && lng != null) {
                  _markers.add(
                    Marker(
                      markerId: MarkerId(id),
                      position: LatLng(lat, lng),
                      icon: id == widget.highlightedLugarId
                          ? BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueBlue,
                            )
                          : BitmapDescriptor.defaultMarker,
                      onTap: () => _showLugarBottomSheet(lugar: lugar),
                    ),
                  );
                }
              }

              if (_userLocation != null) {
                _markers.add(
                  Marker(
                    markerId: const MarkerId('user'),
                    position: _userLocation!,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueAzure,
                    ),
                    infoWindow: const InfoWindow(title: 'Tu ubicación'),
                  ),
                );
              }

              return GoogleMap(
                onMapCreated: _onMapCreated,
                initialCameraPosition: CameraPosition(
                  target:
                      widget.initialPosition ?? _userLocation ?? _defaultCenter,
                  zoom: 14.0,
                ),
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                markers: _markers,
              );
            },
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              onPressed: _centerMapOnUser,
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }
}
