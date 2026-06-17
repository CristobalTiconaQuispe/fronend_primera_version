import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';

class KpiCard extends StatelessWidget {
  final String label;
  final int valor;
  final Color color;
  final IconData icono;
  final Widget? detalle;

  const KpiCard({
    super.key,
    required this.label,
    required this.valor,
    required this.color,
    required this.icono,
    this.detalle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(60), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icono, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            '$valor',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.caption(context, color: color),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (detalle != null) ...[
            const SizedBox(height: 10),
            detalle!,
          ],
        ],
      ),
    );
  }
}
