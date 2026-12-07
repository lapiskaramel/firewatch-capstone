import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'models.dart';
import 'theme.dart';

/// Lokasi contoh: Hutan Lindung Bukit Barisan.
const fireCenter = LatLng(-5.44782, 104.32891);

/// Poligon api contoh (±2.450 m²). Nanti diganti data dari sensor/Firebase.
const demoFire = [
  LatLng(-5.44760, 104.32868),
  LatLng(-5.44760, 104.32913),
  LatLng(-5.44804, 104.32913),
  LatLng(-5.44804, 104.32868),
];

const _esri = 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
const _osm = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Luas poligon dalam m². Koordinat diproyeksikan ke meter lokal lalu dihitung
/// dengan rumus shoelace. Cukup akurat untuk area kecil (ratusan meter).
double polygonAreaM2(List<LatLng> pts) {
  if (pts.length < 3) return 0;
  final lat0 = pts.map((p) => p.latitude).reduce((a, b) => a + b) / pts.length;
  final mLat = 111320.0;
  final mLng = 111320.0 * math.cos(lat0 * math.pi / 180);
  final xy = [
    for (final p in pts)
      Offset((p.longitude - pts.first.longitude) * mLng, (p.latitude - pts.first.latitude) * mLat),
  ];
  var sum = 0.0;
  for (var i = 0; i < xy.length; i++) {
    final a = xy[i], b = xy[(i + 1) % xy.length];
    sum += a.dx * b.dy - b.dx * a.dy;
  }
  return sum.abs() / 2;
}

TileLayer fwTiles(bool satellite) => TileLayer(
      urlTemplate: satellite ? _esri : _osm,
      userAgentPackageName: 'com.example.firewatch',
      maxNativeZoom: satellite ? 18 : 19,
      maxZoom: 20,
    );

Polygon _firePolygon() => Polygon(
      points: demoFire,
      color: const Color(0x44E62F22),
      borderColor: AppColors.red,
      borderStrokeWidth: 3,
    );

Marker _fireMarker() => Marker(
      point: fireCenter,
      width: 36,
      height: 36,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.red,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: const Icon(Icons.local_fire_department, color: Colors.white, size: 18),
      ),
    );

/// Pratinjau peta satelit (tidak bisa digeser, supaya tidak bentrok dengan scroll).
/// Ketuk untuk membuka layar penuh.
class FireMap extends StatelessWidget {
  const FireMap({super.key, this.height = 220, this.onTap});
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
        child: Stack(children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: fireCenter,
              initialZoom: 18,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
              onTap: (_, _) => onTap?.call(),
            ),
            children: [
              fwTiles(true),
              PolygonLayer(polygons: [_firePolygon()]),
              MarkerLayer(markers: [_fireMarker()]),
            ],
          ),
          const Positioned(
            left: 10,
            top: 10,
            child: IgnorePointer(
              child: _Pill('Satelit • ketuk untuk hitung luas'),
            ),
          ),
          const Positioned(
            right: 6,
            bottom: 4,
            child: IgnorePointer(child: Text('Esri, Maxar, Earthstar Geographics', style: TextStyle(fontSize: 8, color: Colors.white))),
          ),
        ]),
      );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(color: const Color(0xCC17212B), borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
      );
}

/// Layar penuh: satelit/peta + hitung luas manual.
class FireMapScreen extends StatefulWidget {
  const FireMapScreen({super.key});
  @override
  State<FireMapScreen> createState() => _FireMapScreenState();
}

class _FireMapScreenState extends State<FireMapScreen> {
  bool satellite = true;
  bool measuring = false;
  final pts = <LatLng>[];
  static const systemArea = 2450;

  @override
  Widget build(BuildContext context) {
    final area = polygonAreaM2(pts);
    final diff = area == 0 ? null : (area - systemArea) / systemArea * 100;
    return Scaffold(
      appBar: AppBar(title: const Text('Peta & Hitung Luas', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
      body: Column(children: [
        Expanded(
          child: Stack(children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: fireCenter,
                initialZoom: 18,
                onTap: (_, p) {
                  if (measuring) setState(() => pts.add(p));
                },
              ),
              children: [
                fwTiles(satellite),
                PolygonLayer(polygons: [
                  _firePolygon(),
                  if (pts.length >= 3)
                    Polygon(points: pts, color: const Color(0x55F4B72A), borderColor: AppColors.yellow, borderStrokeWidth: 3),
                ]),
                if (pts.length == 2) PolylineLayer(polylines: [Polyline(points: pts, strokeWidth: 3, color: AppColors.yellow)]),
                MarkerLayer(markers: [
                  _fireMarker(),
                  for (final p in pts)
                    Marker(
                      point: p,
                      width: 16,
                      height: 16,
                      child: Container(
                        decoration: BoxDecoration(color: AppColors.yellow, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      ),
                    ),
                ]),
              ],
            ),
            Positioned(
              right: 6,
              bottom: 4,
              child: IgnorePointer(
                child: Text(
                  satellite ? 'Esri, Maxar, Earthstar Geographics' : '© OpenStreetMap contributors',
                  style: TextStyle(fontSize: 9, color: satellite ? Colors.white : AppColors.ink),
                ),
              ),
            ),
            if (measuring)
              const Positioned(left: 10, top: 10, child: IgnorePointer(child: _Pill('Ketuk ≥ 3 titik di sekeliling area terbakar'))),
          ]),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: _Stat('Luas hitungan Anda', pts.length >= 3 ? '${formatArea(area.round())} m²' : '—')),
                const SizedBox(width: 8),
                const Expanded(child: _Stat('Luas dari sistem', '2.450 m²')),
              ]),
              if (diff != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('Selisih ${diff.abs().toStringAsFixed(1)}% ${diff >= 0 ? 'lebih besar' : 'lebih kecil'} dari data sistem',
                      style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ),
              const SizedBox(height: 10),
              Row(children: [
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: true, label: Text('Satelit')),
                    ButtonSegment(value: false, label: Text('Peta')),
                  ],
                  selected: {satellite},
                  onSelectionChanged: (s) => setState(() => satellite = s.first),
                ),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: measuring ? AppColors.yellow : AppColors.red, foregroundColor: measuring ? AppColors.ink : Colors.white),
                  onPressed: () => setState(() => measuring = !measuring),
                  icon: Icon(measuring ? Icons.check : Icons.straighten, size: 18),
                  label: Text(measuring ? 'Selesai' : 'Hitung luas'),
                ),
                IconButton(onPressed: pts.isEmpty ? null : () => setState(pts.removeLast), icon: const Icon(Icons.undo)),
                IconButton(onPressed: pts.isEmpty ? null : () => setState(pts.clear), icon: const Icon(Icons.delete_outline)),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        ]),
      );
}
