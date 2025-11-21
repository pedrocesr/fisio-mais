import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/screens/chat/chat_dao.dart';
import 'package:fisio_mais_app/screens/chat/chat_room.dart';
import 'package:intl/intl.dart';

class Chats extends StatefulWidget {
  const Chats({Key? key}) : super(key: key);

  @override
  State<Chats> createState() => _ChatsState();
}

class _ChatsState extends State<Chats> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late User _user;
  bool _isLoading = true;
  String _errorMessage = '';
  bool _usingMockData = false;

  // Dados simulados de conversas
  final List<MockChat> _mockChats = [
    MockChat(
      userId: 'dr_luis_silva',
      userName: 'Dr. Luís Silva',
      profileUrl: 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=150&h=150&fit=crop&crop=face',
      lastMessage: 'Lembre-se de fazer os alongamentos hoje',
      lastMessageTime: DateTime.now().subtract(Duration(minutes: 30)),
      unreadCount: 0,
    ),
    MockChat(
      userId: 'dra_ana_souza',
      userName: 'Dra. Ana Souza',
      profileUrl: 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=150&h=150&fit=crop&crop=face',
      lastMessage: 'Como está se sentindo após os exercícios?',
      lastMessageTime: DateTime.now().subtract(Duration(hours: 2)),
      unreadCount: 1,
    ),
    MockChat(
      userId: 'dr_carlos_lima',
      userName: 'Dr. Carlos Lima',
      profileUrl: 'https://images.unsplash.com/photo-1582750433449-648ed127bb54?w=150&h=150&fit=crop&crop=face',
      lastMessage: 'Próxima sessão confirmada para sexta-feira',
      lastMessageTime: DateTime.now().subtract(Duration(hours: 5)),
      unreadCount: 0,
    ),
    MockChat(
      userId: 'dra_maria_oliveira',
      userName: 'Dra. Maria Oliveira',
      profileUrl: 'https://images.unsplash.com/photo-1594824947933-d0501ba2fe65?w=150&h=150&fit=crop&crop=face',
      lastMessage: 'Os exames chegaram, podemos analisar amanhã',
      lastMessageTime: DateTime.now().subtract(Duration(days: 1)),
      unreadCount: 2,
    ),
    MockChat(
      userId: 'dr_roberto_santos',
      userName: 'Dr. Roberto Santos',
      profileUrl: 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=150&h=150&fit=crop&crop=face',
      lastMessage: 'Continue com os exercícios de fortalecimento',
      lastMessageTime: DateTime.now().subtract(Duration(days: 2)),
      unreadCount: 0,
    ),
  ];

  Future<void> _getUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Usuário não está logado';
          _usingMockData = true;
        });
        return;
      }

      _user = user;

      // Tentar carregar do Firebase primeiro
      final chatDao = ChatDao(user.uid);
      final query = chatDao.getChatQuery();
      final snapshot = await query.once();
      final data = snapshot.snapshot.value;

      if (data == null) {
        // Se não há dados no Firebase, usar dados mock
        setState(() {
          _isLoading = false;
          _usingMockData = true;
          _errorMessage = '';
        });
        return;
      }

      setState(() {
        _isLoading = false;
        _usingMockData = false;
      });

    } catch (e) {
      print('❌ Erro ao carregar do Firebase: $e');
      // Em caso de erro, usar dados mock
      setState(() {
        _isLoading = false;
        _usingMockData = true;
        _errorMessage = 'Usando dados de demonstração';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _getUser();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Conversas',
            style: GoogleFonts.lato(
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.indigo[800],
          elevation: 0,
          actions: [
            if (_usingMockData)
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Icon(
                  Icons.sim_card_alert,
                  color: Colors.amber,
                  size: 20,
                ),
              ),
          ],
        ),
        body: _isLoading
            ? _buildLoading()
            : _usingMockData
            ? _buildMockChatList()
            : _buildFirebaseChatList(),
        floatingActionButton: _usingMockData
            ? FloatingActionButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Funcionalidade de nova conversa em desenvolvimento'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          backgroundColor: Colors.indigo[800],
          child: Icon(Icons.chat, color: Colors.white),
        )
            : null,
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Carregando conversas...'),
        ],
      ),
    );
  }

  Widget _buildMockChatList() {
    return Column(
      children: [
        if (_errorMessage.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.amber[50],
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.amber[800], size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage,
                    style: GoogleFonts.lato(
                      color: Colors.amber[800],
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: _mockChats.length,
            itemBuilder: (context, index) {
              final chat = _mockChats[index];
              return MockChatCard(chat: chat);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFirebaseChatList() {
    // Aqui você implementaria a lista real do Firebase
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_done, size: 64, color: Colors.green),
          SizedBox(height: 16),
          Text('Chats do Firebase'),
        ],
      ),
    );
  }
}

// Modelo para conversas simuladas
class MockChat {
  final String userId;
  final String userName;
  final String profileUrl;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  MockChat({
    required this.userId,
    required this.userName,
    required this.profileUrl,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
  });

  String get formattedTime {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(Duration(days: 1));

    if (lastMessageTime.isAfter(today)) {
      return DateFormat('HH:mm').format(lastMessageTime);
    } else if (lastMessageTime.isAfter(yesterday)) {
      return 'Ontem';
    } else {
      return DateFormat('dd/MM').format(lastMessageTime);
    }
  }
}

// Widget para card de chat simulado
class MockChatCard extends StatelessWidget {
  final MockChat chat;

  const MockChatCard({Key? key, required this.chat}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatRoom(
                    user2Id: chat.userId,
                    user2Name: chat.userName,
                    profileUrl: chat.profileUrl,
                  ),
                ),
              );
            },
            child: Row(
              children: [
                // Avatar
                Stack(
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(chat.profileUrl),
                      backgroundColor: Colors.grey[300],
                      radius: 28,
                    ),
                    if (chat.unreadCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            chat.unreadCount.toString(),
                            style: GoogleFonts.lato(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),

                // Informações da conversa
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat.userName,
                              style: GoogleFonts.lato(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            chat.formattedTime,
                            style: GoogleFonts.lato(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        chat.lastMessage,
                        style: GoogleFonts.lato(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}