import 'package:flutter/material.dart';

class QuestionImage extends StatelessWidget {
  final String? assetPath;
  final String prompt;

  const QuestionImage({
    super.key,
    required this.assetPath,
    required this.prompt,
  });

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    if (path == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Center(
        child: Semantics(
          image: true,
          label: 'Imagen asociada a la pregunta: $prompt',
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 180,
                maxHeight: 180,
              ),
              child: Image.asset(
                path,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    width: 180,
                    height: 120,
                    child: Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 48,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
