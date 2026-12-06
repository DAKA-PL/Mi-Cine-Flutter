

import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final int valor;
  final ValueChanged<int> onChanged;
  final bool habilitado;

  const RatingStars({
    super.key,
    required this.valor,
    required this.onChanged,
    this.habilitado = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 4,
          children: List.generate(5, (index) {
            final estrella = index + 1;

            return IconButton(
              tooltip: 'Calificar con $estrella estrellas',
              onPressed: habilitado
                  ? () {
                      if (valor == estrella) {
                        onChanged(0);
                      } else {
                        onChanged(estrella);
                      }
                    }
                  : null,
              icon: Icon(
                estrella <= valor
                    ? Icons.star
                    : Icons.star_border,
                color: estrella <= valor
                    ? Colors.amber
                    : Colors.grey,
              ),
            );
          }),
        ),

        if (valor > 0)
          TextButton.icon(
            onPressed: habilitado
                ? () => onChanged(0)
                : null,
            icon: const Icon(Icons.close),
            label: const Text('Quitar calificación'),
          ),
      ],
    );
  }
}
