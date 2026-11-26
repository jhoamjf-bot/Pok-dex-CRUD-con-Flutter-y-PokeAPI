import 'package:flutter/material.dart';

import '../../../core/pokemon_types.dart';

class TypeChip extends StatelessWidget {
  const TypeChip(this.apiName, {super.key, this.onDark = false});

  final String apiName;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final info = typeInfo(apiName);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: 0.22) : info.color,
        borderRadius: BorderRadius.circular(20),
        border: onDark ? Border.all(color: Colors.white54) : null,
      ),
      child: Text(
        info.label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: .3,
        ),
      ),
    );
  }
}
