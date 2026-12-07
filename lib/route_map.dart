import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'fire_map.dart';
import 'theme.dart';

class RouteStep {
  const RouteStep(this.text, this.meters);
  final String text;
  final double meters;
}

class RouteResult {
  const RouteResult(this.points, this.distanceM, this.durationS, this.steps);
  final List<LatLng> points;
  final double distanceM, durationS;
  final List<RouteStep> steps;
}

String _dir(String? m) {
  switch (m) {
    case 'left':
      return 'kiri';
    case 'right':
      return 'kanan';
    case 'slight left':
      return 'serong kiri';
    case 'slight right':
      return 'serong kanan';
    case 'sharp left':
      return 'tajam ke kiri';
    case 'sharp right':
      return 'tajam ke kanan';
    default:
      return 'lurus';
  }
}

String _stepText(Map<String, dynamic> s) {
  final m = s['maneuver'] as Map<String, dynamic>;
  final type = m['type'] as String;
  final mod = m['modifier'] as String?;
  final name = (s['name'] as String?) ?? '';
  final road = name.isEmpty ? '' : ' ke $name';
  if (mod == 'uturn') return 'Putar balik$road';
  switch (type) {
    case 'depart':
      return 'Mulai berkendara${name.isEmpty ? '' : ' di $name'}';
    case 'arrive':
      return 'Tiba di tujuan';
    case 'turn':
      return 'Belok ${_dir(mod)}$road';
    case 'end of road':
      return 'Di ujung jalan belok ${_dir(mod)}$road';
    case 'fork':
      return 'Ambil percabangan ${_dir(mod)}';
    case 'merge':
      return 'Bergabung ke jalan ${_dir(mod)}';
    case 'roundabout':
    case 'rotary':
      return 'Masuk bundaran$road';
    default:
      return 'Lanjut ${_dir(mod)}$road';
  }
}

/// Rute dari OSRM (server demo gratis, tanpa API key, hanya untuk pemakaian ringan).
Future<RouteResult> fetchRoute(LatLng from, LatLng to) async {
  final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/${from.longitude},${from.latitude};${to.longitude},${to.latitude}?overview=full&geometries=geojson&steps=true');
  final res = await http.get(url).timeout(const Duration(seconds: 20));
  if (res.statusCode != 200) throw 'Server rute tidak merespons (${res.statusCode})';
  final data = jsonDecode(res.body) as Map<String, dynamic>;
  final routes = data['routes'] as List? ?? [];
  if (data['code'] != 'Ok' || routes.isEmpty) throw 'Rute tidak ditemukan dari lokasi Anda ke titik api';
  final r = routes.first as Map<String, dynamic>;
  final coords = (r['geometry']['coordinates'] as List)
      .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
      .toList();
  final steps = <RouteStep>[
    for (final leg in r['legs'] as List)
      for (final s in leg['steps'] as List)
        RouteStep(_stepText(s as Map<String, dynamic>), (s['distance'] as num).toDouble()),
  ];
  return RouteResult(coords, (r['distance'] as num).toDouble(), (r['duration'] as num).toDouble(), steps);
}

String fmtDist(double m) => m >= 1000 ? '${(m / 1000).toStringAsFixed(1).replaceAll('.', ',')} km' : '${m.round()} m';
String fmtDur(double s) {
  final min = (s / 60).round();
  return min >= 60 ? '${min ~/ 60} j ${min % 60} mnt' : '$min menit';
}

