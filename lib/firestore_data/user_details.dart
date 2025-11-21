import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:fisio_mais_app/globals.dart';

class UserDetails extends StatefulWidget {
  const UserDetails({Key? key}) : super(key: key);

  @override
  State<UserDetails> createState() => _UserDetailsState();
}

class _UserDetailsState extends State<UserDetails> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;
  late User user;

  // Controladores para os campos de texto
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _birthDateController = TextEditingController();

  // Variáveis para os dados
  String? email;
  String? name;
  String? phone;
  String? bio;
  String? address;
  String? birthDate;
  String? specialization;
  String image = 'https://cdn.icon-icons.com/icons2/1378/PNG/512/avatardefault_92824.png';

  bool _isLoading = true;
  bool _isUploading = false;
  bool _hasImageError = false;

  @override
  void initState() {
    super.initState();
    _getUser();
  }

  Future<void> _getUser() async {
    try {
      user = _auth.currentUser!;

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
          address = snapshot['address'];
          birthDate = snapshot['birthDate'];
          image = snapshot['profilePhoto'] ?? image;
          specialization = snapshot['specialization'];

          // Preenche os controladores
          _nameController.text = name ?? '';
          _phoneController.text = phone ?? '';
          _bioController.text = bio ?? '';
          _addressController.text = address ?? '';
          _birthDateController.text = birthDate ?? '';

          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Erro ao carregar usuário: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Função para validar se é uma imagem
  bool _isValidImage(Uint8List bytes) {
    if (bytes.length < 8) return false;

    // Verifica headers de imagens comuns
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return true;

    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E &&
        bytes[3] == 0x47 && bytes[4] == 0x0D && bytes[5] == 0x0A &&
        bytes[6] == 0x1A && bytes[7] == 0x0A) return true;

    // WebP: RIFF .... WEBP
    if (bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 &&
        bytes[3] == 0x46 && bytes[8] == 0x57 && bytes[9] == 0x45 &&
        bytes[10] == 0x42 && bytes[11] == 0x50) return true;

    return false;
  }

  // Função para selecionar imagem
  Future<void> _selectImage() async {
    final ImagePicker picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text('Escolher da Galeria', style: GoogleFonts.poppins()),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text('Tirar Foto', style: GoogleFonts.poppins()),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (file != null) {
        // Verifica o tipo do arquivo pelo nome
        if (!file.name.toLowerCase().endsWith('.jpg') &&
            !file.name.toLowerCase().endsWith('.jpeg') &&
            !file.name.toLowerCase().endsWith('.png') &&
            !file.name.toLowerCase().endsWith('.webp')) {
          _showErrorDialog('Tipo de arquivo inválido',
              'Por favor, selecione uma imagem nos formatos JPG, JPEG ou PNG.');
          return;
        }

        setState(() {
          _isUploading = true;
          _hasImageError = false;
        });

        final Uint8List imageBytes = await file.readAsBytes();

        // Valida se é realmente uma imagem
        if (!_isValidImage(imageBytes)) {
          setState(() {
            _isUploading = false;
            _hasImageError = true;
          });

          _showErrorDialog('Arquivo corrompido',
              'O arquivo selecionado não é uma imagem válida. Por favor, tente com outra imagem.');
          return;
        }

        await _uploadImage(imageBytes, file.name);
      }
    } catch (e) {
      print('Erro ao selecionar imagem: $e');
      setState(() {
        _isUploading = false;
        _hasImageError = true;
      });

      _showErrorDialog('Erro ao selecionar imagem',
          'Ocorreu um erro ao selecionar a imagem. Por favor, tente novamente.');
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title, style: GoogleFonts.poppins()),
          content: Text(message, style: GoogleFonts.poppins()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK', style: GoogleFonts.poppins(color: Colors.indigo[600])),
            ),
          ],
        );
      },
    );
  }

  Future<void> _uploadImage(Uint8List img, String fileName) async {
    try {
      final String destination = 'profile_photos/${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference ref = storage.ref(destination);

      // Configura metadata para imagem
      final SettableMetadata metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'uploadedBy': user.uid,
          'uploadedAt': DateTime.now().toString(),
        },
      );

      final UploadTask uploadTask = ref.putData(img, metadata);

      // Monitora o progresso
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        double progress = snapshot.bytesTransferred / snapshot.totalBytes;
        print('Progresso do upload: ${(progress * 100).toStringAsFixed(1)}%');
      });

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      print('Upload concluído. URL: $downloadUrl');

      // Atualiza no Firestore
      await FirebaseFirestore.instance
          .collection(isDoctor ? 'doctor' : 'patient')
          .doc(user.uid)
          .set({
        'profilePhoto': downloadUrl,
      }, SetOptions(merge: true));

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'profilePhoto': downloadUrl,
      }, SetOptions(merge: true));

      setState(() {
        image = downloadUrl;
        _isUploading = false;
        _hasImageError = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto de perfil atualizada com sucesso!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

    } catch (e) {
      print('Erro no upload: $e');
      setState(() {
        _isUploading = false;
        _hasImageError = true;
      });

      _showErrorDialog('Erro no upload',
          'Não foi possível fazer o upload da imagem. Verifique sua conexão e tente novamente.');
    }
  }

  Widget _buildInfoCard({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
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
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.indigo[400]!),
        ),
        filled: !enabled,
        fillColor: !enabled ? Colors.grey[100] : null,
      ),
      style: GoogleFonts.poppins(),
    );
  }

  Widget _buildProfileImage() {
    if (_isUploading) {
      return Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey[300],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo[600]!),
            ),
            const SizedBox(height: 8),
            Text(
              'Enviando...',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    if (_hasImageError) {
      return Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.red[100],
          border: Border.all(color: Colors.red[300]!, width: 3),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 40, color: Colors.red[600]),
            const SizedBox(height: 4),
            Text(
              'Erro',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.red[600],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey[300]!, width: 3),
          ),
          child: ClipOval(
            child: Image.network(
              image,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.grey[300],
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                print('Erro ao carregar imagem: $error');
                return Container(
                  color: Colors.grey[300],
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.grey[500],
                  ),
                );
              },
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.indigo[600],
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: IconButton(
              icon: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
              onPressed: _selectImage,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Column(
      children: [
        // Card da Foto de Perfil
        _buildInfoCard(
          title: 'Foto de Perfil',
          child: Column(
            children: [
              _buildProfileImage(),
              const SizedBox(height: 16),
              Text(
                _isUploading
                    ? 'Enviando foto...'
                    : (image.contains('avatardefault') ? 'Foto não adicionada' : 'Foto atualizada'),
                style: GoogleFonts.poppins(
                  color: _isUploading ? Colors.orange[600] : Colors.grey[600],
                  fontSize: 14,
                  fontWeight: _isUploading ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isUploading ? null : _selectImage,
                icon: Icon(_isUploading ? Icons.hourglass_empty : Icons.upload_rounded),
                label: Text(
                  _isUploading ? 'Enviando...' : 'Alterar Foto',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isUploading ? Colors.grey[400] : Colors.indigo[600],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Card de Informações Pessoais
        _buildInfoCard(
          title: 'Informações Pessoais',
          child: Column(
            children: [
              _buildTextField(
                label: 'Nome Completo',
                controller: _nameController,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Email',
                controller: TextEditingController(text: email),
                keyboardType: TextInputType.emailAddress,
                enabled: false,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Telefone',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Data de Nascimento',
                controller: _birthDateController,
              ),
            ],
          ),
        ),

        // Card de Endereço
        _buildInfoCard(
          title: 'Endereço',
          child: _buildTextField(
            label: 'Endereço Completo',
            controller: _addressController,
            maxLines: 2,
          ),
        ),

        // Card de Biografia
        _buildInfoCard(
          title: 'Biografia',
          child: _buildTextField(
            label: 'Sobre você',
            controller: _bioController,
            maxLines: 4,
          ),
        ),

        // Botão Salvar
        Container(
          margin: const EdgeInsets.all(20),
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: _isUploading ? null : _saveData,
            icon: const Icon(Icons.save_rounded),
            label: Text(
              _isUploading ? 'Aguarde...' : 'Salvar Alterações',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _isUploading ? Colors.grey[400] : Colors.green[600],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 5,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveData() async {
    try {
      await FirebaseFirestore.instance
          .collection(isDoctor ? 'doctor' : 'patient')
          .doc(user.uid)
          .set({
        'name': _nameController.text,
        'phone': _phoneController.text,
        'bio': _bioController.text,
        'address': _addressController.text,
        'birthDate': _birthDateController.text,
      }, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dados atualizados com sucesso!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar dados: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}