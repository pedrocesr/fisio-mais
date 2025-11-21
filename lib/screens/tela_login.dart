import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/globals.dart' as globals;
import 'package:fisio_mais_app/helperFunction/sharedpref_helper.dart';
import 'package:fisio_mais_app/screens/tela_cadastro.dart';

class SignIn extends StatefulWidget {
  const SignIn({Key? key}) : super(key: key);

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final Color _primaryColor = const Color(0xFF2E5BFF);
  final Color _secondaryColor = const Color(0xFF00C389);
  final Color _textDark = const Color(0xFF2D3748);
  final Color _backgroundColor = const Color(0xFFF8F9FC);
  final Color _borderColor = const Color(0xFFDCDFE5);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  FocusNode f1 = FocusNode();
  FocusNode f2 = FocusNode();
  FocusNode f3 = FocusNode();

  // Variável de estado para a seleção do tipo de usuário.
  // True = Fisioterapeuta, False = Paciente.
  bool _isDoctorSelected = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    f1.dispose();
    f2.dispose();
    f3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: NotificationListener<OverscrollIndicatorNotification>(
          onNotification: (OverscrollIndicatorNotification overscroll) {
            overscroll.disallowIndicator();
            return true;
          },
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 40, 10, 10),
                  child: withEmailPassword(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget withEmailPassword() {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 250,
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 20),
              child: Image.asset(
                'assets/doutora_e_paciente.jpg',
                fit: BoxFit.contain,
              ),
            ),

            Container(
              padding: const EdgeInsets.only(bottom: 40),
              child: Text(
                'Acessar Conta', // Título mais descritivo
                style: GoogleFonts.lato(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: _textDark,
                ),
              ),
            ),

            _buildTextField(
                focusNode: f1,
                controller: _emailController,
                hintText: 'E-mail',
                icon: Icons.email_outlined,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Por favor insira o seu E-mail';
                  } else if (!emailValidate(value)) {
                    return 'Por favor insira o E-mail correto';
                  }
                  return null;
                },
                onSubmitted: (value) {
                  f1.unfocus();
                  FocusScope.of(context).requestFocus(f2);
                }),
            const SizedBox(height: 18.0),

            _buildTextField(
                focusNode: f2,
                controller: _passwordController,
                hintText: 'Senha',
                icon: Icons.lock_outline,
                textInputAction: TextInputAction.done,
                obscureText: true,
                validator: (value) {
                  if (value!.isEmpty) return 'Por favor insira a sua senha';
                  return null;
                },
                onSubmitted: (value) {
                  f2.unfocus();
                  FocusScope.of(context).requestFocus(f3);
                }),

            // NOVO SELETOR DE PERFIL
            _buildUserTypeSelector(),
            // FIM DO NOVO SELETOR

            Container(
              padding: const EdgeInsets.only(top: 30.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  focusNode: f3,
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      showLoaderDialog(context);
                      _signInWithEmailAndPassword();
                    }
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
                    "Entrar",
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontSize: 18.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            // ESQUECEU SUA SENHA
            Container(
              padding: const EdgeInsets.only(top: 20),
              child: TextButton(
                style: ButtonStyle(
                    overlayColor:
                    MaterialStateProperty.all(Colors.transparent)),
                onPressed: () {
                  // TODO: Adicionar lógica para recuperação de senha
                },
                child: Text(
                  'Esqueceu sua senha?',
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    color: _primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(top: 18.0, bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Não tem uma conta?",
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
                    onPressed: () => _pushPage(context, const Register()),
                    child: Text(
                      'Inscreva-se aqui',
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        color: _primaryColor, // Cor Primária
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

  // Widget para os botões de seleção de perfil
  Widget _buildUserTypeSelector() {
    return Container(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: _buildTypeButton(
              label: 'Fisioterapeuta',
              isSelected: _isDoctorSelected,
              onTap: () {
                setState(() {
                  _isDoctorSelected = true;
                });
              },
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: _buildTypeButton(
              label: 'Paciente',
              isSelected: !_isDoctorSelected,
              onTap: () {
                setState(() {
                  _isDoctorSelected = false;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  // Estilização individual dos botões de perfil
  Widget _buildTypeButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: isSelected ? _primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: isSelected ? _primaryColor : _borderColor,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.lato(
              color: isSelected ? Colors.white : _textDark,
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }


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
        contentPadding:
        const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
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

  showLoaderDialog(BuildContext context) {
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
        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email)) {
      return true;
    } else {
      return false;
    }
  }

  void _signInWithEmailAndPassword() async {
    try {
      final User? user = (await _auth.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      ))
          .user;

      if (user == null) throw Exception("Usuário não encontrado.");

      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }

      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      var basicInfo = snap.data() as Map<String, dynamic>;

      // AQUI DEFINIMOS O TIPO DE CONTA COM BASE NO FIRESTORE
      bool isUserDoctor = basicInfo['type'] == 'Fisioterapeuta'; // Ajuste o valor se o seu DB usa 'doctor'

      globals.isDoctor = isUserDoctor;

      // save data to local storage
      SharedPreferenceHelper().saveUserId(user.uid);
      SharedPreferenceHelper().saveUserName(basicInfo['name']);
      SharedPreferenceHelper().saveAccountType(isUserDoctor);

      Navigator.of(context)
          .pushNamedAndRemoveUntil('/home', (Route<dynamic> route) => false);
    } catch (e) {
      String errorMessage = "Erro ao fazer login. Verifique seu e-mail e senha.";
      if (e is FirebaseAuthException) {
        if (e.code == 'user-not-found' || e.code == 'wrong-password') {
          errorMessage = "Credenciais inválidas. Tente novamente.";
        } else if (e.code == 'too-many-requests') {
          errorMessage = "Tentativas de login excedidas. Tente mais tarde.";
        }
      }

      if (Navigator.canPop(context)) Navigator.pop(context); // Fecha o loader

      final snackBar = SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(errorMessage)),
          ],
        ),
        backgroundColor: Colors.red[600],
      );
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  void _pushPage(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }
}