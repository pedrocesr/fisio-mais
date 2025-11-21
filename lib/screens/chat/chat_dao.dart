import 'package:firebase_database/firebase_database.dart';

class ChatDao {
  late DatabaseReference _chatRef;
  final String yourId;

  ChatDao(this.yourId) {
    print('🔍 Inicializando ChatDao para usuário: $yourId');

    _chatRef = FirebaseDatabase.instance.ref('users').child(yourId);

    print('✅ ChatDao inicializado. Path: ${_chatRef.path}');
  }

  Query getChatQuery() {
    print('🔍 getChatQuery chamado. Path: ${_chatRef.path}');
    return _chatRef;
  }
}