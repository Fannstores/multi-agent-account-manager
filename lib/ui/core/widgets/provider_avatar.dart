import 'package:material_ui/material_ui.dart';
import 'package:multi_agent_account_manager/core/theme/app_theme.dart';
import 'package:multi_agent_account_manager/domain/models/ai_provider.dart';

/// Avatar lingkaran untuk provider, berisi huruf singkatnya.
class ProviderAvatar extends StatelessWidget {
  const ProviderAvatar({
    super.key,
    required this.provider,
    this.radius = 22,
  });

  final AiProvider provider;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.tealSoft,
      child: Text(
        provider.shortLabel,
        style: TextStyle(
          color: AppTheme.tealDark,
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
