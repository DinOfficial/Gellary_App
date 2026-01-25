import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GoogleMapWidget extends StatefulWidget {
  const GoogleMapWidget({super.key});

  @override
  State<GoogleMapWidget> createState() => _GoogleMapWidgetState();
}

class _GoogleMapWidgetState extends State<GoogleMapWidget> {
  final List<Position> _positions = [];

  StreamSubscription<Position>? _positionStream;
  Position? _currentPosition;
  GoogleMapController? _mapController;
  BitmapDescriptor? _walkingIcon;

  Future<void> _loadWalkingIcon() async {
    _walkingIcon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/images/walk.png',
    );
  }

  @override
  void initState() {
    super.initState();
    _determinePosition();
    _loadWalkingIcon();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Google Map')),
      body: _currentPosition == null
          ? Center(child: CircularProgressIndicator())
          : GoogleMap(
              onMapCreated: (controller) {
                _mapController = controller;
              },
              initialCameraPosition: CameraPosition(
                target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                zoom: 16,
              ),
              mapType: MapType.normal,
              markers: <Marker>{
                if (_positions.isNotEmpty)
                  Marker(
                    markerId: MarkerId('start'),
                    position: LatLng(_positions.first.latitude, _positions.first.longitude),
                    infoWindow: InfoWindow(title: 'start', snippet: 'My start Location'),
                  ),
                if (_positions.length > 1)
                  Marker(
                    markerId: const MarkerId('previous'),
                    position: LatLng(
                      _positions[_positions.length - 2].latitude,
                      _positions[_positions.length - 2].longitude,
                    ),
                  ),

                Marker(
                  markerId: MarkerId('current'),
                  position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                  infoWindow: const InfoWindow(title: 'You are walking'),
                  icon: _walkingIcon ?? BitmapDescriptor.defaultMarker,
                  rotation: _currentPosition!.heading,
                  flat: true,
                  anchor: const Offset(0.5, 0.5),
                ),
              },
              polylines: <Polyline>{
                if (_positions.length > 1)
                  Polyline(
                    polylineId: PolylineId('route1'),
                    points: _positions
                        .map((position) => LatLng(position.latitude, position.longitude))
                        .toList(),
                    color: Colors.red,
                    width: 5,
                    endCap: Cap.roundCap,
                    startCap: Cap.roundCap,
                  ),
              },
            ),
    );
  }

  Future<void> _determinePosition() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (!_isLocationPermissionGranted(permission)) {
      permission = await Geolocator.requestPermission();
      if (!_isLocationPermissionGranted(permission)) return;
    }

    if (!await Geolocator.isLocationServiceEnabled()) {
      await Geolocator.openLocationSettings();
      return;
    }

    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10,
          ),
        ).listen((position) {
          _mapController?.animateCamera(
            CameraUpdate.newLatLng(LatLng(position.latitude, position.longitude)),
          );
          if (_positions.isEmpty ||
              Geolocator.distanceBetween(
                    _positions.last.latitude,
                    _positions.last.longitude,
                    position.latitude,
                    position.longitude,
                  ) >
                  3) {
            setState(() {
              _currentPosition = position;
              _positions.add(position);
            });
          }
        });
  }

  bool _isLocationPermissionGranted(LocationPermission permission) {
    return permission == LocationPermission.always || permission == LocationPermission.whileInUse;
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }
}
