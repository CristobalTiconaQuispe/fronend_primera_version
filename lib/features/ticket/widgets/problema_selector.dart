import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/tipo_problema_model.dart';

class ProblemaSelector extends StatelessWidget {
  final List<TipoProblemaModel> tiposProblema;
  final int? selectedId;
  final ValueChanged<int?> onChanged;

  const ProblemaSelector({
    super.key,
    required this.tiposProblema,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Cuál es tu problema?',
          style: AppTextStyles.subtitleSemiBold(context),
        ),
        const SizedBox(height: 8),
        ...tiposProblema.map((tipo) => GestureDetector(
              onTap: () => onChanged(tipo.id),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: selectedId == tipo.id
                      ? Theme.of(context).colorScheme.primary.withAlpha(20)
                      : Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selectedId == tipo.id
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.withAlpha(60),
                    width: selectedId == tipo.id ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selectedId == tipo.id
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      size: 18,
                      color: selectedId == tipo.id
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        tipo.nombreMostrar,
                        style: AppTextStyles.bodyRegular(context),
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
