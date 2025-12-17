/**
 * © cmdesenvolvimento
 * Site: https://cmdesenvolvimento-5b6eb.web.app/
 */
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'home_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _phoneController = TextEditingController();
  String _selectedStatus = 'Online';
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<Map<String, dynamic>> _statusOptions = [
    {'name': 'Online', 'color': Colors.green, 'icon': Icons.check_circle},
    {'name': 'Ocupado', 'color': Colors.red, 'icon': Icons.remove_circle},
    {'name': 'Ausente', 'color': Colors.orange, 'icon': Icons.access_time},
    {'name': 'Invisível', 'color': Colors.grey, 'icon': Icons.visibility_off},
  ];

  Future<void> _playLoginSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/online.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som: \$e. Certifique-se de que assets/sounds/online.mp3 existe.");
    }
  }

  void _login() {
    if (_phoneController.text.isNotEmpty) {
      _playLoginSound();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => HomeScreen(
            myPhoneNumber: _phoneController.text,
            myStatus: _selectedStatus,
            myStatusColor: _statusOptions.firstWhere((e) => e['name'] == _selectedStatus)['color'],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, digite seu número.')),
      );
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(8.0),
        color: Colors.transparent,
        child: const Text(
          '© cmdesenvolvimento',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0EEF9), Color(0xFFFFFFFF)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Hero(
                  tag: 'logo',
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.person, size: 100, color: Color(0xFF0078D7)),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Icon(Icons.person, size: 70, color: Color(0xFF8DC63F)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'MSN Messenger BR',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF004B8D),
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: 300,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Número do Celular:', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: '(00) 00000-0000',
                          isDense: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 300,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                      DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        decoration: InputDecoration(
                          isDense: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.8),
                        ),
                        items: _statusOptions.map((status) {
                          return DropdownMenuItem<String>(
                            value: status['name'],
                            child: Row(
                              children: [
                                Icon(status['icon'], color: status['color'], size: 16),
                                const SizedBox(width: 10),
                                Text(status['name']),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedStatus = val!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0078D7),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(200, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  child: const Text('Entrar', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
