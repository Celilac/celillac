import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Fundo da marca: ramos de trigo (assets/brand/ramos.png) esmaecidos sobre
/// o fundo escuro do app. Usado na splash e nas telas de acesso, e espelha a
/// tela de abertura nativa (iOS/Android) para a transição ficar contínua.
class BrandBackdrop extends StatefulWidget {
  const BrandBackdrop({
    super.key,
    required this.child,
    this.opacity = 0.18,
    this.scale = 1.0,
    this.drift = false,
  });

  final Widget child;
  final double opacity;

  /// Amplia a arte além do `cover`. A imagem tem margem vazia ao redor dos
  /// ramos (~30%); com ~1.35 eles passam a ocupar a tela inteira.
  final double scale;

  /// Movimento lento e sutil dos ramos (respeita "reduzir movimento").
  final bool drift;

  @override
  State<BrandBackdrop> createState() => _BrandBackdropState();
}

class _BrandBackdropState extends State<BrandBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.drift && !reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = Image.asset(
      'assets/brand/ramos.png',
      fit: BoxFit.cover,
      alignment: Alignment.center,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        Positioned.fill(
          child: RepaintBoundary(
            child: IgnorePointer(
              child: Opacity(
                opacity: widget.opacity,
                child: AnimatedBuilder(
                  animation: _controller,
                  child: art,
                  builder: (context, child) {
                    final t = Curves.easeInOut.transform(_controller.value);
                    return Transform.translate(
                      offset: Offset(0, (t - 0.5) * 24),
                      child: Transform.scale(
                        scale: widget.scale + t * 0.04,
                        child: child,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
