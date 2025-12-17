import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  final String myPhoneNumber;
  final String myStatus;
  final Color myStatusColor;

  const HomeScreen({
    super.key,
    required this.myPhoneNumber,
    required this.myStatus,
    required this.myStatusColor,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final TextEditingController _subnickController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  
  String _displayName = '';
  String _currentSubnick = '< Digite uma mensagem pessoal aqui >';
  String _currentStatus = 'Online';
  Color _currentStatusColor = Colors.green;
  Color _subnickColor = Colors.blue;
  File? _profileImage;
  
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  final List<Map<String, dynamic>> _contacts = [
    {'name': 'João do Caminhão', 'phone': '11988887777', 'status': 'Ocupado', 'color': Colors.red, 'subnick': 'Partiu viagem! 🚚', 'music': 'Zezé Di Camargo - No Dia em que Saí de Casa', 'vouches': 5},
    {'name': 'Maria (da facul)', 'phone': '11977776666', 'status': 'Online', 'color': Colors.green, 'subnick': 'Estudando... 📚', 'music': null, 'vouches': 1},
    {'name': 'Tio do Zap', 'phone': '11999998888', 'status': 'Offline', 'color': Colors.grey, 'subnick': '', 'music': null, 'vouches': 0},
  ];

  @override
  void initState() {
    super.initState();
    _displayName = widget.myPhoneNumber;
    _currentStatus = widget.myStatus;
    _currentStatusColor = widget.myStatusColor;
    _loadSavedData();
    _initNotifications();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _displayName = prefs.getString('display_name') ?? widget.myPhoneNumber;
      _currentSubnick = prefs.getString('subnick') ?? '< Digite uma mensagem pessoal aqui >';
      _subnickColor = Color(prefs.getInt('subnick_color') ?? Colors.blue.value);
      String? imagePath = prefs.getString('profile_image_path');
      if (imagePath != null && !kIsWeb) {
        _profileImage = File(imagePath);
      }
      
      for (var contact in _contacts) {
        String phone = contact['phone'] as String;
        if (prefs.getBool('vouched_\$phone') ?? false) {
          contact['userVouched'] = true;
        }
      }
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('display_name', _displayName);
    await prefs.setString('subnick', _currentSubnick);
    await prefs.setInt('subnick_color', _subnickColor.value);
    if (_profileImage != null) {
      await prefs.setString('profile_image_path', _profileImage!.path);
    }
  }

  Future<void> _initNotifications() async {
    if (!kIsWeb) {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const InitializationSettings initializationSettings =
          InitializationSettings(android: initializationSettingsAndroid);
      await _notificationsPlugin.initialize(initializationSettings);
    }
  }

  Future<void> _pickProfileImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
      _saveData();
    }
  }

  Future<void> _showNotification(String name) async {
    if (_currentStatus == 'Ocupado') return; // Bloqueia notificações no modo Ocupado

    if (kIsWeb) {
      _showWebToast(name);
    } else {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails('msnbr_online', 'MSNBR Online',
              importance: Importance.max, priority: Priority.high);
      const NotificationDetails platformChannelSpecifics =
          NotificationDetails(android: androidPlatformChannelSpecifics);
      await _notificationsPlugin.show(
        0,
        'MSN Messenger BR',
        '\$name acabou de entrar.',
        platformChannelSpecifics,
      );
    }
  }

  void _showWebToast(String name) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F7FF),
              border: Border.all(color: Colors.blue, width: 1),
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person, color: Color(0xFF0078D7)),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const Text('Acabou de entrar.', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 3), () => overlayEntry.remove());
  }

  Future<void> _playOnlineSound() async {
    if (_currentStatus == 'Ocupado') return; // Não toca som se estiver Ocupado
    try {
      await _audioPlayer.play(AssetSource('sounds/online.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som: \$e");
    }
  }

  void _showAddContactDialog() {
    final TextEditingController contactPhoneController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Adicionar Contato'),
          content: TextField(
            controller: contactPhoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Número do Telefone',
              hintText: '(00) 00000-0000',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (contactPhoneController.text.isNotEmpty) {
                  String name = contactPhoneController.text;
                  setState(() {
                    _contacts.add({
                      'name': name,
                      'phone': name,
                      'status': 'Online',
                      'color': Colors.green,
                      'subnick': '',
                      'music': null,
                      'vouches': 0,
                    });
                  });
                  _playOnlineSound();
                  _showNotification(name);
                  Navigator.pop(context);
                }
              },
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );
  }

  void _editName() {
    _nameController.text = _displayName;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Nome de Exibição'),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Como você quer ser chamado?'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              setState(() {
                _displayName = _nameController.text.isEmpty 
                    ? widget.myPhoneNumber 
                    : _nameController.text;
              });
              _saveData();
              Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _editSubnick() {
    _subnickController.text = _currentSubnick == '< Digite uma mensagem pessoal aqui >' ? '' : _currentSubnick;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Mensagem Pessoal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _subnickController, autofocus: true),
            const SizedBox(height: 20),
            const Text('Escolha uma cor:'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: [Colors.blue, Colors.red, Colors.green, Colors.orange, Colors.purple, Colors.pink].map((color) {
                return GestureDetector(
                  onTap: () {
                    setState(() => _subnickColor = color);
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _subnickColor == color ? Colors.black : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSubnick = _subnickController.text.isEmpty 
                    ? '< Digite uma mensagem pessoal aqui >' 
                    : _subnickController.text;
              });
              _saveData();
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _changeStatusMenu() {
    final List<Map<String, dynamic>> statusOptions = [
      {'name': 'Online', 'color': Colors.green},
      {'name': 'Ocupado', 'color': Colors.red},
      {'name': 'Ausente', 'color': Colors.orange},
      {'name': 'Invisível', 'color': Colors.grey},
      {'name': 'Sair', 'color': Colors.black},
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Wrap(
          children: statusOptions.map((opt) {
            return ListTile(
              leading: Icon(Icons.circle, color: opt['color'], size: 16),
              title: Text(opt['name']),
              onTap: () {
                if (opt['name'] == 'Sair') {
                  Navigator.of(context).pop();
                  Navigator.of(this.context).pushReplacementNamed('/');
                } else {
                  setState(() {
                    _currentStatus = opt['name'];
                    _currentStatusColor = opt['color'];
                  });
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        );
      },
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _subnickController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onlineContacts = _contacts.where((c) => c['status'] != 'Offline').toList();
    final offlineContacts = _contacts.where((c) => c['status'] == 'Offline').toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE0EEF9),
        title: Row(
          children: [
            const Hero(tag: 'logo', child: Icon(Icons.person, color: Color(0xFF0078D7), size: 30)),
            const SizedBox(width: 10),
            Text(_displayName, style: const TextStyle(fontSize: 14, color: Color(0xFF004B8D))),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.person_add, color: Color(0xFF0078D7)), onPressed: _showAddContactDialog),
          IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFF0F7FF),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => SimpleDialog(
                        title: const Text('Foto de Perfil'),
                        children: [
                          SimpleDialogOption(
                            onPressed: () {
                              Navigator.pop(context);
                              _pickProfileImage();
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.image, color: Colors.blue),
                                SizedBox(width: 10),
                                Text('Mudar Foto'),
                              ],
                            ),
                          ),
                          SimpleDialogOption(
                            onPressed: () {
                              Navigator.pop(context);
                              _changeStatusMenu();
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.circle, color: Colors.green),
                                SizedBox(width: 10),
                                Text('Mudar Status'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Stack(
                    children: [
                      Container(
                        width: 75,
                        height: 75,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blue, width: 2),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: _profileImage != null && !kIsWeb
                              ? Image.file(_profileImage!, fit: BoxFit.cover)
                              : Image.network(
                                  'https://via.placeholder.com/150/0078D7/FFFFFF?text=MSN',
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: _currentStatusColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _editName,
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                _displayName, 
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text('(\$_currentStatus)', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            const Icon(Icons.edit, size: 12, color: Colors.blue),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _editSubnick,
                        child: Text(
                          _currentSubnick,
                          style: TextStyle(
                            fontStyle: FontStyle.italic, 
                            color: _subnickColor, 
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: const [
                          Icon(Icons.music_note, size: 14, color: Colors.green),
                          SizedBox(width: 4),
                          Text('O que estou ouvindo...', style: TextStyle(fontSize: 11, color: Colors.green)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Pesquisar contatos...',
                prefixIcon: const Icon(Icons.search, size: 18),
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                _buildCategory('Disponível (\${onlineContacts.length})'),
                ...onlineContacts.map((c) => _buildContact(c)).toList(),
                _buildCategory('Offline (\${offlineContacts.length})'),
                ...offlineContacts.map((c) => _buildContact(c)).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[100],
      child: Row(
        children: [
          const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey),
          const SizedBox(width: 4),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildContact(Map<String, dynamic> contact) {
    bool isOffline = contact['status'] == 'Offline';
    bool isVerified = (contact['vouches'] ?? 0) >= 3;

    return ListTile(
      dense: true,
      leading: Stack(
        children: [
          Opacity(
            opacity: isOffline ? 0.5 : 1.0,
            child: Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.person, size: 25, color: Colors.grey),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Icon(Icons.circle, color: contact['color'], size: 10),
          ),
        ],
      ),
      title: Row(
        children: [
          Text(
            contact['name'],
            style: TextStyle(
              color: isOffline ? Colors.grey : Colors.black,
              fontWeight: isOffline ? FontWeight.normal : FontWeight.bold,
              fontSize: 13,
            ),
          ),
          if (isVerified)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Tooltip(
                message: 'Contato Verificado pela Comunidade',
                child: Icon(Icons.check_circle, color: Colors.green, size: 14),
              ),
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (contact['subnick'].isNotEmpty)
            Text(contact['subnick'], overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
          if (contact['music'] != null)
            Row(
              children: [
                const Icon(Icons.music_note, size: 12, color: Colors.green),
                const SizedBox(width: 4),
                Expanded(child: Text(contact['music'], style: const TextStyle(fontSize: 10, color: Colors.green), overflow: TextOverflow.ellipsis)),
              ],
            ),
        ],
      ),
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              contactName: contact['name'],
              contactPhone: contact['phone'],
              initialVouches: contact['vouches'] ?? 0,
              isOcupado: _currentStatus == 'Ocupado',
            ),
          ),
        );
        _loadSavedData();
      },
    );
  }
}
