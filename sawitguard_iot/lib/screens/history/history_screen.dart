// lib/screens/history/history_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/plantation_header.dart';
import '../../data/models/log_model.dart';
import '../../providers/device_provider.dart';

class HistoryScreen extends StatefulWidget {
  final bool isEmbedded;
  const HistoryScreen({super.key, this.isEmbedded = false});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceProvider>().loadHistoryLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dp = context.watch<DeviceProvider>();

    final body = Column(
      children: [
        if (widget.isEmbedded) _buildHeader(dp),
        Expanded(
          child: dp.isLoadingHistory
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.safe),
                )
              : dp.historyLogs.isEmpty
              ? _buildEmpty()
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: dp.historyLogs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _LogRow(log: dp.historyLogs[i]),
                ),
        ),
      ],
    );

    return Scaffold(
      appBar: widget.isEmbedded
          ? null
          : AppBar(
              title: const Text('Riwayat'),
              actions: [_buildResetButton(dp)],
            ),
      body: body,
    );
  }

  Widget _buildResetButton(DeviceProvider dp) {
    return TextButton.icon(
      onPressed: dp.historyLogs.isEmpty ? null : () => _confirmReset(dp),
      style: TextButton.styleFrom(foregroundColor: AppColors.danger),
      icon: const Icon(Icons.delete_outline_rounded, size: 18),
      label: const Text('Hapus'),
    );
  }

  Future<void> _confirmReset(DeviceProvider dp) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: const Text(
          'Hapus semua riwayat?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Seluruh catatan intrusi akan dihapus permanen dari database, '
          'untuk semua pengguna.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await dp.clearHistory();
      messenger.showSnackBar(
        const SnackBar(content: Text('Riwayat intrusi dihapus')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menghapus riwayat: $e')),
      );
    }
  }

  Widget _buildHeader(DeviceProvider dp) {
    return PageHeader(
      title: 'Riwayat',
      subtitle: dp.historyError ?? '${dp.historyLogs.length} kejadian tercatat',
      action: IconButton.filledTonal(
        onPressed: dp.historyLogs.isEmpty ? null : () => _confirmReset(dp),
        tooltip: 'Hapus semua riwayat',
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Text(
        'Belum ada riwayat intrusi',
        style: TextStyle(color: AppColors.textMuted, fontSize: 14),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  final HistoryLogModel log;
  const _LogRow({required this.log});

  @override
  Widget build(BuildContext context) {
    final confirmed = log.dikonfirmasiOleh != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border(
          left: BorderSide(
            color: confirmed ? AppColors.safe : AppColors.warning,
            width: 4,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            log.lokasi,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 3),
          Text(
            DateFormatter.toReadable(log.timestamp),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            !confirmed
                ? 'Belum dikonfirmasi'
                : log.waktuReset == null
                ? 'Sudah direset'
                : 'Direset pukul ${DateFormatter.toShortTime(log.waktuReset!)}',
            style: TextStyle(
              color: confirmed ? AppColors.textMuted : AppColors.warning,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
