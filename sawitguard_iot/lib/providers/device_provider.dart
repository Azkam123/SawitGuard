// lib/providers/device_provider.dart
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../data/models/device_model.dart';
import '../data/models/log_model.dart';
import '../data/services/realtime_db_service.dart';
import '../data/services/audio_alert_service.dart';

class DeviceProvider extends ChangeNotifier {
  final RealtimeDbService _dbService = RealtimeDbService();
  final AudioAlertService _audioService = AudioAlertService();
  StreamSubscription<List<DeviceModel>>? _deviceSubscription;
  StreamSubscription<List<HistoryLogModel>>? _historySubscription;
  final Set<String> _incidentsInFlight = {};

  /// Status offline bergantung pada jam, jadi layar disegarkan berkala.
  Timer? _refreshTimer;

  List<DeviceModel> _devices = [
    DeviceModel(
      id: 'node_selatan_01',
      namaLokasi: 'Blok Selatan - Parit Gajah',
      status: AppConstants.statusAman,
      baterai: 0,
      lastUpdated: 0,
      pirStatus: 'Standby (Normal)',
      laserStatus: 'Standby (Normal)',
    ),
    DeviceModel(
      id: 'node_utara_02',
      namaLokasi: 'Blok Utara - Jalan Traktor',
      status: AppConstants.statusAman,
      baterai: 0,
      lastUpdated: 0,
      pirStatus: 'Standby (Normal)',
      laserStatus: 'Standby (Normal)',
    ),
  ];
  List<HistoryLogModel> _historyLogs = [];
  bool _isAlarmActive = false;
  DeviceModel? _activeAlertDevice;
  bool _isLoadingHistory = false;
  String? _historyError;

  DeviceProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _startDeviceListener();
      }
    });
    _startDeviceListener();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => notifyListeners(),
    );
  }

  Future<void> syncAllFourNodes() async {
    await _dbService.syncAllFourNodes();
  }

  List<DeviceModel> get devices => _devices;
  List<HistoryLogModel> get historyLogs => _historyLogs;
  bool get isAlarmActive => _isAlarmActive;
  DeviceModel? get activeAlertDevice => _activeAlertDevice;
  bool get isLoadingHistory => _isLoadingHistory;
  String? get historyError => _historyError;

  /// Returns true if any device has INTRUSI status
  bool get hasActiveIntrusion => _devices.any((d) => d.isIntrusi);

  /// Count of active intrusions
  int get intrusionCount => _devices.where((d) => d.isIntrusi).length;

  /// Inisialisasi pendengar stream otomatis di level provider (tetap aktif di seluruh aplikasi)
  void _startDeviceListener() {
    _startHistoryListener();
    _deviceSubscription?.cancel();
    _deviceSubscription = _dbService.streamDevices().listen(
      (devices) {
        onDevicesUpdated(devices);
      },
      onError: (err) {
        debugPrint('[DeviceProvider] Stream error: $err');
      },
    );
  }

  /// Riwayat ikut ter-update otomatis saat ada log baru / log direset
  void _startHistoryListener() {
    _historySubscription?.cancel();
    _isLoadingHistory = _historyLogs.isEmpty;
    _historySubscription = _dbService.streamHistoryLogs().listen(
      (logs) {
        _historyLogs = logs;
        _isLoadingHistory = false;
        _historyError = null;
        notifyListeners();
      },
      onError: (err) {
        debugPrint('[DeviceProvider] History stream error: $err');
        _isLoadingHistory = false;
        _historyError = 'Gagal membaca riwayat: $err';
        notifyListeners();
      },
    );
  }

  /// Waktu (detik Unix) saat aplikasi pertama kali melihat tiap node INTRUSI.
  final Map<String, int> _detectedAt = {};

  static int _nowTs() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  /// Waktu kejadian intrusi yang SAMA untuk layar sirene & riwayat.
  /// Utamakan timestamp log di history_logs (sumber kebenaran, bisa ditulis
  /// HP lain); bila belum tersedia, pakai waktu deteksi lokal.
  int incidentTimestamp(String deviceId) {
    final device = _devices.where((d) => d.id == deviceId).firstOrNull;
    final logId = device?.activeLogId;
    if (logId != null) {
      final log = _historyLogs.where((l) => l.id == logId).firstOrNull;
      if (log != null && log.timestamp > 0) return log.timestamp;
    }
    return _detectedAt[deviceId] ?? _nowTs();
  }

  /// Catat insiden baru ke riwayat & bersihkan penanda insiden yang sudah selesai
  void _syncIncidentLogs(List<DeviceModel> devices) {
    for (final d in devices) {
      if (d.isIntrusi) {
        _detectedAt.putIfAbsent(d.id, _nowTs);
      } else {
        _detectedAt.remove(d.id);
      }
    }
    for (final d in devices) {
      final needsLog = d.isIntrusi && d.activeLogId == null;
      final needsClear = !d.isIntrusi && d.activeLogId != null;
      if ((!needsLog && !needsClear) || _incidentsInFlight.contains(d.id)) {
        continue;
      }
      _incidentsInFlight.add(d.id);
      final task = needsLog
          ? _dbService.recordIntrusionIfNeeded(
              d,
              detectedAt: _detectedAt[d.id] ?? _nowTs(),
            )
          : _dbService.clearActiveIncident(d.id);
      task
          .catchError((e) {
            debugPrint('[DeviceProvider] Gagal sinkron log ${d.id}: $e');
            if (needsLog) {
              _historyError = 'Gagal mencatat intrusi ${d.id}: $e';
              notifyListeners();
            }
          })
          .whenComplete(() => _incidentsInFlight.remove(d.id));
    }
  }

  /// Initialize device stream listener
  Stream<List<DeviceModel>> streamDevices() => _dbService.streamDevices();

  /// Called whenever devices update
  void onDevicesUpdated(List<DeviceModel> devices) {
    _devices = devices;
    _syncIncidentLogs(devices);
    final intruded = devices.where((d) => d.isIntrusi).toList();

    if (intruded.isNotEmpty && !_isAlarmActive) {
      _isAlarmActive = true;
      _activeAlertDevice = intruded.first;
      _audioService.playSiren();
    } else if (intruded.isEmpty && _isAlarmActive) {
      // Auto-reset if no device is intrusi anymore
      _stopAlarm();
    }
    notifyListeners();
  }

  /// Petani geser slider -> reset alarm
  Future<void> confirmAndReset(String deviceId, String uid) async {
    await _dbService.resetDeviceStatus(deviceId, uid);
    _stopAlarm();
    notifyListeners();
  }

  /// Mute suara sirine sementara (misal saat menelepon)
  void muteSirenTemporarily() {
    _audioService.muteTemporarily();
  }

  /// Nyalakan kembali suara sirine jika alarm masih aktif
  void unmuteSiren() {
    if (_isAlarmActive) {
      _audioService.playSiren();
    }
  }

  void _stopAlarm() {
    _isAlarmActive = false;
    _activeAlertDevice = null;
    _audioService.stopSiren();
  }

  /// Hapus seluruh riwayat; daftar ter-update lewat stream riwayat.
  Future<void> clearHistory() => _dbService.clearHistoryLogs();

  Future<void> loadHistoryLogs() async {
    _isLoadingHistory = _historyLogs.isEmpty;
    notifyListeners();
    try {
      _historyLogs = await _dbService.getHistoryLogs();
      _historyError = null;
    } catch (e) {
      // Jangan kosongkan daftar yang sudah ada — tampilkan errornya saja
      debugPrint('[DeviceProvider] loadHistoryLogs error: $e');
      _historyError = 'Gagal memuat riwayat: $e';
    }
    _isLoadingHistory = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _deviceSubscription?.cancel();
    _historySubscription?.cancel();
    _audioService.dispose();
    super.dispose();
  }
}
