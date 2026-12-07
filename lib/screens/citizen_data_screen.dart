import 'package:flutter/material.dart';
import '../announcement_store.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import '../wilayah_service.dart';
import 'home_shell.dart';

class CitizenDataScreen extends StatefulWidget {
  const CitizenDataScreen({super.key});

  @override
  State<CitizenDataScreen> createState() => _CitizenDataScreenState();
}

class _CitizenDataScreenState extends State<CitizenDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _wilayah = WilayahService.instance;
  bool _ready = false;
  String? _prov, _kab, _kec, _desa;
  bool _loadingProv = false;
  String? _areaError;

  @override
  void initState() {
    super.initState();
    _wilayah.loadProvinces().then((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  void _submit() {
    final formOk = _formKey.currentState!.validate();
    final areaOk = _prov != null && _kab != null && _kec != null && _desa != null;
    setState(() => _areaError = areaOk ? null : 'Pilih provinsi, kabupaten/kota, kecamatan, dan desa/kelurahan');
    if (!formOk || !areaOk) return;
    AnnouncementStore.instance.citizenArea = '$_desa $_kec $_kab $_prov';
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => HomeShell(role: UserRole.citizen, userName: _name.text.trim())),
      (route) => false,
    );
  }

  Widget _pick({
    required String label,
    required IconData icon,
    required String hint,
    required List<String> items,
    required String? value,
    required bool enabled,
    required ValueChanged<String> onSelected,
    required Key menuKey,
  }) =>
      FieldLabel(
        label,
        field: LayoutBuilder(
          builder: (_, c) => DropdownMenu<String>(
            key: menuKey,
            width: c.maxWidth,
            enabled: enabled,
            enableFilter: true,
            requestFocusOnTap: true,
            menuHeight: 260,
            initialSelection: value,
            hintText: hint,
            leadingIcon: Icon(icon, size: 18, color: const Color(0xFF84909A)),
            textStyle: const TextStyle(fontSize: 13),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFFFBFCFC),
              hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFA4ADB5)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: Color(0xFFDCE1E5))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: Color(0xFFDCE1E5))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: AppColors.red)),
            ),
            dropdownMenuEntries: [for (final i in items) DropdownMenuEntry(value: i, label: i)],
            onSelected: (v) {
              if (v != null) onSelected(v);
            },
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, Color(0xFFFFF4F0)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrandHeader(compact: true),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const BackLink(),
                            const Text('Data Warga', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            const Text('Data ini digunakan untuk menyesuaikan peringatan di sekitar Anda',
                                style: TextStyle(fontSize: 10, color: AppColors.muted)),
                            const SizedBox(height: 16),
                            FieldLabel(
                              'Nama lengkap',
                              field: TextFormField(
                                controller: _name,
                                validator: _required,
                                textCapitalization: TextCapitalization.words,
                                style: const TextStyle(fontSize: 13),
                                decoration: fieldDecoration('Masukkan nama lengkap', icon: Icons.person_outline),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (!_ready)
                              const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: CircularProgressIndicator()))
                            else ...[
                              _pick(
                                label: 'Provinsi',
                                icon: Icons.public,
                                hint: 'Pilih provinsi',
                                items: _wilayah.provinsi,
                                value: _prov,
                                enabled: true,
                                menuKey: const ValueKey('prov'),
                                onSelected: (v) async {
                                  setState(() {
                                    _prov = v;
                                    _kab = null;
                                    _kec = null;
                                    _desa = null;
                                    _loadingProv = true;
                                  });
                                  await _wilayah.selectProvince(v);
                                  if (mounted) setState(() => _loadingProv = false);
                                },
                              ),
                              if (_loadingProv) const Padding(padding: EdgeInsets.only(top: 6), child: LinearProgressIndicator()),
                              const SizedBox(height: 12),
                              _pick(
                                label: 'Kabupaten / kota',
                                icon: Icons.location_city_outlined,
                                hint: _prov == null ? 'Pilih provinsi dulu' : 'Pilih kabupaten / kota',
                                items: (_prov == null || _loadingProv) ? const [] : _wilayah.kabupaten,
                                value: _kab,
                                enabled: _prov != null && !_loadingProv,
                                menuKey: ValueKey('kab-$_prov-$_loadingProv'),
                                onSelected: (v) => setState(() {
                                  _kab = v;
                                  _kec = null;
                                  _desa = null;
                                }),
                              ),
                              const SizedBox(height: 12),
                              _pick(
                                label: 'Kecamatan',
                                icon: Icons.map_outlined,
                                hint: _kab == null ? 'Pilih kabupaten dulu' : 'Pilih kecamatan',
                                items: _kab == null ? const [] : _wilayah.kecamatan(_kab!),
                                value: _kec,
                                enabled: _kab != null,
                                menuKey: ValueKey('kec-$_kab'),
                                onSelected: (v) => setState(() {
                                  _kec = v;
                                  _desa = null;
                                }),
                              ),
                              const SizedBox(height: 12),
                              _pick(
                                label: 'Desa / kelurahan',
                                icon: Icons.home_work_outlined,
                                hint: _kec == null ? 'Pilih kecamatan dulu' : 'Pilih desa / kelurahan',
                                items: (_kab == null || _kec == null) ? const [] : _wilayah.desa(_kab!, _kec!),
                                value: _desa,
                                enabled: _kec != null,
                                menuKey: ValueKey('desa-$_kab-$_kec'),
                                onSelected: (v) => setState(() => _desa = v),
                              ),
                            ],
                            if (_areaError != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(_areaError!, style: const TextStyle(fontSize: 11, color: AppColors.red)),
                              ),
                            const SizedBox(height: 16),
                            PrimaryButton(label: 'Lanjutkan', onPressed: _submit),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
