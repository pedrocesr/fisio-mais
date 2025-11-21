import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/firestore_data/appointment_history_list.dart';
import 'package:fisio_mais_app/globals.dart';
import 'package:image_picker/image_picker.dart';

// Importa a tela de configurações traduzida
import 'package:fisio_mais_app/screens/ajustes.dart';

class MeuPerfil extends StatefulWidget {
  const MeuPerfil({Key? key}) : super(key: key);

  @override
  State<MeuPerfil> createState() => _MeuPerfilState();
}

class _MeuPerfilState extends State<MeuPerfil> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late User user;
  final FirebaseStorage storage = FirebaseStorage.instance;

  // detalhes
  String? email;
  String? name;
  String? phone;
  String? bio;
  String? specialization;
  // foto de perfil padrão
  String image =
      'https://cdn.icon-icons.com/icons2/1378/PNG/512/avatardefault_92824.png';

  bool _isUploading = false;

  Future<void> _getUser() async {
    user = _auth.currentUser!;

    // Busca na coleção 'doctor' ou 'patient'
    DocumentSnapshot snap = await FirebaseFirestore.instance
        .collection(isDoctor ? 'doctor' : 'patient')
        .doc(user.uid)
        .get();

    if (snap.exists && snap.data() != null) {
      var snapshot = snap.data() as Map<String, dynamic>;
      setState(() {
        email = snapshot['email'];
        name = snapshot['name'];
        phone = snapshot['phone'];
        bio = snapshot['bio'];
        image = snapshot['profilePhoto'] ?? image;
        specialization = snapshot['specialization'];
      });
      print(snap.data());
    } else {
      print("Documento do usuário não encontrado ou nulo.");
    }
  }

  @override
  void initState() {
    super.initState();
    _getUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: NotificationListener<OverscrollIndicatorNotification>(
          onNotification: (OverscrollIndicatorNotification overscroll) {
            overscroll.disallowIndicator();
            return true;
          },
          child: CustomScrollView(
            physics: const ClampingScrollPhysics(),
            slivers: [
              // Header com gradiente e foto de perfil
              SliverToBoxAdapter(
                child: Container(
                  height: MediaQuery.of(context).size.height / 3.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.indigo[800]!,
                        Colors.purple[700]!,
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Botão de configurações
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.settings,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const UserConfig(),
                                ),
                              ).then((value) {
                                _getUser();
                                setState(() {});
                              });
                            },
                          ),
                        ),
                      ),
                      // Foto de perfil centralizada
                      Positioned(
                        bottom: -60,
                        left: MediaQuery.of(context).size.width / 2 - 70,
                        child: Stack(
                          children: [
                            // Container de fundo para a borda
                            Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                            ),
                            // Foto de perfil com loading
                            Positioned(
                              top: 5,
                              left: 5,
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                ),
                                child: _isUploading
                                    ? Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
                                    ),
                                  ),
                                )
                                    : InkWell(
                                  onTap: () {
                                    _showSelectionDialog(context);
                                  },
                                  child: ClipOval(
                                    child: Image.network(
                                      image,
                                      fit: BoxFit.cover,
                                      loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Center(
                                          child: CircularProgressIndicator(
                                            value: loadingProgress.expectedTotalBytes != null
                                                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                                : null,
                                          ),
                                        );
                                      },
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Icon(
                                            Icons.person,
                                            size: 60,
                                            color: Colors.grey,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Ícone de câmera para indicar que é clicável
                            if (!_isUploading)
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.indigo[600],
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Espaço para a foto de perfil
              const SliverToBoxAdapter(
                child: SizedBox(height: 80),
              ),

              // Nome e especialização
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    Text(
                      name ?? 'Nome Não Adicionado',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey[900],
                      ),
                    ),
                    if (specialization != null && specialization!.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.indigo[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          specialization!,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.indigo[800],
                          ),
                        ),
                      ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),

              // Informações de contato
              SliverToBoxAdapter(
                child: _buildInfoCard(
                  title: 'Informações de Contato',
                  children: [
                    _buildInfoItem(
                      icon: Icons.email_rounded,
                      iconColor: Colors.red[600]!,
                      title: 'Email',
                      value: email ?? 'Não Adicionado',
                    ),
                    const SizedBox(height: 20),
                    _buildInfoItem(
                      icon: Icons.phone_rounded,
                      iconColor: Colors.blue[600]!,
                      title: 'Telefone',
                      value: phone ?? 'Não Adicionado',
                    ),
                  ],
                ),
              ),

              // Biografia
              SliverToBoxAdapter(
                child: _buildInfoCard(
                  title: 'Biografia',
                  children: [
                    Text(
                      bio ?? 'Não Adicionado',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              // Histórico de Consultas
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green[50],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.history_rounded,
                              color: Colors.green[600],
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            "Histórico de Consultas",
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[900],
                            ),
                          ),
                          const Spacer(),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.indigo[50],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const HistoricoConsultas(),
                                  ),
                                );
                              },
                              child: Text(
                                'Ver todos',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.indigo[600],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        height: MediaQuery.of(context).size.height / 3,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.grey[200]!,
                            width: 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: const HistoricoConsultas(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[900],
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[900],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // CORREÇÃO: Função para selecionar imagem
  Future<void> selectOrTakePhoto(ImageSource imageSource) async {
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: imageSource,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (file != null) {
        setState(() {
          _isUploading = true;
        });

        final Uint8List imageBytes = await file.readAsBytes();

        // Faz upload da imagem
        await uploadFile(imageBytes, file.name);

      } else {
        print('Nenhuma foto foi selecionada');
      }
    } catch (e) {
      print('Erro ao selecionar imagem: $e');
      setState(() {
        _isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao selecionar imagem: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // CORREÇÃO: Diálogo para selecionar a opção da foto
  Future<void> _showSelectionDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Selecionar foto',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                _buildDialogOption(
                  text: 'Da galeria',
                  icon: Icons.photo_library_rounded,
                  onPressed: () {
                    Navigator.pop(context); // Fecha o diálogo primeiro
                    selectOrTakePhoto(ImageSource.gallery);
                  },
                ),
                const SizedBox(height: 12),
                _buildDialogOption(
                  text: 'Tirar uma foto',
                  icon: Icons.camera_alt_rounded,
                  onPressed: () {
                    Navigator.pop(context); // Fecha o diálogo primeiro
                    selectOrTakePhoto(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Cancelar',
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogOption({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.indigo[600]),
        title: Text(
          text,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
          ),
        ),
        onTap: onPressed,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // CORREÇÃO: Upload da imagem
  Future<void> uploadFile(Uint8List img, String fileName) async {
    try {
      // Nome único para o arquivo para evitar cache
      final String destination = 'profile_photos/${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final Reference ref = storage.ref(destination);
      final UploadTask uploadTask = ref.putData(img);

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      print('URL da imagem: $downloadUrl');

      // CORREÇÃO: Atualiza o Firestore primeiro
      await FirebaseFirestore.instance
          .collection(isDoctor ? 'doctor' : 'patient')
          .doc(user.uid)
          .set({
        'profilePhoto': downloadUrl,
      }, SetOptions(merge: true));

      // Atualiza a coleção geral de usuários
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'profilePhoto': downloadUrl,
      }, SetOptions(merge: true));

      // CORREÇÃO: Atualiza o estado APÓS salvar no Firestore
      setState(() {
        image = downloadUrl;
        _isUploading = false;
      });

      print("Upload concluído!");

      // Mostrar mensagem de sucesso
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto de perfil atualizada com sucesso!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

    } catch (e) {
      print('Erro no upload: $e');

      // Reverter o estado de loading em caso de erro
      setState(() {
        _isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao atualizar foto: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}