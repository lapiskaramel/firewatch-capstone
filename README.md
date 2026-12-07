# FireWatch 🔥🌲

**Sistem Deteksi dan Peringatan Dini Kebakaran Hutan Menggunakan Sensor Suhu, Asap, dan Api**

FireWatch adalah proyek *Capstone Project* (Teknik Komputer, Universitas Teknologi Yogyakarta) yang mengintegrasikan perangkat IoT berbasis ESP32, layanan Firebase, dan aplikasi mobile Flutter untuk pemantauan, deteksi dini, serta penanganan kebakaran hutan secara *real-time*[cite: 38, 49, 81].

## ✨ Fitur Utama

- **Pemantauan Sensor *Real-Time* (IoT):** Memantau suhu, kepekatan asap, deteksi api, status pompa penyiraman otomatis, kekuatan sinyal (RSSI), dan koordinat GPS dari node sensor (`FW-001`) melalui Firebase Realtime Database[cite: 38, 49].
- **Logika Evaluasi Bertingkat:** Membedakan status **Aman**, **Waspada**, dan **Bahaya** serta mendukung kontrol jarak jauh (uji alarm dan nyalakan/matikan pompa manual) oleh petugas pemadam[cite: 38, 49].
- **Aplikasi Multi-Peran (Flutter):**
  - **Warga:** Melihat kondisi kebakaran & kualitas udara sekitar, menerima pengumuman resmi wilayah, membaca saran keselamatan, serta mengirim laporan kejadian[cite: 47, 49].
  - **Pemadam Kebakaran:** Melihat daftar prioritas kebakaran berdasarkan luas api terbesar, detail sensor, kontrol pompa/alarm, serta navigasi rute tercepat ke titik api[cite: 42, 47, 49, 51].
  - **Pemerintah Daerah:** Memantau ringkasan wilayah, peta sebaran, dan mengirim pengumuman resmi ke warga berdasarkan wilayah[cite: 44, 47].
- **Peta & Navigasi:** Visualisasi peta satelit/OpenStreetMap, pengukuran luas area manual, serta navigasi rute menggunakan OSRM dan Google Maps[cite: 39, 42].

## 🛠️ Teknologi yang Digunakan

- **Mobile App:** Flutter (Dart), `flutter_map`, `geolocator`, `latlong2`[cite: 39, 42]
- **Backend & Database:** Firebase Authentication, Cloud Firestore, Firebase Realtime Database (`asia-southeast1`)[cite: 37, 38]
- **Hardware / IoT:** ESP32, Sensor Suhu, Sensor Asap, Sensor Api, Modul GPS, Relay Pompa Air, & Buzzer[cite: 38, 49, 81]

## 🚀 Cara Menjalankan Proyek (Flutter)

1. Pastikan Flutter SDK sudah terpasang.
2. *Clone* repository ini:
   ```bash
   git clone [https://github.com/USERNAME_KAMU/firewatch-capstone.git](https://github.com/USERNAME_KAMU/firewatch-capstone.git)
   cd firewatch-capstone
