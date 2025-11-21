import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:fisio_mais_app/globals.dart';

class UpdateUserDetails extends StatefulWidget {
  final String label;
  final String field;
  final String value;
  const UpdateUserDetails(
      {Key? key, required this.label, required this.field, required this.value})
      : super(key: key);

  @override
  State<UpdateUserDetails> createState() => _UpdateUserDetailsState();
}

class _UpdateUserDetailsState extends State<UpdateUserDetails> {
  // --- CORES DA PALETA (CORRIGIDO: _secondaryColor adicionada) ---
  final Color _primaryColor = const Color(0xFF2E5BFF); // Azul principal
  final Color _secondaryColor = const Color(0xFF00C389); // Verde de destaque (usado no SnackBar)
  final Color _textDark = const Color(0xFF2D3748); // Texto escuro
  final Color _backgroundColor = const Color(0xFFF8F9FC); // Fundo Suave (usado nos campos)
  final Color _borderColor = const Color(0xFFDCDFE5); // Borda clara para campos
  // ------------------------

  final TextEditingController _textcontroller = TextEditingController();
  late FocusNode f1;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? user;
  String? userID;

  @override
  void initState() {
    super.initState();
    _getUser();
    f1 = FocusNode();
  }

  @override
  void dispose() {
    _textcontroller.dispose();
    f1.dispose();
    super.dispose();
  }

  Future<void> _getUser() async {
    user = _auth.currentUser;
    if (user != null) {
      userID = user!.uid;
    }
  }

  @override
  Widget build(BuildContext context) {
    _textcontroller.text = widget.value;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // Removendo sombra e aplicando cores suaves
        backgroundColor: Colors.white,
        elevation: 0,

        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(
            Icons.arrow_back_ios,
            color: _primaryColor, // Cor primária para o ícone de voltar
          ),
        ),
        title: Container(
          alignment: Alignment.centerLeft,
          child: Text(
            widget.label,
            style: GoogleFonts.lato(
              color: _textDark, // Cor escura para o texto
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), // Padding aumentado para layout mais aberto
        child: Column(
          children: [
            // CAMPO DE TEXTO REVISADO
            TextFormField(
              focusNode: f1,
              controller: _textcontroller,
              style: GoogleFonts.lato(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
              onFieldSubmitted: (String data) {
                // Ao submeter, desliga o foco
                f1.unfocus();
              },
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor, insira o ${widget.label}';
                }
                return null;
              },
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: _borderColor, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: _primaryColor, width: 2),
                ),
                filled: true,
                fillColor: _backgroundColor,
                hintText: 'Digite o novo ${widget.label}',
                hintStyle: GoogleFonts.lato(
                  color: _textDark.withOpacity(0.4),
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(
              height: 40,
            ),

            // BOTÃO DE ATUALIZAÇÃO REVISADO
            SizedBox(
              height: 56, // Altura padronizada
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  updateData();
                  // Mensagem de sucesso simples antes de voltar
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${widget.label} atualizado com sucesso!', style: GoogleFonts.lato()),
                      backgroundColor: _secondaryColor, // Usando a cor secundária (verde)
                      duration: const Duration(seconds: 2),
                    ),
                  );
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  elevation: 5, // Sombra suave
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0), // Borda arredondada
                  ),
                  shadowColor: _primaryColor.withOpacity(0.4),
                ),
                child: Text(
                  'Atualizar',
                  style: GoogleFonts.lato(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<void> updateData() async {
    if (userID == null) return;

    final String collection = isDoctor ? 'doctor' : 'patient';

    await FirebaseFirestore.instance
        .collection(collection)
        .doc(userID)
        .set({
      widget.field: _textcontroller.text.trim(),
    }, SetOptions(merge: true));

    if (widget.field.compareTo('name') == 0 && user != null) {
      await user!.updateDisplayName(_textcontroller.text.trim());

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userID)
          .set({
        'name': _textcontroller.text.trim(),
      }, SetOptions(merge: true));
    }
  }
}