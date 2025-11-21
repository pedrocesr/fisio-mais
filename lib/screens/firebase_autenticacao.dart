import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tela_cadastro.dart';
import 'tela_login.dart';

class TelaAutenticacao extends StatefulWidget {
  const TelaAutenticacao({Key? key}) : super(key: key);

  @override
  State<TelaAutenticacao> createState() => _TelaAutenticacaoState();
}

class _TelaAutenticacaoState extends State<TelaAutenticacao> {
  // Paleta de Cores Coesa
  final Color _primaryColor = const Color(0xFF2E5BFF); // Azul principal (para botões/destaques)
  final Color _secondaryColor = const Color(0xFF00C389); // Verde de destaque (para botões/destaques)
  final Color _backgroundColor = const Color(0xFFF8F9FC); // Fundo suave (Quase Branco)

  // Novas cores para o fundo suave e aesthetic
  final Color _softGrey = const Color(0xFFE0E0E0); // Um cinza bem suave
  final Color _lightAqua = const Color(0xFFE0F7FA); // Um verde-água bem claro/pastel
  final Color _lightBlue = const Color(0xFFBBDEFB); // Um azul bebê bem claro/pastel
  final Color _textDark = const Color(0xFF2D3748); // Texto escuro para contraste

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, // Usando o fundo quase branco como base
      body: Stack(
        children: [
          // 1. NOVO FUNDO AESTHETIC - Gradiente Suave com Elementos Abstratos
          // Este Container irá criar um efeito de textura sutil no fundo
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _backgroundColor, // Começa com o fundo suave
                    _lightAqua.withOpacity(0.5), // Um toque de verde-água pastel
                    _lightBlue.withOpacity(0.4), // Um toque de azul bebê pastel
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // Elementos gráficos abstratos para um visual aesthetic e orgânico
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _primaryColor.withOpacity(0.08), // Círculo translúcido do azul primário
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(150), // Forma orgânica
                color: _secondaryColor.withOpacity(0.06), // Círculo translúcido do verde secundário
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.4,
            left: -70,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _softGrey.withOpacity(0.3), // Um cinza suave translúcido
              ),
            ),
          ),

          // 2. CONTEÚDO PRINCIPAL (Centralizado)
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 60), // Espaçamento superior

                // 2.1. Cabeçalho com Logo/Nome do App (Centralizado)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo/Ícone do App - Mais limpo e integrado ao fundo suave
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.8), // Fundo mais opaco para o ícone
                            borderRadius: BorderRadius.circular(25), // Mais arredondado
                            boxShadow: [ // Sombra suave para destacar
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Text(
                            'F+',
                            style: GoogleFonts.lato(
                              color: _primaryColor, // O ícone usa a cor primária para um toque de cor
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24), // Mais espaço

                        // Nome do App
                        Text(
                          'Fisio+',
                          style: GoogleFonts.lato(
                            color: _textDark, // Texto escuro para contraste no fundo claro
                            fontSize: 54,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Frase de impacto
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 48),
                          child: Text(
                            'Sua saúde em movimento, conectando você aos melhores profissionais.',
                            style: GoogleFonts.lato(
                              color: _textDark.withOpacity(0.7), // Texto mais suave
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2.2. Área dos Botões
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
                  child: Column(
                    children: [
                      // Botão 'Entrar' - Fundo colorido principal
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: () => _pushPage(context, const SignIn()),
                          style: ElevatedButton.styleFrom(
                            elevation: 10,
                            backgroundColor: _primaryColor, // Botão Azul Principal
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.0),
                            ),
                            shadowColor: _primaryColor.withOpacity(0.4), // Sombra da cor do botão
                          ),
                          child: Text(
                            "Entrar",
                            style: GoogleFonts.lato(
                              color: Colors.white,
                              fontSize: 19.0,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Botão 'Criar Conta' - Fundo transparente com contorno verde
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: OutlinedButton(
                          onPressed: () => _pushPage(context, const Register()),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _secondaryColor,
                            side: BorderSide(color: _secondaryColor, width: 2.5), // Contorno Verde de Destaque
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.0),
                            ),
                            // Sem shadowColor aqui, a sombra é mais discreta
                          ),
                          child: Text(
                            "Criar uma Conta",
                            style: GoogleFonts.lato(
                              color: _textDark.withOpacity(0.8), // Texto escuro suave para contraste
                              fontSize: 19.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _pushPage(BuildContext context, Widget page) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }
}