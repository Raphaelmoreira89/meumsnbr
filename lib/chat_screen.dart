import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatMessage {
  final String text;
  final File? image;
  final bool isNudge;
  final bool isMe;
  final String sender;

  ChatMessage({this.text = '', this.image, this.isNudge = false, this.isMe = true, required this.sender});
}

class ChatScreen extends StatefulWidget {
  final String contactName;
  final String contactPhone;
  final int initialVouches;
  final bool isOcupado;

  const ChatScreen({
    super.key, 
    required this.contactName, 
    required this.contactPhone,
    this.initialVouches = 0,
    this.isOcupado = false,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  late AnimationController _shakeController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ImagePicker _picker = ImagePicker();
  
  bool _hasVouched = false;
  late int _currentVouches;
  String _myDisplayName = "Você";

  final Map<String, String> _emoticons = {
    ':)': '😊',
    ':(': '🙁',
    ':P': '😛',
    ':D': '😃',
    ';)': '😉',
    '(H)': '😎',
    '(A)': '😇',
    '(L)': '❤️',
    '(U)': '💔',
  };

  @override
  void initState() {
    super.initState();
    _currentVouches = widget.initialVouches;
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _loadMyName();
    _checkIfVouched();
    
    // Mensagem de boas vindas retrô
    _messages.add(ChatMessage(
      text: "Nunca forneça sua senha ou número de cartão de crédito em uma conversa de mensagens instantâneas.", 
      sender: "Sistema", 
      isMe: false
    ));
  }

  Future<void> _loadMyName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _myDisplayName = prefs.getString('display_name') ?? "Você";
    });
  }

  Future<void> _checkIfVouched() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _hasVouched = prefs.getBool('vouched_\${widget.contactPhone}') ?? false;
    });
  }

  Future<void> _toggleVouch() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_hasVouched) {
        _hasVouched = false;
        _currentVouches--;
      } else {
        _hasVouched = true;
        _currentVouches++;
      }
      prefs.setBool('vouched_\${widget.contactPhone}', _hasVouched);
    });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playNudgeSound() async {
    if (widget.isOcupado) return;
    try {
      await _audioPlayer.play(AssetSource('sounds/nudge.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som: \$e");
    }
  }

  void _sendNudge() {
    setState(() {
      _messages.add(ChatMessage(sender: "Sistema", text: "Você acabou de enviar um Chamar Atenção!", isNudge: true));
    });
    _playNudgeSound();
    if (!widget.isOcupado) HapticFeedback.vibrate();
    _shakeController.forward(from: 0.0);
  }

  String _replaceEmoticons(String text) {
    String newText = text;
    _emoticons.forEach((key, value) {
      newText = newText.replaceAll(key, value);
      newText = newText.replaceAll(key.toLowerCase(), value);
    });
    return newText;
  }

  void _sendMessage() {
    if (_messageController.text.isNotEmpty) {
      String processedText = _replaceEmoticons(_messageController.text);
      setState(() {
        _messages.add(ChatMessage(sender: _myDisplayName, text: processedText));
        _messageController.clear();
      });
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _messages.add(ChatMessage(sender: _myDisplayName, image: File(pickedFile.path)));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isVerified = _currentVouches >= 3;

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final double offset = sin(_shakeController.value * pi * 10.0) * 10.0;
        return Transform.translate(
          offset: Offset(offset, offset),
          child: child,
        );
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 1,
          backgroundColor: const Color(0xFFE0EEF9),
          title: Row(
            children: [
              const Icon(Icons.chat_bubble_outline, size: 20, color: Color(0xFF004B8D)),
              const SizedBox(width: 8),
              Flexible(child: Text(widget.contactName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF004B8D)))),
              if (isVerified)
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.check_circle, color: Colors.green, size: 14),
                ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(_hasVouched ? Icons.verified : Icons.verified_outlined, 
                  color: _hasVouched ? Colors.green : Colors.blueGrey, size: 20),
              onPressed: _toggleVouch,
            ),
            IconButton(
              icon: const Icon(Icons.vibration, color: Colors.orange, size: 20),
              onPressed: _sendNudge,
            ),
          ],
        ),
        body: Column(
          children: [
            // Banner de Status
            if (widget.isOcupado)
              Container(
                color: Colors.orange[50],
                padding: const EdgeInsets.symmetric(vertical: 4),
                width: double.infinity,
                child: const Text('Modo Ocupado: Silencioso', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Colors.orange)),
              ),
            
            // Área de Mensagens com fundo gradiente leve
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFF7FBFF), Colors.white],
                  ),
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    
                    if (msg.sender == "Sistema") {
                      return Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Text(
                            msg.text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11, 
                              color: msg.isNudge ? Colors.red : Colors.grey[600],
                              fontWeight: msg.isNudge ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "\${msg.sender} diz:",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Color(0xFF004B8D),
                            ),
                          ),
                          const SizedBox(height: 2),
                          if (msg.image != null)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Image.file(msg.image!, width: 180),
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                msg.text,
                                style: const TextStyle(fontSize: 14, color: Colors.black87),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            
            const Divider(height: 1, color: Color(0xFFB0C4DE)),
            
            // Barra de Ferramentas Retrô
            Container(
              height: 35,
              color: const Color(0xFFE0EEF9),
              child: Row(
                children: [
                  _toolIcon(Icons.format_bold, Colors.black54),
                  _toolIcon(Icons.format_italic, Colors.black54),
                  _toolIcon(Icons.format_color_text, Colors.black54),
                  const VerticalDivider(width: 1, indent: 8, endIndent: 8),
                  _toolIcon(Icons.emoji_emotions, Colors.blue, onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Use códigos: :) :D :P ;) (L) (H)")));
                  }),
                  _toolIcon(Icons.image, Colors.blue, onTap: _pickImage),
                  _toolIcon(Icons.vibration, Colors.orange, onTap: _sendNudge),
                ],
              ),
            ),
            
            // Campo de Escrita Clássico
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.white,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFB0C4DE)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: TextField(
                        controller: _messageController,
                        maxLines: 3,
                        minLines: 1,
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          border: InputBorder.none,
                          hintText: 'Digite aqui...',
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _sendMessage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE0EEF9),
                      foregroundColor: const Color(0xFF004B8D),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: const BorderSide(color: Color(0xFFB0C4DE)),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Text('Enviar', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            // Rodapé decorativo
            Container(height: 20, color: const Color(0xFFE0EEF9)),
          ],
        ),
      ),
    );
  }

  Widget _toolIcon(IconData icon, Color color, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
