import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/main.dart';

void main() {
  testWidgets('Recipe Explorer app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeExplorerApp());

    expect(find.byType(RecipeExplorerApp), findsOneWidget);
  });
}