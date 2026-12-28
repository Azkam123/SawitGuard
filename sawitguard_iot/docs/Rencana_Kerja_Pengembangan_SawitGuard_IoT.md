# RENCANA KERJA PENGEMBANGAN APLIKASI SAWITGUARD IOT
## Sistem Deteksi Intrusi Perkebunan Kelapa Sawit Berbasis Fusi Sensor, Komunikasi LoRa, dan Ekosistem Flutter-Firebase

---

## DAFTAR ISI
1. [Ringkasan Eksekutif & Analisis Sintesis Dokumen](#1-ringkasan-eksekutif--analisis-sintesis-dokumen)
   - 1.1 Latar Belakang Masalah & Urgensi Lapangan
   - 1.2 Analisis Kesenjangan Riset (*Research Gap Matrix*)
   - 1.3 Penegasan Nilai Keilmuan S1 Teknik Informatika
2. [Arsitektur Sistem & Spesifikasi Teknis End-to-End](#2-arsitektur-sistem--spesifikasi-teknis-end-to-end)
   - 2.1 Alur Transmisi Data (*End-to-End Data Pipeline*)
   - 2.2 Desain Skema Basis Data (*Firebase Realtime Database*)
   - 2.3 Arsitektur Perangkat Lunak Mobile (*Clean Architecture / MVVM*)
3. [Rencana Kerja Pengembangan Aplikasi (Work Breakdown Structure)](#3-rencana-kerja-pengembangan-aplikasi-work-breakdown-structure)
   - 3.1 Fase 1: Inisiasi Proyek, Desain UI/UX & Fondasi Sistem
   - 3.2 Fase 2: Konfigurasi Backend Awan & Layanan Notifikasi (Firebase)
   - 3.3 Fase 3: Pengembangan Data Layer, Model & Service Integrasi
   - 3.4 Fase 4: Pengembangan Antarmuka & Layar Aplikasi (UI Presentation)
   - 3.5 Fase 5: Implementasi Mekanisme Alarm Kritis & FCM Latar Belakang
   - 3.6 Fase 6: Pengujian Integrasi End-to-End & Simulasi Lapangan
   - 3.7 Fase 7: Pengujian Akademis, Validasi Metrik & Kesiapan Sidang Skripsi
4. [Jadwal Pelaksanaan Proyek (Timeline & Matriks Sprint)](#4-jadwal-pelaksanaan-proyek-timeline--matriks-sprint)
5. [Manajemen Risiko Teknis & Strategi Mitigasi](#5-manajemen-risiko-teknis--strategi-mitigasi)
6. [Daftar Periksa Kesiapan Demonstrasi Sidang Skripsi](#6-daftar-periksa-kesiapan-demonstrasi-sidang-skripsi)

---

## 1. Ringkasan Eksekutif & Analisis Sintesis Dokumen

Berdasarkan telaah mendalam terhadap dua dokumen acuan:
1. **Laporan Analisis Kesenjangan (Research Gap) Proposal Skripsi IoT Sawit**
2. **Blueprint Arsitektur Aplikasi Mobile (Flutter & Firebase)**

Dokumen ini menyusun rencana kerja komprehensif untuk merealisasikan sistem **SawitGuard IoT**.

### 1.1 Latar Belakang Masalah & Urgensi Lapangan
* **Konteks Kriminalitas Lapangan:** Pencurian Tandan Buah Segar (TBS) oleh sindikat *"Ninja Sawit"* di wilayah terpencil Sumatera Selatan (khususnya Banyuasin dan Musi Banyuasin) telah bergeser menjadi kejahatan terorganisir bersenjata api rakitan dan senjata tajam, yang membahayakan nyawa penjaga kebun.
* **Kendala Wilayah Ekstrem (*Blank Spot*):** Mayoritas perkebunan tidak memiliki aliran listrik PLN dan tidak terjangkau sinyal telekomunikasi seluler (GSM/4G/Wi-Fi). 
* **Kegagalan Solusi Konvensional:** 
  - Kamera (CCTV/ESP32-CAM) gagal karena kebutuhan daya masif, buta di malam hari tanpa iluminasi mahal, dan ukuran data citra (Megabytes) mustahil dikirim lewat jaringan radio berdaya rendah.
  - Sensor PIR tunggal rentan terhadap alarm palsu akibat fluktuasi cuaca tropis (hujan, terik matahari, angin panas).
  - Sensor Radar Microwave tunggal rentan terpicu oleh dahan sawit yang bergerak atau hewan liar.

### 1.2 Analisis Kesenjangan Riset (*Research Gap Matrix*)

| Dimensi Sistem | Pendekatan Literatur Umum | Kebaruan SawitGuard IoT (Research Gap Solved) | Implikasi & Rasionalisasi |
| :--- | :--- | :--- | :--- |
| **Metode Fusi Sensor** | Perhitungan probabilitas rumit (Dempster-Shafer, Fuzzy, Kalman Filter, TinyML/Edge AI). | **Fusi Deterministik Logika Boolean (Tabel Kebenaran AND Gate)** antara PIR (Radiasi Panas Tubuh) & Microwave Radar (Kinetik Doppler). | Menghilangkan beban instruksi CPU, hemat daya baterai/solar cell secara ekstrem, mikrokontroler dapat segera kembali ke *deep sleep*. |
| **Transmisi Sinyal Intra-Kebun** | Single-hop Wi-Fi / 4G GSM langsung ke cloud (gagal di hutan lebat/blank spot). | **Topologi Hibrida LoRa-Gateway:** Modul LoRa (SX1276/RFM95) dengan Spreading Factor tinggi (SF10–SF12) menembus redaman tajuk pelepah kelapa sawit menuju Gateway rumah ber-Wi-Fi. | Menyelesaikan pelemahan sinyal (*Fresnel Zone path loss*) pada vegetasi basah dan mengatasi ketiadaan BTS seluler di lahan. |
| **Infrastruktur Basis Data** | Platform generik pasif (Blynk, ThingSpeak, database SQL terpusat kaku). | **Google Firebase Realtime Database (NoSQL JSON Tree Terdenormalisasi)** dengan sinkronisasi WebSocket dua arah. | Latensi sub-detik (<500 ms) yang krusial untuk tanggap darurat, arsitektur data flat hemat bandwidth ponsel petani. |
| **Antarmuka & Penanganan Alarm** | Alarm buzzer lokal di kebun (membahayakan penjaga) atau SMS lambat/berbayar. | **Aplikasi Mobile Flutter Lintas Platform terintegrasi FCM High Priority & Full-Screen Alert.** | Menembus *Doze Mode* dan *Lock Screen* Android di malam hari saat ponsel tertidur, dilengkapi sirine darurat yang mewajibkan interaksi pengguna untuk konfirmasi. |

### 1.3 Penegasan Nilai Keilmuan S1 Teknik Informatika
Proyek ini menjauhkan diri dari persepsi sekadar "merakit kabel mikrokontroler (*hardware tinkering*)". Titik berat keilmuan Informatika dibuktikan melalui:
1. **Rekayasa Perangkat Lunak Berorientasi Objek (*Clean Architecture / MVVM*):** Struktur kode Flutter modular dan *testable*.
2. **Rekayasa Data Realtime (*Real-Time Data Pipeline & NoSQL Modeling*):** Desain denormalisasi skema JSON untuk pemisahan data mutasi aktif dan log audit historis.
3. **Manajemen State Reaktif (*Reactive State Management*):** Sinkronisasi asinkron berbasis *Stream* tanpa *manual refresh*.
4. **Rekayasa Sistem Notifikasi Kritis (*Critical Alerting Engineering*):** Penanganan siklus hidup aplikasi (*Foreground, Background, Terminated/Killed*) dan *Native OS Alarm Service*.

---

## 2. Arsitektur Sistem & Spesifikasi Teknis End-to-End

```
+---------------------------------------------------------------------------------------------------+
| 1. HARDWARE END-NODE (Di Titik Rawan Kebun Sawit - Blank Spot)                                    |
| [PIR Sensor (Panas)] + [Radar Microwave (Gerak)] --> ESP32/ATMega (Boolean AND Gate Fusion)       |
|                                                              | (Jika Keduanya HIGH)               |
|                                                              v                                    |
|                                              [LoRa Transceiver SX1276 (SF 10-12)]                 |
+---------------------------------------------------------------------------------------------------+
                                                               | (Jarak Jauh / Tajuk Sawit)
                                                               v
+---------------------------------------------------------------------------------------------------+
| 2. GATEWAY RECEIVER (Di Pos Jaga / Rumah Petani - Ada Listrik PLN & Wi-Fi)                        |
| [LoRa Receiver] --> ESP32 Microcontroller --> Wi-Fi 2.4 GHz Network                               |
|                                                     | (HTTP PATCH / REST API)                     |
+---------------------------------------------------------------------------------------------------+
                                                               v
+---------------------------------------------------------------------------------------------------+
| 3. CLOUD BACKEND (Google Firebase Platform)                                                       |
|   +---------------------------------------+      +--------------------------------------------+   |
|   | Firebase Realtime Database            | ---> | Cloud Functions for Firebase               |   |
|   | /devices/{node_id}/status = "INTRUSI" |      | (Triggered on write -> Generate FCM Payload) |   |
|   +---------------------------------------+      +--------------------------------------------+   |
+---------------------------------------------------------------------------------------------------+
              | (WebSocket Realtime Sync)                           | (FCM High Priority Push)
              v                                                     v
+---------------------------------------------------------------------------------------------------+
| 4. MOBILE CLIENT (Aplikasi Android Flutter - Di Genggaman Pemilik Kebun)                          |
|   - FOREGROUND: StreamBuilder realtime render status, pop-up Red Alert Screen & audio sirine      |
|   - BACKGROUND / SCREEN OFF: FCM wake-up lockscreen, Heads-up Notification, ringtone bypass Doze  |
+---------------------------------------------------------------------------------------------------+
```

### 2.1 Alur Transmisi Data (*End-to-End Data Pipeline*)
1. **Deteksi Lokal:** Node sensor mendeteksi intrusi jika dan hanya jika `PIR == HIGH` dan `Microwave == HIGH` dalam jendela waktu 500 ms.
2. **Transmisi Nirkabel LoRa:** Node mengemas payload biner ringkas `[Node_ID, Battery_Lvl, Status]` dan mengirimkannya via frekuensi 433/915 MHz.
3. **Penerusan oleh Gateway:** Gateway menerima paket radio, memverifikasi integritas payload, lalu mengirimkan pembaruan data format JSON ke Firebase Realtime Database.
4. **Distribusi Awan & Automasi:**
   - Database memperbarui simpul `/devices/{node_id}`.
   - Penambahan riwayat otomatis tercatat di simpul `/history_logs/{log_id}`.
   - Cloud Functions mendeteksi status `"INTRUSI"` dan memicu Firebase Cloud Messaging (FCM) bertipe *High-Priority Data Message*.
5. **Respon Klien Flutter:** Aplikasi menerima sinyal, memperbarui state via Provider/GetX, membunyikan file audio sirine lokal, dan mengunci interaksi layar pada moda peringatan darurat.

### 2.2 Desain Skema Basis Data (*Firebase Realtime Database*)

```json
{
  "users": {
    "UID_Petani_01": {
      "nama": "Bapak Mandor Kebun",
      "no_hp": "081234567890",
      "fcm_token": "fXyZ_token_fcm_perangkat_android_...",
      "terakhir_aktif": 1726733245
    }
  },
  "devices": {
    "node_selatan_01": {
      "nama_lokasi": "Blok Selatan Parit Gajah",
      "status": "AMAN",
      "baterai": 88,
      "sinyal_rssi": -98,
      "last_updated": 1726733245
    },
    "node_utara_02": {
      "nama_lokasi": "Blok Utara Batas Jalan Traktor",
      "status": "AMAN",
      "baterai": 94,
      "sinyal_rssi": -104,
      "last_updated": 1726733245
    }
  },
  "history_logs": {
    "log_20261012_001": {
      "device_id": "node_selatan_01",
      "lokasi": "Blok Selatan Parit Gajah",
      "status": "INTRUSI",
      "timestamp": 1726733000,
      "keterangan": "Terdeteksi intrusi valid (Fusi PIR & Radar aktif bersamaan)",
      "dikonfirmasi_oleh": "UID_Petani_01",
      "waktu_reset": 1726733420
    }
  }
}
```

### 2.3 Arsitektur Perangkat Lunak Mobile (*Clean Architecture / MVVM*)
Aplikasi mobile mengadopsi struktur direktori standar industri:

```
lib/
├── core/
│   ├── constants/            # Asset strings, Firebase endpoints, Color palette
│   ├── theme/                # Tema warna Gelap/Terang, Typography Google Fonts
│   └── utils/                # Audio helper, date formatters, dialog helpers
├── data/
│   ├── models/               # DeviceModel, LogModel, UserModel
│   └── services/
│       ├── firebase_auth_service.dart
│       ├── realtime_db_service.dart
│       ├── fcm_service.dart
│       └── audio_alert_service.dart
├── providers/                # AuthProvider, DeviceProvider, AlertProvider
├── screens/
│   ├── splash/               # Splash branding & routing logic
│   ├── auth/                 # Login screen (Email/Phone)
│   ├── dashboard/            # Real-time monitoring & device status cards
│   ├── alert/                # Fullscreen blinking red warning screen + siren
│   └── history/              # Timeline audit log peristiwa intrusi
└── main.dart                 # Dependency injection, FCM background handler initialization
```

---

## 3. Rencana Kerja Pengembangan Aplikasi (Work Breakdown Structure)

Rencana kerja dibagi ke dalam 7 tahapan pengembangan terstruktur (*Sprint-based milestones*):

```
+------------------------------------------------------------------------------------+
| WBS PENGEMBANGAN SAWITGUARD IOT                                                    |
+------------------------------------------------------------------------------------+
|  [Fase 1] Inisiasi Proyek, Desain UI/UX & Fondasi Sistem                           |
|      ↓                                                                             |
|  [Fase 2] Konfigurasi Backend Awan & Layanan Notifikasi (Firebase)                 |
|      ↓                                                                             |
|  [Fase 3] Pengembangan Data Layer, Model & Service Integrasi                      |
|      ↓                                                                             |
|  [Fase 4] Pengembangan Antarmuka & Layar Aplikasi (UI Presentation)                |
|      ↓                                                                             |
|  [Fase 5] Implementasi Mekanisme Alarm Kritis & FCM Latar Belakang                 |
|      ↓                                                                             |
|  [Fase 6] Pengujian Integrasi End-to-End & Simulasi Hardware/Gateway               |
|      ↓                                                                             |
|  [Fase 7] Validasi Akademis, Benchmark Metrik & Kesiapan Sidang                    |
+------------------------------------------------------------------------------------+
```

---

### 3.1 Fase 1: Inisiasi Proyek, Desain UI/UX & Fondasi Sistem
**Tujuan:** Membangun fondasi lingkungan pengembangan, dependensi, dan rancang bangun desain antarmuka interaktif yang mudah dibaca oleh kalangan petani di lapangan.

* **Tugas 1.1: Setup Proyek Flutter & Pengaturan Dependensi**
  - Inisialisasi basis proyek Flutter (SDK 3.x+ / Dart 3.x+).
  - Pemasangan pustaka inti via `pubspec.yaml`:
    - Firebase: `firebase_core`, `firebase_auth`, `firebase_database`, `firebase_messaging`.
    - Arsitektur & State Management: `provider` (atau `get`).
    - Audio & Vibrasi: `audioplayers`, `vibration`.
    - Notifikasi Lokal: `flutter_local_notifications`.
    - UI Utilities: `flutter_svg`, `intl`, `cached_network_image`.
* **Tugas 1.2: Perancangan Desain Sistem UI/UX (Design System & Color Tokens)**
  - Menentukan palet warna fungsional:
    - *Aman:* Hijau Zamrud Tropis (`#10B981`)
    - *Bahaya / Intrusi:* Merah Darah Strobo (`#EF4444` / `#DC2626`)
    - *Netral & Latar Belakang:* Slate/Navy Gelap (`#0F172A`, `#1E293B`) untuk keterbacaan malam hari tanpa menyilaukan petani.
  - Tipografi: Penerapan *Google Fonts (Inter atau Plus Jakarta Sans)* dengan kontras tinggi.
* **Tugas 1.3: Pengadaan & Persiapan Aset Multimedia**
  - Aset ikon perangkat keras (antena LoRa, status baterai 0-100%, status sinyal RSSI).
  - Aset audio alarm sirine berulang (*looping siren sound*) berformat `.mp3` atau `.wav` dengan tingkat kebisingan tinggi (*loud emergency buzzer*).

---

### 3.2 Fase 2: Konfigurasi Backend Awan & Layanan Notifikasi (Firebase)
**Tujuan:** Mengonfigurasi arsitektur cloud serverless, skema NoSQL yang terdenormalisasi, dan automasi pemicu notifikasi.

* **Tugas 2.1: Provisi Proyek Firebase & Konfigurasi Platform**
  - Membuat proyek di Firebase Console (`sawitguard-iot-prod`).
  - Mendaftarkan aplikasi Android (`google-services.json`) dan iOS (`GoogleService-Info.plist`).
  - Mengonfigurasi Firebase Authentication (Email/Password atau Firebase Phone Auth OTP).
* **Tugas 2.2: Setup & Aturan Keamanan Firebase Realtime Database (FRD)**
  - Menginisialisasi skema NoSQL sesuai spesifikasi blueprint (`/users`, `/devices`, `/history_logs`).
  - Menerapkan *Firebase Security Rules* untuk mencegah akses publik ilegal:
    - Hanya pengguna terotentikasi yang dapat membaca simpul `/devices` dan menulis ke `/history_logs`.
    - Gateway memiliki token akses khusus (*Database Secret / Service Account*) untuk melakukan PATCH pada status node.
* **Tugas 2.3: Implementasi Cloud Functions untuk FCM Peringatan Darurat**
  - Menulis fungsi Node.js/TypeScript pada Cloud Functions yang memantau event `onUpdate` pada simpul `/devices/{node_id}/status`.
  - Jika nilai status bermutasi dari `"AMAN"` ke `"INTRUSI"`:
    - Membuat payload notifikasi bertipe *High Priority* (`android_channel_id: 'sawitguard_emergency'`, `priority: 'high'`).
    - Mengirimkan payload ke token FCM petani terkait.
    - Mencatat secara otomatis baris kejadian baru ke `/history_logs/{log_id}` dengan cap waktu server (*ServerTimestamp*).

---

### 3.3 Fase 3: Pengembangan Data Layer, Model & Service Integrasi
**Tujuan:** Membangun lapisan data (*Data Layer*) berbasis *Clean Architecture* untuk menjembatani komunikasi database awan ke memori aplikasi.

* **Tugas 3.1: Pembuatan Data Model & Serialisasi JSON**
  - `UserModel`: ID, Nama, No HP, FCM Token.
  - `DeviceModel`: ID Node, Nama Lokasi, Status (`AMAN` / `INTRUSI`), Baterai, Sinyal RSSI, Cap Waktu (*last_updated*).
  - `HistoryLogModel`: ID Log, ID Device, Lokasi, Status, Timestamp, Keterangan, Status Verifikasi.
* **Tugas 3.2: Pengembangan `FirebaseAuthService`**
  - Metode `signIn()`, `signOut()`, dan *stream listener* status otentikasi pengguna (`authStateChanges`).
* **Tugas 3.3: Pengembangan `RealtimeDbService`**
  - Metode `streamDevices()`: Mengembalikan `Stream<List<DeviceModel>>` untuk pembaruan instan tanpa *polling*.
  - Metode `streamEmergencyAlert()`: Mendengarkan node spesifik yang mengalami status `"INTRUSI"`.
  - Metode `resetDeviceStatus(String deviceId)`: Mengubah kembali status node ke `"AMAN"` setelah dikonfirmasi petani.
  - Metode `getHistoryLogs()`: Pengambilan data riwayat log secara terurut (*query ordered by timestamp*).
* **Tugas 3.4: Pengembangan `AudioAlertService`**
  - Logika pemutaran audio sirine latar depan: `playSiren()`, `stopSiren()`, dan integrasi vibrasi haptik kontinu.

---

### 3.4 Fase 4: Pengembangan Antarmuka & Layar Aplikasi (UI Presentation)
**Tujuan:** Mengimplementasikan antarmuka reaktif berbasis widget Flutter yang memikat, intuitif, dan responsif.

* **Tugas 4.1: Layar Splash & Autentikasi (`SplashScreen` & `LoginScreen`)**
  - Validasi sesi pengguna secara otomatis saat aplikasi dibuka.
  - Form otentikasi minimalis dengan validasi input yang ramah pengguna.
* **Tugas 4.2: Layar Pemantauan Utama (`DashboardScreen`)**
  - **Banner Status Global:** 
    - Indikator hijau solid berdenyut lembut: *"SEMUA TITIK PERKEBUNAN AMAN"*.
    - Berubah menjadi merah berkedip dinamis: *"AWAS! PERINGATAN GANGGUAN AKTIF"* jika salah satu node terpicu.
  - **Grid / List Device Cards:**
    - Menampilkan kartu per node: Lokasi (misal: *Blok Selatan Parit Utama*).
    - Status baterai dengan bar indikator warna (Hijau > 60%, Kuning 20-59%, Merah < 20%).
    - Indikator konektivitas (*Last ping time* dan RSSI LoRa).
  - **Mekanisme Reaktif:** Menggunakan `StreamBuilder` yang merender ulang widget seketika tanpa membutuhkan interaksi tarik-ke-bawah (*pull-to-refresh*).
* **Tugas 4.3: Layar Peringatan Darurat Layar Penuh (`AlertScreen`)**
  - Terpicu otomatis (*auto-routed*) saat status node berubah menjadi `"INTRUSI"`.
  - Efek visual strobo/berkedip latar belakang merah kontras tinggi.
  - Menampilkan nama titik choke-point yang disusupi.
  - **Slider Konfirmasi (Slide to Dismiss / Reset):** Menghindari tombol tekan biasa yang rentan salah pencet; petani harus menggeser slider untuk mematikan alarm dan mengubah status database kembali normal.
* **Tugas 4.4: Layar Riwayat Intrusi (`HistoryScreen`)**
  - Daftar kronologis peristiwa penyusupan (*Audit Trail*).
  - Menampilkan cap waktu lengkap, durasi alarm aktif, dan identitas pengonfirmasi.
  - Filter pencarian berdasarkan tanggal atau ID Node untuk kemudahan pengujian saat sidang.

---

### 3.5 Fase 5: Implementasi Mekanisme Alarm Kritis & FCM Latar Belakang
**Tujuan:** Memastikan petani tetap terbangun di malam hari meski ponsel dalam keadaan mati layar (*Screen Off / Locked*) atau aplikasi sedang ditutup.

* **Tugas 5.1: Konfigurasi Android Channel untuk Notifikasi Kritis**
  - Pembuatan *Notification Channel* berprioritas tinggi (`Importance.max`, `Priority.high`) dengan atribut *Lockscreen Visibility: Public*.
  - Penautan suara alarm kustom ke dalam direktori native Android (`res/raw/siren.mp3`).
* **Tugas 5.2: Penanganan Tiga State Siklus Hidup FCM (`fcm_service.dart`)**
  - **Foreground State:** Mencegat pesan saat aplikasi dibuka -> langsung memicu `AlertScreen` dan menyalakan audio sirine internal.
  - **Background State:** Menampilkan *Heads-up Notification* dengan tombol aksi langsung ke layar darurat.
  - **Terminated / Killed State:** Memanfaatkan `@pragma('vm:entry-point') firebaseMessagingBackgroundHandler` untuk membangkitkan *System Alarm* dari kondisi mati daya parsial.
* **Tugas 5.3: Manajemen Registrasi Token Perangkat**
  - Mengirimkan token FCM unik perangkat ke simpul `/users/{UID}/fcm_token` saat pengguna berhasil login dan memperbaruinya saat `onTokenRefresh`.

---

### 3.6 Fase 6: Pengujian Integrasi End-to-End & Simulasi Hardware/Gateway
**Tujuan:** Memvalidasi seluruh saluran data dari perangkat keras hingga layar ponsel pengguna.

* **Tugas 6.1: Simulasi Data Gateway (Mock Hardware Script)**
  - Pembuatan skrip generator data (PowerShell / Python / Postman) yang mensimulasikan transmisi Gateway LoRa-ke-Firebase:
    - Skenario 1: Kondisi normal (update baterai berkala).
    - Skenario 2: Kondisi penyusupan valid (PIR + Radar = HIGH -> trigger payload intrusi).
    - Skenario 3: Kondisi false alarm (hanya salah satu sensor aktif -> diabaikan).
* **Tugas 6.2: Pengujian Integrasi Hardware Fisik (Jika Alat Tersedia)**
  - Pengujian transmisi LoRa (Node ke Gateway) pada jarak riil di bawah hambatan pohon.
  - Pengujian penerusan data ESP32 Gateway via koneksi Wi-Fi ke endpoint Firebase.
* **Tugas 6.3: Pengujian Daya Tahan Latensi (*Latency Benchmark*)**
  - Mengukur waktu jeda (dalam milidetik) dari saat trigger hardware ditekan hingga alarm di ponsel berdering (Target: latensi total < 1,5 detik).

---

### 3.7 Fase 7: Pengujian Akademis, Validasi Metrik & Kesiapan Sidang Skripsi
**Tujuan:** Mengumpulkan data empiris, tabel pengujian, dan materi visual untuk penyusunan laporan skripsi serta demonstrasi langsung di hadapan dosen penguji.

* **Tugas 7.1: Pengujian Fungsionalitas (*Black Box Testing*)**
  - Pembuatan matriks uji untuk seluruh modul aplikasi (Autentikasi, Stream Database, Reset Slider, Navigasi Riwayat).
* **Tugas 7.2: Pengujian Akurasi Fusi Sensor vs Sensor Tunggal**
  - Menguji dan mencatat persentase penurunan alarm palsu (*False Alarm Rate Reduction*):
    - Pengujian 1: Sensor PIR saja saat cuaca panas/angin.
    - Pengujian 2: Sensor Radar saja saat dahan sawit digerakkan.
    - Pengujian 3: Fusi Boolean PIR & Radar (Membuktikan ketepatan deteksi manusia).
* **Tugas 7.3: Pembuatan Modul Dokumentasi & Skenario Demo Sidang**
  - Penyusunan skenario demo sidang:
    - *Simulasi Lapangan:* Trigger sensor langsung di hadapan dosen -> layar ponsel dosen/penguji langsung berbunyi keras dalam hitungan detik.
    - *Pembuktian Database:* Menampilkan Firebase Realtime Dashboard dan halaman History di aplikasi untuk membuktikan pencatatan permanen.

---

## 4. Jadwal Pelaksanaan Proyek (Timeline & Matriks Sprint)

Jadwal kerja disusun dalam durasi total **8 Minggu (2 Bulan)**:

| Fase Pengembangan | Minggu 1 | Minggu 2 | Minggu 3 | Minggu 4 | Minggu 5 | Minggu 6 | Minggu 7 | Minggu 8 | Luaran Kunci (*Key Deliverables*) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Fase 1: Inisiasi & UI/UX Design** | [■■■■] | | | | | | | | Arsitektur proyek siap, Mockup UI & asset selesai |
| **Fase 2: Konfigurasi Backend Firebase** | [■■■■] | [■■■■] | | | | | | | Schema NoSQL, Rules, dan Cloud Functions aktif |
| **Fase 3: Data Layer & Services** | | [■■■■] | [■■■■] | | | | | | Model Dart, Service Firebase & Audio teruji |
| **Fase 4: Pengembangan Layar UI** | | | [■■■■] | [■■■■] | | | | | Dashboard realtime, Alert Screen, History selesai |
| **Fase 5: Alarm Kritis & FCM Background**| | | | [■■■■] | [■■■■] | | | | Notifikasi lockscreen & bypass Doze mode aktif |
| **Fase 6: Integrasi End-to-End & Uji Coba**| | | | | [■■■■] | [■■■■] | | Pipeline alat ke HP tersinkronisasi mulus |
| **Fase 7: Validasi Akademis & Sidang Demo**| | | | | | [■■■■] | [■■■■] | [■■■■] | Data pengujian skripsi lengkap, demo kit siap |

---

## 5. Manajemen Risiko Teknis & Strategi Mitigasi

| No | Potensi Risiko Teknis | Dampak | Probabilitas | Rencana Mitigasi Teknis |
| :-: | :--- | :---: | :---: | :--- |
| 1 | **Android Membunuh Notifikasi Latar Belakang (*Battery Optimization / Doze Mode*)** | Kritis | Tinggi | Gunakan jenis payload FCM *High Priority Data Message*, implementasikan izin `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`, dan gunakan Foreground Service untuk notifikasi kritis. |
| 2 | **Pelemahan Sinyal LoRa Akibat Tajuk Pelepah Basah (*Excessive Path Loss*)** | Tinggi | Sedang | Konfigurasikan Spreading Factor LoRa ke SF11 atau SF12, tingkatkan daya pancar (*Tx Power*) ke 20 dBm, pasang tiang antena minimal 3,5–4 meter di atas tanah. |
| 3 | **Koneksi Wi-Fi Gateway di Rumah Petani Terputus Sementara** | Tinggi | Sedang | Pasang mekanisme *local circular buffer (EEPROM/SPIFFS)* pada ESP32 Gateway untuk menyimpan antrean payload hingga koneksi Wi-Fi pulih, lalu kirim ulang (*retry mechanism*). |
| 4 | **Perubahan Token FCM saat Aplikasi Diperbarui** | Sedang | Rendah | Buat fungsi *listener* otomatis `FirebaseMessaging.instance.onTokenRefresh` yang secara transparan menyinkronkan token baru ke database pengguna di Firebase. |
| 5 | **Petani Tidak Sengaja Menekan Layar Saat Alarm Berbunyi** | Sedang | Sedang | Terapkan komponen interaktif *Slide-to-Dismiss Slider* (bukan sekadar tombol tekan), sehingga butuh gestur geser terarah untuk mereset status. |

---

## 6. Daftar Periksa Kesiapan Demonstrasi Sidang Skripsi

Gunakan daftar periksa (*checklist*) ini sebelum maju ke sidang skripsi untuk menjamin kelulusan dengan nilai maksimal:

* [ ] **Pembuktian Fusi Sensor:** Mampu mendemonstrasikan di hadapan penguji bahwa sensor PIR saja (dikibaskan hawa hangat) tidak memicu alarm, radar saja (digerakkan ranting) tidak memicu alarm, namun kombinasi keduanya langsung menghasilkan status intrusi.
* [ ] **Demonstrasi Kecepatan Latensi:** Penguji dapat menyaksikan bahwa dalam waktu < 2 detik setelah sensor terpicu di atas meja demo, aplikasi Flutter di HP langsung berkedip merah dan memutar sirine keras.
* [ ] **Uji Coba Layar Terkunci (*Locked Screen Test*):** HP dalam keadaan layar mati/terkunci di atas meja penguji; saat intrusi terjadi, HP otomatis menyala dan membunyikan sirine darurat.
* [ ] **Verifikasi Audit Trail (Pencatatan Permanen):** Dosen meminta pembuktian rekaman kejadian; buka layar *History Logs* untuk menunjukkan bahwa kejadian simulasi tadi langsung tercatat beserta cap waktu detik yang akurat.
* [ ] **Integritas Kode Arsitektur:** Struktur file di `/lib` rapi, terpisah antara *models*, *screens*, *services*, dan *providers*, menunjukkan kompetensi rekayasa perangkat lunak S1 Teknik Informatika yang matang.
