// lib/screens/history/history_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/agro_motion_background.dart';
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: widget.isEmbedded
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text('Riwayat Intrusi'),
              leading: const BackButton(color: AppColors.textPrimary),
              actions: [_buildResetButton(dp)],
            ),
      body: widget.isEmbedded
          ? SafeArea(
              top: true,
              child: dp.isLoadingHistory
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.safe),
                    )
                  : dp.historyLogs.isEmpty
                  ? Column(
                      children: [
                        _buildEmbeddedHeader(dp),
                        Expanded(child: _buildEmpty()),
                      ],
                    )
                  : Column(
                      children: [
                        _buildEmbeddedHeader(dp),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: dp.historyLogs.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (ctx, i) =>
                                _LogCard(log: dp.historyLogs[i]),
                          ),
                        ),
                      ],
                    ),
            )
          : AgroMotionBackground(
              variant: AgroMotionVariant.minimal,
              child: SafeArea(
                top: false,
                child: dp.isLoadingHistory
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.safe),
                      )
                    : dp.historyLogs.isEmpty
                    ? Column(
                        children: [
                          if (widget.isEmbedded) _buildEmbeddedHeader(dp),
                          Expanded(child: _buildEmpty()),
                        ],
                      )
                    : Column(
                        children: [
                          if (widget.isEmbedded) _buildEmbeddedHeader(dp),
                          _buildSummaryBanner(dp.historyLogs.length),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              itemCount: dp.historyLogs.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (ctx, i) =>
                                  _LogCard(log: dp.historyLogs[i]),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
    );
  }

  Widget _buildResetButton(DeviceProvider dp) {
    return TextButton.icon(
      onPressed: dp.historyLogs.isEmpty ? null : () => _confirmReset(dp),
      style: TextButton.styleFrom(foregroundColor: AppColors.danger),
      icon: const Icon(Icons.delete_outline_rounded, size: 18),
      label: const Text('Reset'),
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

  Widget _buildEmbeddedHeader(DeviceProvider dp) {
    final error = dp.historyError;
    return Column(
      children: [
        _buildHeaderRow(dp),
        if (error != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.danger.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              error,
              style: const TextStyle(color: AppColors.danger, fontSize: 11.5),
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderRow(DeviceProvider dp) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.safe.withAlpha(35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    color: AppColors.safe,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Riwayat Intrusi',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Catatan insiden & waktu kejadian',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildResetButton(dp),
        ],
      ),
    );
  }

  Widget _buildSummaryBanner(int count) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            color: AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            'Total $count kejadian tercatat dalam database',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.history_toggle_off_rounded,
            size: 72,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada riwayat intrusi',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Sistem berhasil memantau tanpa kejadian\nIntrusi akan dicatat secara otomatis',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// ─── Log Card ─────────────────────────────────────────────────────────────────

class _LogCard extends StatelessWidget {
  final HistoryLogModel log;
  const _LogCard({required this.log});

  Widget _iconText(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color, fontSize: 11)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isConfirmed = log.dikonfirmasiOleh != null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isConfirmed
              ? AppColors.safe.withValues(alpha: 0.3)
              : AppColors.danger.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.danger,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    log.lokasi,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                // Confirmation status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: (isConfirmed ? AppColors.safe : AppColors.warning)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isConfirmed ? 'Direset' : 'Belum dikonfirmasi',
                    style: TextStyle(
                      color: isConfirmed ? AppColors.safe : AppColors.warning,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Keterangan
            Text(
              log.keterangan,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 6),

            // Bottom: waktu kejadian, waktu reset & ID node.
            // Wrap = otomatis turun baris bila tidak muat (anti overflow).
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _iconText(
                  Icons.access_time_rounded,
                  DateFormatter.toReadable(log.timestamp),
                  AppColors.textMuted,
                ),
                if (isConfirmed && log.waktuReset != null)
                  _iconText(
                    Icons.check_circle_outline,
                    'Direset ${DateFormatter.toShortTime(log.waktuReset!)}',
                    AppColors.safe,
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    log.deviceId,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
