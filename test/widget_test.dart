// Arquivo de teste atualizado para o app de classificação
import 'package:flutter_test/flutter_test.dart';
import 'package:text_classifier/main.dart';

void main() {
  testWidgets('App should render title', (WidgetTester tester) async {
    await tester.pumpWidget(const TextClassifierApp());
    expect(find.text('Classificador de Texto'), findsOneWidget);
  });
}
