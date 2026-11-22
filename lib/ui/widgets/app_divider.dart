import 'package:material_ui/material_ui.dart';

class AppDivider extends StatelessWidget {
  final double height;

  const AppDivider({super.key, this.height = 0.5});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).dividerColor.withValues(alpha: 0.4),
      child: SizedBox(height: height, width: double.infinity),
    );
  }
}
