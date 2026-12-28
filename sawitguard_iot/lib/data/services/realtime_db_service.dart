import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../models/device_model.dart';
import '../models/log_model.dart';

class RealtimeDbService {
  late final FirebaseDatabase _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
        'https://sawitguard-iot-prod-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  /// 4 Node Perimeter Default Kebun Sawit (Utara, Selatan, Timur, Barat)
  static final Map<String, Map<String, dynamic>> defaultFourNodes = {
    'node_utara_02': {
      'nama_lokasi': 'Blok Utara - Jalan Traktor',
      'status': AppConstants.statusAman,
      'baterai': 94,
      'sinyal_rssi': -98,
      'pir_status': 'Standby (Normal)',
      'laser_status': 'Terhubung (Normal)',
    },
    'node_selatan_01': {
      'nama_lokasi': 'Blok Selatan - Parit Gajah',
      'status': AppConstants.statusAman,
      'baterai': 88,
      'sinyal_rssi': -94,
      'pir_status': 'Standby (Normal)',
      'laser_status': 'Terhubung (Normal)',
    },
    'node_timur_03': {
      'nama_lokasi': 'Blok Timur - Batas Kanal',
      'status': AppConstants.statusAman,
      'baterai': 91,
      'sinyal_rssi': -92,
      'pir_status': 'Standby (Normal)',
      'laser_status': 'Terhubung (Normal)',
    },
    'node_barat_04': {
      'nama_lokasi': 'Blok Barat - Akses Rel Lori',
      'status': AppConstants.statusAman,
      'baterai': 85,
      'sinyal_rssi': -96,
      'pir_status': 'Standby (Normal)',
      'laser_status': 'Terhubung (Normal)',
    },
  };

  /// Memeriksa ketersediaan node tanpa memalsukan timestamp atau data baterai.
  /// Data telemetri murni dikirimkan oleh Gateway ESP32 via LoRa.
  Future<void> syncAllFourNodes() async {
    // Dinonaktifkan: Tidak lagi mengarang data node, baterai palsu, atau memperbarui timestamp.
    // Menjaga integritas data penelitian agar tidak terjadi manipulasi timestamp/telemetri.
  }

  /// Stream all devices — UI auto-rebuilds via StreamBuilder
  Stream<List<DeviceModel>> streamDevices() {
    return _db.ref(AppConstants.devicesPath).onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) {
        return <DeviceModel>[];
      }

      final raw = event.snapshot.value as Map<dynamic, dynamic>;
      final devices = <DeviceModel>[];

      // Parse perangkat yang riil ada di Firebase
      raw.forEach((k, v) {
        if (v is Map) {
          devices.add(DeviceModel.fromMap(k.toString(), v));
        }
      });

      // Urutkan: Node dengan Intrusi paling atas, lalu urutkan Utara -> Selatan -> Timur -> Barat
      devices.sort((a, b) {
        if (a.isIntrusi && !b.isIntrusi) return -1;
        if (!a.isIntrusi && b.isIntrusi) return 1;
        return _nodeOrder(
          a.directionName,
        ).compareTo(_nodeOrder(b.directionName));
      });

