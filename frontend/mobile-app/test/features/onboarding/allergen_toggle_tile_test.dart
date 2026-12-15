import 'package:mobile_app/api/models/enums.dart';
import 'package:mobile_app/features/onboarding/widgets/allergen_toggle_tile.dart';
import 'package:mobile_app/shared/widgets/allergen_pictogram.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(SeverityLevel? severity, {VoidCallback? onToggle}) => MaterialApp(
      home: Scaffold(
        body: AllergenToggleTile(
          allergen: AllergenType.gluten,
          selectedSeverity: severity,
          onToggle: onToggle ?? () {},
          onSeveritySelected: (_) {},
        ),
      ),
    );

void main() {
  testWidgets('mostra o pictograma (não emoji) e o ícone de adicionar', (tester) async {
    await tester.pumpWidget(_wrap(null));

    expect(find.byType(AllergenPictogram), findsOneWidget);
    expect(find.text(AllergenType.gluten.emoji), findsNothing);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text(SeverityLevel.fatal.label), findsNothing);
  });

  testWidgets('selecionado mostra check e o seletor de severidade', (tester) async {
    await tester.pumpWidget(_wrap(SeverityLevel.medium));

    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text(SeverityLevel.fatal.label), findsOneWidget);
  });

  testWidgets('toque aciona onToggle', (tester) async {
    var toggled = false;
    await tester.pumpWidget(_wrap(null, onToggle: () => toggled = true));

    await tester.tap(find.text(AllergenType.gluten.label));
    expect(toggled, isTrue);
  });
}
