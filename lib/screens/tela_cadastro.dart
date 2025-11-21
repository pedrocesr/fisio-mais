// register.dart (CORRIGIDO E COMPLETO)
import 'dart:math';
import 'package:fisio_mais_app/globals.dart' as globals;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/screens/tela_login.dart';

class Register extends StatefulWidget {
  const Register({Key? key}) : super(key: key);

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  // --- CORES DA PALETA ---
  final Color _primaryColor = const Color(0xFF2E5BFF); // Azul principal
  final Color _secondaryColor = const Color(0xFF00C389); // Verde de destaque
  final Color _textDark = const Color(0xFF2D3748); // Texto escuro
  final Color _backgroundColor = const Color(0xFFF8F9FC); // Fundo Suave (usado nos campos)
  final Color _borderColor = const Color(0xFFDCDFE5); // Borda clara para campos
  // ------------------------

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _displayName = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmController =
  TextEditingController();

  int type = -1;

  FocusNode f1 = FocusNode();
  FocusNode f2 = FocusNode();
  FocusNode f3 = FocusNode();
  FocusNode f4 = FocusNode();

  @override
  void dispose() {
    _displayName.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();

    f1.dispose();
    f2.dispose();
    f3.dispose();
    f4.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: NotificationListener<OverscrollIndicatorNotification>(
            onNotification: (OverscrollIndicatorNotification overscroll) {
              overscroll.disallowIndicator();
              return true;
            },
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 60, 10, 10),
                    child: _signUp(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _signUp() {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.only(bottom: 40),
              child: Text(
                'Cadastre-se',
                style: GoogleFonts.lato(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: _textDark,
                ),
              ),
            ),

            // Campos de Texto
            _buildTextField(
                focusNode: f1,
                controller: _displayName,
                hintText: 'Digite seu nome',
                icon: Icons.person_outline,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.name,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor, insira um nome';
                  }
                  return null;
                },
                onSubmitted: (value) {
                  f1.unfocus();
                  FocusScope.of(context).requestFocus(f2);
                }
            ),
            const SizedBox(height: 18.0),