      return devices;
    });
  }

  int _nodeOrder(String dir) {
    switch (dir) {
      case 'Utara':
        return 1;
      case 'Selatan':
        return 2;
      case 'Timur':
        return 3;
      case 'Barat':
        return 4;
      default:
        return 5;
    }
  }

  /// Stream single device for emergency alert listening
  Stream<DeviceModel?> streamDevice(String deviceId) {
    return _db.ref('${AppConstants.devicesPath}/$deviceId').onValue.map((e) {
      if (!e.snapshot.exists || e.snapshot.value == null) return null;
      return DeviceModel.fromMap(
        deviceId,
        e.snapshot.value as Map<dynamic, dynamic>,
      );
    });
  }

  /// Reset device status back to AMAN after petani confirms
  Future<void> resetDeviceStatus(String deviceId, String confirmedByUid) async {
    final nowTs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final deviceRef = _db.ref('${AppConstants.devicesPath}/$deviceId');

    // Ambil ID log insiden aktif SEBELUM status direset (setelah reset akan dikosongkan)
    String? activeLogId;
    try {
      final event = await deviceRef
          .child('active_log_id')
          .once()
          .timeout(const Duration(seconds: 3));
      activeLogId = event.snapshot.value?.toString();
    } catch (e) {
      debugPrint('[RealtimeDbService] Gagal membaca active_log_id: $e');
    }

    // 1. Reset device status ke AMAN di Realtime Database dan catat waktu konfirmasi
    // CATATAN: TIDAK menimpa 'last_updated' sensor agar telemetri riil dari gateway tidak terhapus
    await deviceRef.update({
      'status': AppConstants.statusAman,
      'acknowledged_at': nowTs,
      'acknowledged_by': confirmedByUid,
      'pir_status': 'Standby (Normal)',
      'radar_status': 'Standby (Normal)',
      'active_log_id': null,
    });

    debugPrint(
      '[RealtimeDbService] Status device $deviceId berhasil direset ke AMAN',
    );

    // 2. Update log riwayat waktu_reset
    try {
      final targetLogKey =
          activeLogId ??
          await _findLatestLogKey(deviceId, unresolvedOnly: false);
      if (targetLogKey != null) {
        final logRef = _db.ref(
          '${AppConstants.historyLogsPath}/$targetLogKey',
        );
        // Riwayat bisa sudah dihapus; jangan buat catatan kosong.
        final existing = await logRef.once().timeout(const Duration(seconds: 3));
        if (existing.snapshot.exists) {
          await logRef.update({
            'dikonfirmasi_oleh': confirmedByUid,
            'waktu_reset': nowTs,
          });
        }
      }
    } catch (e) {
      debugPrint('[RealtimeDbService] Note history log reset update: $e');
    }
  }

  /// Mencatat insiden intrusi ke history_logs tepat satu kali per insiden.
  ///
  /// Dipanggil setiap kali aplikasi melihat node berstatus INTRUSI. Klaim
  /// insiden dilakukan dengan transaksi pada `devices/<id>/active_log_id`,
  /// sehingga meski beberapa HP petani membuka aplikasi bersamaan, log hanya
  /// ditulis sekali. Jika gateway sudah menulis log sendiri (beberapa menit
  /// terakhir & belum direset), log tersebut dipakai ulang, bukan diduplikasi.
  Future<void> recordIntrusionIfNeeded(
    DeviceModel device, {
    required int detectedAt,
  }) async {
    if (!device.isIntrusi || device.activeLogId != null) return;

    final deviceRef = _db.ref('${AppConstants.devicesPath}/${device.id}');
    final newLogKey = _db.ref(AppConstants.historyLogsPath).push().key!;

    final result = await deviceRef.child('active_log_id').runTransaction((
      current,
    ) {
      if (current != null) return Transaction.abort();
      return Transaction.success(newLogKey);
    });
    if (!result.committed) return; // Sudah diklaim oleh klien lain

    try {
      await _writeClaimedLog(device, newLogKey, detectedAt);
    } catch (e) {
      // Lepas klaim agar percobaan berikutnya bisa menulis log lagi
      debugPrint('[RealtimeDbService] Gagal menulis log intrusi: $e');
      await deviceRef.child('active_log_id').remove().catchError((_) {});
      rethrow;
    }
  }

  Future<void> _writeClaimedLog(
    DeviceModel device,
    String newLogKey,
    int detectedAt,
  ) async {
    final deviceRef = _db.ref('${AppConstants.devicesPath}/${device.id}');

    // Pakai log yang baru saja ditulis gateway bila ada (hindari log ganda).
    // Kegagalan query (mis. index belum ada) tidak boleh menggagalkan pencatatan.
    String? existingKey;
    try {
      existingKey = await _findLatestLogKey(
        device.id,
        unresolvedOnly: true,
        withinSeconds: 60,
      );
    } catch (e) {
      debugPrint('[RealtimeDbService] Lewati cek log gateway: $e');
    }
    if (existingKey != null) {
      await deviceRef.update({'active_log_id': existingKey});
      return;
    }

    // Waktu kejadian = waktu deteksi di HP (sama dengan yang tampil di layar sirene)
    final log = HistoryLogModel(
      id: newLogKey,
      deviceId: device.id,
      lokasi: device.namaLokasi,
      status: AppConstants.statusIntrusi,
      timestamp: detectedAt,
      keterangan:
          'Intrusi terdeteksi pada ${device.namaLokasi} '
          '(${device.zoneBadge}). PIR: ${device.pirStatus ?? '-'} • '
          'Radar: ${device.radarStatus ?? '-'}.',
    );
    await _db
        .ref('${AppConstants.historyLogsPath}/$newLogKey')
        .set(log.toMap());
    debugPrint(
      '[RealtimeDbService] Log intrusi tercatat: $newLogKey (${device.id})',
    );
  }

  /// Kosongkan penanda insiden aktif bila node sudah kembali AMAN
  /// (misal status diubah langsung dari database / gateway).
  Future<void> clearActiveIncident(String deviceId) async {
    await _db
        .ref('${AppConstants.devicesPath}/$deviceId/active_log_id')
        .remove();
  }

  /// Cari key log terbaru untuk sebuah node.
  ///
  /// Sengaja TANPA orderByChild/equalTo: query itu wajib punya `.indexOn` di
  /// rules Firebase dan langsung gagal ("index-not-defined") bila belum
  /// di-deploy. Penyaringan dilakukan di sisi aplikasi.
  Future<String?> _findLatestLogKey(
    String deviceId, {
    required bool unresolvedOnly,
    int? withinSeconds,
  }) async {
    final snap = (await _db
            .ref(AppConstants.historyLogsPath)
            .once()
            .timeout(const Duration(seconds: 5)))
        .snapshot;
    if (!snap.exists || snap.value is! Map) return null;

    final minTs = withinSeconds == null
        ? 0
        : DateTime.now().millisecondsSinceEpoch ~/ 1000 - withinSeconds;
    String? bestKey;
    int bestTs = -1;
    (snap.value as Map).forEach((k, v) {
      if (v is! Map) return;
      if (v['device_id']?.toString() != deviceId) return;
      final ts = (v['timestamp'] as num?)?.toInt() ?? 0;
      if (ts < minTs) return;
      if (unresolvedOnly && v['waktu_reset'] != null) return;
      if (ts >= bestTs) {
        bestTs = ts;
        bestKey = k.toString();
      }
    });
    return bestKey;
  }

  /// Ubah snapshot history_logs menjadi list terurut (terbaru di atas).
  List<HistoryLogModel> _parseLogs(Object? value, {int limit = 100}) {
    final list = <HistoryLogModel>[];
    void add(Object? k, Object? v) {
      if (v is Map) list.add(HistoryLogModel.fromMap(k.toString(), v));
    }

    if (value is Map) {
      value.forEach(add);
    } else if (value is List) {
      // Firebase mengembalikan List bila key berupa angka berurutan
      for (var i = 0; i < value.length; i++) {
        add(i, value[i]);
      }
    }
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list.length > limit ? list.sublist(0, limit) : list;
  }

  /// Stream riwayat secara real-time (terbaru di atas).
  /// Tanpa orderByChild agar tidak bergantung pada `.indexOn` di rules.
  Stream<List<HistoryLogModel>> streamHistoryLogs({int limit = 100}) {
    return _db
        .ref(AppConstants.historyLogsPath)
        .onValue
        .map((e) => _parseLogs(e.snapshot.value, limit: limit));
  }

  /// Ambil riwayat sekali (untuk tombol refresh), terbaru di atas.
  /// Melempar error agar pemanggil bisa menampilkannya.
  Future<List<HistoryLogModel>> getHistoryLogs({int limit = 100}) async {
    final snap = (await _db
            .ref(AppConstants.historyLogsPath)
            .once()
            .timeout(const Duration(seconds: 10)))
        .snapshot;
    return _parseLogs(snap.value, limit: limit);
  }

  /// Hapus seluruh riwayat intrusi (permanen).
  Future<void> clearHistoryLogs() async {
    await _db
        .ref(AppConstants.historyLogsPath)
        .remove()
        .timeout(const Duration(seconds: 10));
  }

  /// Write an intrusion log
  Future<void> writeIntrusionLog(HistoryLogModel log) async {
    final ref = _db.ref(AppConstants.historyLogsPath).push();
    await ref.set(log.toMap());
  }
}
