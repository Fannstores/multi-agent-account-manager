import 'package:material_ui/material_ui.dart';
import 'package:multi_agent_account_manager/core/constants/app_constants.dart';
import 'package:multi_agent_account_manager/core/theme/app_theme.dart';
import 'package:multi_agent_account_manager/domain/models/quota_info.dart';

/// Bilah kuota satu akun.
///
/// Angka contoh SELALU diberi label "Contoh" — jangan pernah tampil
/// sebagai angka nyata.
class QuotaBar extends StatelessWidget {
  const QuotaBar({super.key, required this.quota});

  final QuotaInfo quota;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Kuota ${quota.periodLabel.toLowerCase()}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            if (quota.isSample)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.warningSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  AppConstants.sampleQuotaLabel,
                  style: TextStyle(
                    color: AppTheme.warning,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: quota.usedFraction,
            minHeight: 8,
            backgroundColor: AppTheme.slate200,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.teal),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${quota.used} / ${quota.limit} dipakai · sisa ${quota.remaining}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