            _buildTextField(
                focusNode: f2,
                controller: _emailController,
                hintText: 'E-mail',
                icon: Icons.email_outlined,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor, insira um e-mail';
                  } else if (!emailValidate(value.trim())) {
                    return 'Por favor, insira um e-mail válido';
                  }
                  return null;
                },
                onSubmitted: (value) {
                  f2.unfocus();
                  FocusScope.of(context).requestFocus(f3);
                }
            ),
            const SizedBox(height: 18.0),

            _buildTextField(
                focusNode: f3,
                controller: _passwordController,
                hintText: 'Crie uma senha',
                icon: Icons.lock_outline,
                textInputAction: TextInputAction.next,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira uma senha';
                  } else if (value.length < 8) {
                    return 'A senha deve ter pelo menos 8 caracteres';
                  } else {
                    return null;
                  }
                },
                onSubmitted: (value) {
                  f3.unfocus();
                  FocusScope.of(context).requestFocus(f4);
                }
            ),
            const SizedBox(height: 18.0),

            _buildTextField(
              focusNode: f4,
              controller: _passwordConfirmController,
              hintText: 'Confirme sua senha',
              icon: Icons.lock_outlined,
              textInputAction: TextInputAction.done,
              obscureText: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor insira a Senha';
                } else if (value.compareTo(_passwordController.text) != 0) {
                  return 'Senhas não coincidem';
                } else {
                  return null;
                }
              },
              onSubmitted: (value) => f4.unfocus(),
            ),

            const SizedBox(height: 30),

            // --- SELEÇÃO DE TIPO DE CONTA ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: _buildTypeButton(
                    text: "Fisioterapeuta",
                    index: 0,
                    isSelected: type == 0,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'ou',
                    style: GoogleFonts.lato(
                        fontSize: 16,
                        color: _textDark.withOpacity(0.7),
                        fontWeight: FontWeight.w600
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: _buildTypeButton(
                    text: "Paciente",
                    index: 1,
                    isSelected: type == 1,
                  ),
                ),
              ],
            ),

            // Botão Cadastrar (Ajuste no onPressed)
            Container(
              padding: const EdgeInsets.only(top: 30.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    // 1. Validação de campos
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    // 2. Validação do tipo de conta
                    if (type == -1) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                            Text('Selecione o tipo de conta (Fisioterapeuta ou Paciente)')),
                      );
                      return;
                    }

                    // 3. Inicia o loader e o processo assíncrono
                    showLoaderDialog(context);
                    await _registerAccount();
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 5,
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    shadowColor: _primaryColor.withOpacity(0.4),
                  ),
                  child: Text(
                    "Cadastrar",
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontSize: 18.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            // Link para Login
            Padding(
              padding: const EdgeInsets.only(top: 25.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Já tem uma conta?",
                    style: GoogleFonts.lato(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                      color: _textDark.withOpacity(0.7),
                    ),
                  ),
                  TextButton(
                    style: ButtonStyle(
                        overlayColor:
                        MaterialStateProperty.all(Colors.transparent)),
                    onPressed: () => _pushPage(context, const SignIn()),
                    child: Text(
                      'Acessar',
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        color: _primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS AUXILIARES ---

  Widget _buildTextField({
    required FocusNode focusNode,
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required TextInputAction textInputAction,
    required FormFieldValidator<String> validator,
    required ValueChanged<String> onSubmitted,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
  }) {
    return TextFormField(
      focusNode: focusNode,
      style: GoogleFonts.lato(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: _textDark,
      ),
      keyboardType: keyboardType,
      controller: controller,
      obscureText: obscureText,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      validator: validator,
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
        hintText: hintText,
        hintStyle: GoogleFonts.lato(
          color: _textDark.withOpacity(0.4),
          fontSize: 17,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(
          icon,
          color: _primaryColor,
        ),
      ),
    );
  }

  Widget _buildTypeButton({
    required String text,
    required int index,
    required bool isSelected,
  }) {
    return SizedBox(
      height: 56,
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            type = index;
          });
        },
        style: OutlinedButton.styleFrom(
          elevation: 0,
          backgroundColor: isSelected ? _primaryColor.withOpacity(0.1) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          side: BorderSide(
            width: isSelected ? 2.5 : 1.0,
            color: isSelected ? _primaryColor : _borderColor,
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.lato(
            color: isSelected ? _primaryColor : _textDark.withOpacity(0.7),
            fontSize: 17.0,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // --- FUNÇÕES DE LÓGICA (Completas) ---

  void showAlertDialog(BuildContext context) {
    // fecha loader se estiver aberto e mostra alerta
    if (Navigator.canPop(context)) Navigator.pop(context);

    Widget okButton = TextButton(
      child: Text(
        "OK",
        style: GoogleFonts.lato(fontWeight: FontWeight.bold),
      ),
      onPressed: () {
        if (Navigator.canPop(context)) Navigator.pop(context);
        FocusScope.of(context).requestFocus(f2);
      },
    );

    AlertDialog alert = AlertDialog(
      title: Text(
        "Erro!",
        style: GoogleFonts.lato(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(
        "Este e-mail já está cadastrado",
        style: GoogleFonts.lato(),
      ),
      actions: [
        okButton,
      ],
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  void showLoaderDialog(BuildContext context) {
    AlertDialog alert = AlertDialog(
      content: Row(
        children: [
          const CircularProgressIndicator(),
          Container(
              margin: const EdgeInsets.only(left: 15),
              child: const Text("Carregando...")),
        ],
      ),
    );
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  bool emailValidate(String email) {
    if (RegExp(
        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+\-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email)) {
      return true;
    } else {
      return false;
    }
  }

  Future<void> _registerAccount() async {
    UserCredential? credential;

    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } catch (e) {
      // fecha loader
      if (Navigator.canPop(context)) Navigator.pop(context);

      final err = e.toString();

      if (err.contains('email-already-in-use') ||
          err.contains('email-already-exists')) {
        // mostra diálogo específico
        showAlertDialog(context);
        return;
      }

      // Mensagem genérica
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao cadastrar: $err')),
      );
      debugPrint('Register error: $err');
      return;
    }

    if (credential == null || credential.user == null) {
      if (Navigator.canPop(context)) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro inesperado no cadastro')),
      );
      return;
    }

    final User user = credential.user!;

    try {
      // Atualiza display name e envia verificação de e-mail
      await user.updateDisplayName(_displayName.text.trim());

      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }

      String name = (type == 0) ? 'Dr. ${_displayName.text.trim()}' : _displayName.text.trim();
      String accountType = (type == 0) ? 'doctor' : 'patient';

      // salva em collection 'users'
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'nome': name,
        'type': accountType,
        'email': user.email,
      }, SetOptions(merge: true));

      // mapa base
      Map<String, dynamic> mp = {
        'id': user.uid,
        'type': accountType,
        'nome': name,
        'dataNascimento': null,
        'email': user.email,
        'telefone': null,
        'bio': null,
        'endereco': null,
        'fotoPerfil': null,
      };

      if (type == 0) {
        mp.addAll({
          'openHour': "09:00",
          'closeHour': "21:00",
          'rating': double.parse((3 + Random().nextDouble() * 1.9).toStringAsPrecision(2)),
          'specification': null,
          'specialization': 'general',
        });
        globals.isDoctor = true;
      }

      await FirebaseFirestore.instance.collection(accountType).doc(user.uid).set(mp);

      // fecha loader
      if (Navigator.canPop(context)) Navigator.pop(context);

      // navegar para home (substitui toda a pilha)
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (Route<dynamic> route) => false);
    } catch (e) {
      // fecha loader
      if (Navigator.canPop(context)) Navigator.pop(context);

      final err = e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar dados: $err')),
      );
      debugPrint('Firestore/write error: $err');
    }
  }

  void _pushPage(BuildContext context, Widget page) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }
}