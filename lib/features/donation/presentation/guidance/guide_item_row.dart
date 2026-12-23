import 'package:material_ui/material_ui.dart';

/// Icon + text row used by the donation guidance sheets.
class GuideItemRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const GuideItemRow({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
