import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:introduction_screen/introduction_screen.dart';

import 'firebase_autenticacao.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({Key? key}) : super(key: key);

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {

  // Cores da paleta profissional
  final Color _primaryColor = const Color(0xFF2E5BFF); // Azul principal
  final Color _secondaryColor = const Color(0xFF00C389); // Verde de destaque
  final Color _backgroundColor = const Color(0xFFF8F9FC); // Fundo suave
  final Color _textPrimaryColor = const Color(0xFF2D3748); // Texto escuro
  final Color _textSecondaryColor = const Color(0xFF6B7280); // Texto cinza

  // --- FUNÇÃO PARA CRIAR O ELEMENTO VISUAL MAIS LIMPO ---
  Widget _buildImage(String assetName, {required Color shadowColor}) {
    return Container(
      padding: const EdgeInsets.only(top: 40, bottom: 20),
      child: Center(
        child: Container(
          width: 280, // Aumentei o tamanho do círculo de fundo
          height: 280,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: shadowColor.withOpacity(0.35),
                blurRadius: 35, // Aumentei o blur para uma sombra mais suave e espalhada
                offset: const Offset(0, 18), // Ajustei o offset para a sombra parecer "abaixo"
              ),
            ],
          ),
          child: ClipOval( // Usamos ClipOval para garantir que a imagem seja circular
            child: Image.asset(
              assetName,
              fit: BoxFit.cover, // Cobrirá o espaço disponível no ClipOval
              width: 280, // Ocupa a largura total do container pai
              height: 280, // Ocupa a altura total do container pai
            ),
          ),
        ),
      ),
    );
  }
  // -------------------------------------------------------------------------

  List<PageViewModel> getPages() {
    return [
      // Slide 1: Conectar Fisioterapeutas
      PageViewModel(
        title: 'Conecte-se a Fisioterapeutas',
        image: _buildImage(
          'assets/doctor.png',
          shadowColor: _primaryColor, // Cor da sombra
        ),
        bodyWidget: Text(
          'Encontre e agende com profissionais qualificados na sua região. Cuide-se com a confiança do Fisio+.',
          style: GoogleFonts.lato(
            fontSize: 18,
            color: _textSecondaryColor,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        decoration: PageDecoration(
          titleTextStyle: GoogleFonts.lato(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: _textPrimaryColor,
            height: 1.2,
          ),
          bodyTextStyle: GoogleFonts.lato(fontSize: 18),
          contentMargin: const EdgeInsets.symmetric(horizontal: 32),
          imagePadding: EdgeInsets.zero,
          imageFlex: 2,
          bodyFlex: 1,
        ),
      ),
      // Slide 2: Acompanhar Evolução
      PageViewModel(
        title: 'Acompanhe Sua Evolução',
        image: _buildImage(
          'assets/fisio.png',
          shadowColor: _secondaryColor, // Cor da sombra
        ),
        bodyWidget: Text(
          'Acesse sua rotina de exercícios personalizada e monitore seu progresso de recuperação em gráficos claros.',
          style: GoogleFonts.lato(
            fontSize: 18,
            color: _textSecondaryColor,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        decoration: PageDecoration(
          titleTextStyle: GoogleFonts.lato(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: _textPrimaryColor,
            height: 1.2,
          ),
          bodyTextStyle: GoogleFonts.lato(fontSize: 18),
          contentMargin: const EdgeInsets.symmetric(horizontal: 32),
          imagePadding: EdgeInsets.zero,
          imageFlex: 2,
          bodyFlex: 1,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: IntroductionScreen(
          globalBackgroundColor: _backgroundColor,
          pages: getPages(),
          showNextButton: true,
          showSkipButton: true,

          next: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _primaryColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _primaryColor.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),

          skip: Text(
            'Pular',
            style: GoogleFonts.lato(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _textSecondaryColor,
            ),
          ),

          done: Container(
            width: 130,
            height: 50,
            decoration: BoxDecoration(
              color: _secondaryColor,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: _secondaryColor.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'Começar',
                style: GoogleFonts.lato(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          onDone: () => _pushPage(context, const TelaAutenticacao()),

          dotsDecorator: DotsDecorator(
            size: const Size(8.0, 8.0),
            activeSize: const Size(28.0, 8.0),
            activeColor: _primaryColor,
            color: _textSecondaryColor.withOpacity(0.3),
            spacing: const EdgeInsets.symmetric(horizontal: 4.0),
            activeShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ),
      ),
    );
  }

  void _pushPage(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }
}