class RouteMapScreen extends StatefulWidget {
  const RouteMapScreen({super.key, this.destination = fireCenter, this.name = 'Hutan Lindung Bukit Barisan'});
  final LatLng destination;
  final String name;
  @override
  State<RouteMapScreen> createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  final _map = MapController();
  StreamSubscription<Position>? _sub;
  RouteResult? route;
  LatLng? user;
  String? error;
  bool loading = true;
  bool satellite = true;
  bool follow = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _map.dispose();
    super.dispose();
  }

  Future<Position> _locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw 'GPS mati. Aktifkan lokasi di HP Anda.';
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      throw 'Izin lokasi ditolak. Izinkan lokasi untuk FireWatch di pengaturan HP.';
    }
    return Geolocator.getCurrentPosition();
  }

  Future<void> _start() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final pos = await _locate();
      final here = LatLng(pos.latitude, pos.longitude);
      final r = await fetchRoute(here, widget.destination);
      if (!mounted) return;
      setState(() {
        user = here;
        route = r;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _map.fitCamera(CameraFit.bounds(
          bounds: LatLngBounds.fromPoints([...r.points, widget.destination]),
          padding: const EdgeInsets.fromLTRB(40, 80, 40, 40),
        ));
      });
      _listen();
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _listen() {
    _sub?.cancel();
    _sub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10),
    ).listen((p) {
      final ll = LatLng(p.latitude, p.longitude);
      setState(() => user = ll);
      if (follow) _map.move(ll, _map.camera.zoom);
    });
  }

  Future<void> _openGoogleMaps() async {
    final d = widget.destination;
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${d.latitude},${d.longitude}&travelmode=driving');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak bisa membuka Google Maps')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = route;
    return Scaffold(
      appBar: AppBar(title: const Text('Navigasi ke Lokasi', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
      body: Column(children: [
        Expanded(
          child: Stack(children: [
            FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: widget.destination,
                initialZoom: 14,
                onPositionChanged: (_, byGesture) {
                  if (byGesture && follow) setState(() => follow = false);
                },
              ),
              children: [
                fwTiles(satellite),
                if (r != null)
                  PolylineLayer(polylines: [
                    Polyline(points: r.points, strokeWidth: 6, color: AppColors.blue, borderStrokeWidth: 2, borderColor: Colors.white),
                  ]),
                MarkerLayer(markers: [
                  Marker(
                    point: widget.destination,
                    width: 38,
                    height: 38,
                    child: Container(
                      decoration: BoxDecoration(color: AppColors.red, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                      child: const Icon(Icons.local_fire_department, color: Colors.white, size: 19),
                    ),
                  ),
                  if (user != null)
                    Marker(
                      point: user!,
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(color: AppColors.blue, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), boxShadow: const [BoxShadow(color: Color(0x552C78D4), blurRadius: 8, spreadRadius: 4)]),
                      ),
                    ),
                ]),
              ],
            ),
            Positioned(
              left: 10,
              top: 10,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(backgroundColor: Colors.white),
                segments: const [ButtonSegment(value: true, label: Text('Satelit')), ButtonSegment(value: false, label: Text('Peta'))],
                selected: {satellite},
                onSelectionChanged: (s) => setState(() => satellite = s.first),
              ),
            ),
            Positioned(
              right: 10,
              top: 10,
              child: FloatingActionButton.small(
                heroTag: 'center',
                backgroundColor: follow ? AppColors.blue : Colors.white,
                foregroundColor: follow ? Colors.white : AppColors.ink,
                onPressed: user == null
                    ? null
                    : () {
                        setState(() => follow = true);
                        _map.move(user!, 17);
                      },
                child: const Icon(Icons.my_location),
              ),
            ),
            Positioned(
              right: 6,
              bottom: 4,
              child: IgnorePointer(
                child: Text(satellite ? 'Esri, Maxar, Earthstar Geographics • Rute: OSRM/OpenStreetMap' : '© OpenStreetMap contributors',
                    style: TextStyle(fontSize: 8, color: satellite ? Colors.white : AppColors.ink)),
              ),
            ),
          ]),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              if (loading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 6),
                const Text('Mencari posisi dan rute...', style: TextStyle(fontSize: 12, color: AppColors.muted)),
              ] else if (error != null)
                Text(error!, style: const TextStyle(fontSize: 12, color: AppColors.red))
              else if (r != null) ...[
                Row(children: [
                  Text(fmtDur(r.durationS), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.blue)),
                  const SizedBox(width: 10),
                  Text(fmtDist(r.distanceM), style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                  const Spacer(),
                  const Text('Rute tercepat', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                ]),
                const SizedBox(height: 6),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    itemCount: r.steps.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        const Icon(Icons.turn_right, size: 16, color: AppColors.muted),
                        const SizedBox(width: 8),
                        Expanded(child: Text(r.steps[i].text, style: const TextStyle(fontSize: 12))),
                        Text(fmtDist(r.steps[i].meters), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                      ]),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: loading ? null : _start, child: Text(error != null ? 'Coba lagi' : 'Hitung ulang'))),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.red),
                    onPressed: _openGoogleMaps,
                    icon: const Icon(Icons.navigation, size: 18),
                    label: const Text('Navigasi di Google Maps'),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}
