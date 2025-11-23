// lib/pages/home_pages.dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Position? _pos;
  bool _loading = false;
  bool highAccuracy = true;

  final MapController _mapCtrl = MapController();

  // Daftar event kampus
  final List<Map<String, dynamic>> events = [
    {"title": "Seminar AI", "lat": -7.4246, "lng": 109.2332},
    {"title": "Job Fair Kampus", "lat": -7.4261, "lng": 109.2315},
    {"title": "Expo UKM", "lat": -7.4229, "lng": 109.2350},
    {"title": "Workshop Flutter", "lat": -7.4255, "lng": 109.2368},
    {"title": "Lomba Desain UI", "lat": -7.4271, "lng": 109.2341},
  ];

  Future<void> getCurrent() async {
    setState(() => _loading = true);

    final perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      setState(() => _loading = false);
      return;
    }

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy:
          highAccuracy ? LocationAccuracy.high : LocationAccuracy.low,
    );

    setState(() {
      _pos = pos;
      _loading = false;
    });

    // Pindahkan map ke lokasi user
    _mapCtrl.move(LatLng(pos.latitude, pos.longitude), 17);
  }

  double distanceM(Position me, Map<String, dynamic> ev) {
    final double evLat = ev['lat'] as double;
    final double evLng = ev['lng'] as double;

    return Geolocator.distanceBetween(me.latitude, me.longitude, evLat, evLng);
  }

  @override
  Widget build(BuildContext context) {
    final List<Marker> markers = [];

    // Tambah marker event
    for (var e in events) {
      final double evLat = e['lat'] as double;
      final double evLng = e['lng'] as double;

      markers.add(
        Marker(
          point: LatLng(evLat, evLng),
          width: 36,
          height: 36,
          child: const Icon(Icons.location_on, color: Colors.blue, size: 34),
        ),
      );
    }

    // Tambah marker user jika sudah ada posisi
    if (_pos != null) {
      markers.insert(
        0,
        Marker(
          point: LatLng(_pos!.latitude, _pos!.longitude),
          width: 40,
          height: 40,
          child: const Icon(
            Icons.person_pin_circle,
            color: Colors.red,
            size: 40,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        title: const Text("Event Kampus Locator"),
      ),
      body: Column(
        children: [
          // MAP
          Container(
            height: 260,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.grey.shade200,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 8,
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: FlutterMap(
                mapController: _mapCtrl,
                options: MapOptions(
                  initialCenter: _pos != null
                      ? LatLng(_pos!.latitude, _pos!.longitude)
                      : const LatLng(-7.4246, 109.2332),
                  initialZoom: 15,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'event_kampus_locator',
                  ),
                  MarkerLayer(
                    markers: markers,
                  ),
                ],
              ),
            ),
          ),

          // TOGGLE AKURASI
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text("Akurasi Lokasi", style: TextStyle(fontSize: 16)),
                const Spacer(),
                Switch(
                  value: highAccuracy,
                  activeColor: Colors.blue,
                  onChanged: (v) => setState(() => highAccuracy = v),
                ),
                Text(
                  highAccuracy ? "High" : "Low",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: highAccuracy ? Colors.blue : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          // BUTTON GET LOCATION
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _loading ? null : getCurrent,
              icon: const Icon(Icons.my_location),
              label: Text(_loading ? "Memproses..." : "Dapatkan Lokasi Saya"),
            ),
          ),

          const SizedBox(height: 10),

          // LIST EVENT
          Expanded(
            child: _pos == null
                ? const Center(
                    child: Text("Tekan tombol untuk mendapatkan lokasi."),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final e = events[index];
                      final double d = distanceM(_pos!, e);

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        elevation: 2,
                        child: ListTile(
                          leading: const Icon(Icons.event, color: Colors.blue),
                          title: Text(e['title'] as String),
                          subtitle: Text(
                            "${d.toStringAsFixed(0)} meter dari lokasi Anda",
                          ),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
