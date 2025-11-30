import 'package:flutter/material.dart';
import 'package:proyecto_simple/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({super.key}); // <= Agregado Key

  @override
  State<LoginScreen> createState() => _LoginScreenState(); // <= Cambiado a State<LoginScreen>
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _selectedRole;
  bool _passwordVisible = false;
  bool _isLoading = false;

  void _validateAndLogin() async {
    String username = _usernameController.text;
    String password = _passwordController.text;

    if (username.isEmpty) {
      _showError('Por favor ingresa el usuario');
      return;
    }

    if (password.isEmpty) {
      _showError('Por favor ingresa la contraseña');
      return;
    }

    if (_selectedRole == null) {
      _showError('Por favor selecciona un rol');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final user = await AuthService.login(username, password, _selectedRole!);

    if (user != null) {
      Navigator.pushReplacementNamed(
        context,
        '/home',
        arguments: {
          'nombre': user['nombre'],
          'rol': user['rol'],
        },
      );
    } else {
      _showError('Usuario, contraseña o rol incorrectos');
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade700, Colors.blue.shade300],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.school,
                    size: 60,
                    color: Colors.blue,
                  ),
                ),
                SizedBox(height: 30),
                Text(
                  'Bienvenido a EduConnect',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 40),
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'Usuario',
                    hintText: 'Ingresa tu nombre de usuario',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: !_passwordVisible,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    hintText: 'Ingresa tu contraseña',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _passwordVisible ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _passwordVisible = !_passwordVisible;
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Selecciona tu rol:',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: [
                    ChoiceChip(
                      label: Text('Estudiante'),
                      selected: _selectedRole == 'Estudiante',
                      onSelected: (selected) {
                        setState(() {
                          _selectedRole = selected ? 'Estudiante' : null;
                        });
                      },
                    ),
                    ChoiceChip(
                      label: Text('Docente'),
                      selected: _selectedRole == 'Docente',
                      onSelected: (selected) {
                        setState(() {
                          _selectedRole = selected ? 'Docente' : null;
                        });
                      },
                    ),
                    ChoiceChip(
                      label: Text('Padre'),
                      selected: _selectedRole == 'Padre',
                      onSelected: (selected) {
                        setState(() {
                          _selectedRole = selected ? 'Padre' : null;
                        });
                      },
                    ),
                  ],
                ),
                SizedBox(height: 30),
                if (_isLoading)
                  CircularProgressIndicator()
                else
                  ElevatedButton(
                    onPressed: _validateAndLogin,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Iniciar Sesión',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}