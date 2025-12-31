import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// IMPORTANTE: Asegúrate de que 'jwt_demo_fabri' coincida con el "name:" de tu pubspec.yaml
// Si tu proyecto se llama diferente, cambia esta línea.
import 'package:jwt_demo/main.dart';

void main() {
  testWidgets('Verifica que la pantalla de Login carga correctamente', (
    WidgetTester tester,
  ) async {
    // 1. Construir la app. Usamos MaterialApp porque LoginSimulationScreen necesita un Scaffold y tema.
    await tester.pumpWidget(const MaterialApp(home: LoginSimulationScreen()));

    // 2. Verificar que aparezcan los elementos visuales de TU app (no del contador)
    expect(find.text('Simulación JWT'), findsOneWidget); // El título del AppBar
    expect(find.text('Usuario'), findsOneWidget); // El campo de texto
    expect(find.text('Contraseña'), findsOneWidget); // El campo de texto

    // 3. Verificar que NO aparezca el botón de contador antiguo
    expect(find.byIcon(Icons.add), findsNothing);
  });
}
