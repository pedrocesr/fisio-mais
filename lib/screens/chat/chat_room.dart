import 'dart:async';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/ui/firebase_animated_list.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'message.dart';
import 'message_dao.dart';

class ChatRoom extends StatefulWidget {
  final String user2Id;
  final String user2Name;
  final String profileUrl;

  const ChatRoom({
    Key? key,
    required this.user2Id,
    required this.user2Name,
    required this.profileUrl,
  }) : super(key: key);

  @override
  State<ChatRoom> createState() => _ChatRoomState();
}

class _ChatRoomState extends State<ChatRoom> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Tornando estas variáveis nullable e gerenciando a inicialização
  User? _user;
  MessageDao? _messageDao;
  bool _usingMockData = false;

  late Future<void> _initializationFuture;

  // Mensagens mock para demonstração
  final List<Message> _mockMessages = [];
  final List<String> _mockResponses = [
    'Olá! Como você está se sentindo hoje?',
    'Continue com os exercícios que passamos na última sessão',
    'Os alongamentos estão ajudando?',
    'Lembre-se de fazer as séries completas',
    'Na próxima consulta vamos avaliar seu progresso',
    'Estou contente com sua evolução!',
    'Alguma dor ou desconforto para relatar?',
    'Mantenha a regularidade nos exercícios',
    'Vamos marcar uma nova avaliação para semana que vem',
    'Não se esqueça da postura durante os movimentos'
  ];

  // Função centralizada para inicializar todas as dependências assíncronas
  Future<void> _initializeDependencies() async {
    try {
      // 1. Obter o usuário logado
      final user = _auth.currentUser;
      if (user == null) {
        _initializeMockData();
        return;
      }
      _user = user;

      // 2. Tentar inicializar o MessageDao do Firebase
      _messageDao = MessageDao(user1: _user!.uid, user2: widget.user2Id);
      await _messageDao!.createGateWay();

      // Verificar se a consulta funciona
      final query = _messageDao!.getMessageQuery();
      await query.once().timeout(Duration(seconds: 5));

      setState(() {
        _usingMockData = false;
      });

    } catch (e) {
      print('❌ Erro ao inicializar Firebase: $e');
      // Em caso de erro, usar dados mock
      _initializeMockData();
    }
  }

  void _initializeMockData() {
    // Inicializar com algumas mensagens de exemplo baseadas no fisioterapeuta
    final now = DateTime.now();
    _mockMessages.addAll([
      Message(
        senderId: widget.user2Id,
        message: _getGreetingMessage(),
        time: now.subtract(Duration(hours: 2)).toUtc().toString(),
      ),
      Message(
        senderId: 'current_user',
        message: 'Olá doutor! Estou me sentindo melhor hoje',
        time: now.subtract(Duration(hours: 1)).toUtc().toString(),
      ),
      Message(
        senderId: widget.user2Id,
        message: 'Que ótimo! Continue com os exercícios de alongamento',
        time: now.subtract(Duration(minutes: 45)).toUtc().toString(),
      ),
      Message(
        senderId: 'current_user',
        message: 'As dores diminuíram bastante, obrigado!',
        time: now.subtract(Duration(minutes: 30)).toUtc().toString(),
      ),
    ]);

    setState(() {
      _usingMockData = true;
    });
  }

  String _getGreetingMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bom dia! Como acordou hoje?';
    if (hour < 18) return 'Boa tarde! Como está se sentindo?';
    return 'Boa noite! Como foi seu dia?';
  }

  String _getRandomResponse() {
    final random = Random();
    return _mockResponses[random.nextInt(_mockResponses.length)];
  }

  bool _canSendMessage() {
    return _messageController.text.isNotEmpty;
  }

  void _sendMessage() {
    if (_canSendMessage() && _user != null) {
      var currTime = DateTime.now().toUtc().toString();
      final userMessage = Message(
          message: _messageController.text,
          senderId: _user!.uid,
          time: currTime
      );

      if (_usingMockData) {
        // Adicionar à lista mock
        setState(() {
          _mockMessages.add(userMessage);
        });

        // Simular resposta automática após 1-3 segundos
        Future.delayed(Duration(seconds: 1 + Random().nextInt(2)), () {
          final responseMessage = Message(
            senderId: widget.user2Id,
            message: _getRandomResponse(),
            time: DateTime.now().toUtc().toString(),
          );
          setState(() {
            _mockMessages.add(responseMessage);
          });

          // Auto-scroll para a nova mensagem
          _scrollToBottom();
        });

      } else if (_messageDao != null) {
        // Enviar para Firebase
        _messageDao!.saveMessage(userMessage);
      }

      _messageController.clear();
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _initializationFuture = _initializeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initializationFuture,
      builder: (context, snapshot) {
        // Estado de Carregamento
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Sucesso: Renderizar a Sala de Chat completa
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(widget.profileUrl),
                  backgroundColor: Colors.grey[300],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user2Name.length > 15
                            ? '${widget.user2Name.substring(0, 15)}...'
                            : widget.user2Name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_usingMockData)
                        Text(
                          'Demonstração',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              if (_usingMockData)
                Tooltip(
                  message: 'Modo de demonstração',
                  child: Icon(
                    Icons.sim_card_alert,
                    color: Colors.amber,
                    size: 20,
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.call, color: Colors.white.withOpacity(0.7)),
                onPressed: () {
                  _showComingSoonSnackbar(context, 'Chamada de voz');
                },
              ),
              IconButton(
                icon: Icon(Icons.videocam, color: Colors.white.withOpacity(0.7)),
                onPressed: () {
                  _showComingSoonSnackbar(context, 'Chamada de vídeo');
                },
              ),
            ],
            backgroundColor: Colors.indigo[800],
          ),

          body: Column(
            children: [
              if (_usingMockData)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  color: Colors.amber[50],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info, color: Colors.amber[800], size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Modo de demonstração - Mensagens simuladas',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber[800],
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _getMessageList(),
              ),
            ],
          ),

          bottomSheet: Container(
            color: Colors.white,
            child: SafeArea(
              child: SizedBox(
                height: 70,
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.attach_file, color: Colors.grey[600]),
                      onPressed: () {
                        _showComingSoonSnackbar(context, 'Anexar arquivo');
                      },
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          color: Colors.grey[100],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.insert_emoticon, color: Colors.grey[500]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _messageController,
                                keyboardType: TextInputType.text,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: 'Digite uma mensagem...',
                                  hintStyle: TextStyle(color: Colors.grey[600]),
                                ),
                                onSubmitted: (_) => _sendMessage(),
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.send,
                                  color: _canSendMessage() ? Colors.indigo[600] : Colors.grey[400]
                              ),
                              onPressed: _canSendMessage() ? _sendMessage : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showComingSoonSnackbar(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Em breve!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _getMessageList() {
    if (_usingMockData) {
      return ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 70.0),
        itemCount: _mockMessages.length,
        itemBuilder: (context, index) {
          final message = _mockMessages[index];
          final isMe = message.senderId == _user?.uid || message.senderId == 'current_user';

          return MessageWidget(
            message: message.message,
            time: message.time,
            isMe: isMe,
          );
        },
      );
    }

    // Firebase
    return Padding(
      padding: const EdgeInsets.only(bottom: 70.0),
      child: FirebaseAnimatedList(
        controller: _scrollController,
        query: _messageDao!.getMessageQuery(),
        itemBuilder: (context, snapshot, animation, index) {
          final json = snapshot.value as Map<dynamic, dynamic>;
          final message = Message.fromJson(json);
          final isMe = message.senderId == _user!.uid;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToBottom();
          });

          return MessageWidget(
            message: message.message,
            time: message.time,
            isMe: isMe,
          );
        },
      ),
    );
  }
}

class MessageWidget extends StatelessWidget {
  final String message;
  final String time;
  final bool isMe;

  const MessageWidget({
    Key? key,
    required this.message,
    required this.time,
    required this.isMe,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            Icon(Icons.account_circle, color: Colors.grey[400], size: 16),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              margin: EdgeInsets.fromLTRB(isMe ? 40 : 4, 4, isMe ? 4 : 40, 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(15),
                  topRight: const Radius.circular(15),
                  bottomLeft: isMe ? const Radius.circular(15) : Radius.zero,
                  bottomRight: isMe ? Radius.zero : const Radius.circular(15),
                ),
                color: isMe ? Colors.indigo[500] : Colors.grey[200],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 15,
                      color: isMe ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(time),
                    style: TextStyle(
                      fontSize: 10,
                      color: isMe ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe)
            Icon(Icons.account_circle, color: Colors.indigo[200], size: 16),
        ],
      ),
    );
  }

  String _formatTime(String timeString) {
    try {
      final time = DateTime.parse(timeString).toLocal();
      return DateFormat('HH:mm').format(time);
    } catch (e) {
      return '--:--';
    }
  }
}