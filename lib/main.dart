import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginSimulationScreen(),
    ),
  );
}

class AuthService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:3000/api'));
  final _storage = const FlutterSecureStorage();

  Future<bool> login(String username, String password) async {
    try {
      print("Intentando conectar a ${_dio.options.baseUrl}/login...");
      final response = await _dio.post(
        '/login',
        data: {'username': username, 'password': password},
      );

      final token = response.data['token'];
      if (token != null) {
        await _storage.write(key: 'jwt_token', value: token);

        print("MI TOKEN JWT ES: $token");

        return true;
      }
      return false;
    } catch (e) {
      print("Error Login: $e");
      return false;
    }
  }

  Future<String> getPrivateData() async {
    try {
      final token = await _storage.read(key: 'jwt_token');

      // Si no hay token, cortamos aquí
      if (token == null) return "Error: No has iniciado sesión (Token nulo)";

      // 2. Hacemos la petición al backend inyectando el token
      final response = await _dio.get(
        '/profile',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token', // La clave de acceso
          },
        ),
      );

      // 3. Leemos la respuesta (Asumiendo que el backend manda un solo objeto 'user')
      final data = response.data;

      // Accedemos directo a las propiedades (Ya no usamos listas ni corchetes [])
      final nombre = data['user']['name'];
      final rol = data['user']['role'];
      final mensaje = data['message'];

      return "ÉXITO: $mensaje\n\nUsuario: $nombre\nRol: $rol";
    } on DioException catch (e) {
      // Manejo de errores de red (401, 403, 404, Servidor caído)
      if (e.response?.statusCode == 401) {
        return "ERROR 401: Token vencido o inválido.";
      }
      return "ERROR DE RED: ${e.message}";
    } catch (e) {
      // Cualquier otro error (ej. si el backend manda mal los datos)
      return "ERROR INTERNO: No se pudo leer la respuesta.\n$e";
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
  }
}

class LoginSimulationScreen extends StatefulWidget {
  const LoginSimulationScreen({super.key});

  @override
  State<LoginSimulationScreen> createState() => _LoginSimulationScreenState();
}

class _LoginSimulationScreenState extends State<LoginSimulationScreen> {
  final AuthService _auth = AuthService();
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();

  String _statusMessage = "Por favor, inicia sesión";
  bool _isLoggedIn = false;
  bool _isLoading = false;

  void _simularLogin() async {
    setState(() => _isLoading = true);

    bool success = await _auth.login(_userCtrl.text, _passCtrl.text);

    setState(() {
      _isLoading = false;
      if (success) {
        _isLoggedIn = true;
        _statusMessage = "¡Autenticado! Token JWT guardado en SecureStorage.";
      } else {
        _statusMessage = "Error: Credenciales incorrectas o servidor caído.";
      }
    });
  }

  void _pedirDatosPrivados() async {
    setState(() => _isLoading = true);
    String data = await _auth.getPrivateData();
    setState(() {
      _isLoading = false;
      _statusMessage = data;
    });
  }

  void _cerrarSesion() async {
    await _auth.logout();
    setState(() {
      _isLoggedIn = false;
      _userCtrl.clear();
      _passCtrl.clear();
      _statusMessage = "Sesión cerrada. Token eliminado.";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Simulación JWT"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              width: double.infinity,
              color: Colors.grey[200],
              child: Text(
                _statusMessage,
                style: TextStyle(
                  color:
                      _statusMessage.contains("Error") ||
                          _statusMessage.contains("DENEGADO")
                      ? Colors.red
                      : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),

            if (_isLoading) const CircularProgressIndicator(),

            if (!_isLoggedIn && !_isLoading) ...[
              TextField(
                controller: _userCtrl,
                decoration: const InputDecoration(
                  labelText: "Usuario",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _passCtrl,
                decoration: const InputDecoration(
                  labelText: "Contraseña",
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.login),
                label: const Text("SIMULAR LOGIN"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.blue[800],
                  foregroundColor: Colors.white,
                ),
                onPressed: _simularLogin,
              ),
            ],

            if (_isLoggedIn && !_isLoading) ...[
              const Icon(Icons.check_circle, color: Colors.green, size: 60),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.lock_open),
                label: const Text("CONSULTAR API PRIVADA (Enviar JWT)"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: _pedirDatosPrivados,
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.exit_to_app),
                label: const Text("Cerrar Sesión"),
                onPressed: _cerrarSesion,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
