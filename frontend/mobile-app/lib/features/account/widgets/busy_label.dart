import 'package:material_ui/material_ui.dart';

/// Rótulo de botão que mostra um indicador de progresso ao lado do texto
/// enquanto [busy]; o texto permanece para manter o botão identificável.
class BusyLabel extends StatelessWidget {
  const BusyLabel({super.key, required this.label, required this.busy, this.color});

  final String label;
  final bool busy;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy) ...[
          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: color)),
          const SizedBox(width: 10),
        ],
        Text(label),
      ],
    );
  }
}
