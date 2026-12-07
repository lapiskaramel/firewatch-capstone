import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class Provinsi {
  const Provinsi(this.id, this.name);
  final String id, name;
}

/// Data wilayah Indonesia: provinsi -> kabupaten/kota -> kecamatan -> desa/kelurahan.
/// Sumber: emsifa/api-wilayah-indonesia (data wilayah administrasi Kemendagri).
/// Daftar provinsi dimuat sekali; data satu provinsi dimuat saat dipilih (lalu di-cache).
class WilayahService {
  WilayahService._();
  static final instance = WilayahService._();

  List<Provinsi> _provinsi = [];
  final Map<String, Map<String, Map<String, List<String>>>> _cache = {};
  Map<String, Map<String, List<String>>> _current = {};

  Future<void> loadProvinces() async {
    if (_provinsi.isNotEmpty) return;
    final raw = jsonDecode(await rootBundle.loadString('assets/wilayah/_provinces.json')) as List;
    _provinsi = [for (final p in raw) Provinsi(p['id'] as String, p['name'] as String)];
  }

  List<String> get provinsi => [for (final p in _provinsi) p.name]..sort();

  Future<void> selectProvince(String name) async {
    final id = _provinsi.firstWhere((p) => p.name == name).id;
    _current = _cache[id] ??= await _read(id);
  }

  Future<Map<String, Map<String, List<String>>>> _read(String id) async {
    final raw = jsonDecode(await rootBundle.loadString('assets/wilayah/wilayah_$id.json')) as Map<String, dynamic>;
    return raw.map((kab, kecs) => MapEntry(
          kab,
          (kecs as Map<String, dynamic>).map((kec, desa) => MapEntry(kec, (desa as List).cast<String>())),
        ));
  }

  List<String> get kabupaten => _current.keys.toList()..sort();
  List<String> kecamatan(String kab) => _current[kab]?.keys.toList() ?? [];
  List<String> desa(String kab, String kec) => _current[kab]?[kec] ?? [];
}
