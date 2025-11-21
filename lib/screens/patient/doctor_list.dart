import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/firestore_data/search_list.dart'; // Assumindo ListaPesquisa

class FisioterapeutasList extends StatefulWidget {
  const FisioterapeutasList({Key? key}) : super(key: key);

  @override
  State<FisioterapeutasList> createState() => _FisioterapeutasListState();
}

class _FisioterapeutasListState extends State<FisioterapeutasList> {
  final TextEditingController _textController = TextEditingController();
  String search = '';
  // 0: Tela de introdução, 1: Exibe lista (com ou sem filtro)
  int _displayMode = 0;

  @override
  void initState() {
    super.initState();
    search = _textController.text;
    _textController.addListener(_updateSearch);
  }

  void _updateSearch() {
    setState(() {
      search = _textController.text;
      // Define o modo de exibição baseado se o campo tem texto
      _displayMode = search.isNotEmpty ? 1 : 0;
    });
  }

  @override
  void dispose() {
    _textController.removeListener(_updateSearch);
    _textController.dispose();
    super.dispose();
  }

  // Ação para mostrar todos os resultados (muda o display mode)
  void _showAllResults() {
    setState(() {
      // Garante que o modo de lista esteja ativo e a busca seja vazia
      _displayMode = 1;
      _textController.clear();
      search = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    // Cor de destaque única para minimalismo
    const Color primaryColor = Color(0xFF4C5B96);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.grey, size: 22),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Busca por Profissionais',
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // --- CAMPO DE BUSCA CENTRAL ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextFormField(
              textCapitalization: TextCapitalization.words,
              controller: _textController,
              decoration: InputDecoration(
                hintText: 'Pesquisar nome ou especialidade...',
                hintStyle: GoogleFonts.poppins(
                  color: Colors.grey[400],
                  fontSize: 16,
                ),
                prefixIcon: const Icon(Icons.search, color: primaryColor),
                suffixIcon: _textController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.grey),
                  onPressed: () => _textController.clear(),
                )
                    : null,
                // Estilo minimalista: Borda fina e arredondada, fundo branco
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: primaryColor, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              textInputAction: TextInputAction.search,
              // O autofocus é importante para uma tela minimalista de busca
              autofocus: true,
            ),
          ),

          // --- CONTEÚDO PRINCIPAL (Exibição da Lista ou Estado Vazio) ---
          Expanded(
            child: _displayMode == 0
                ? _buildMinimalistInitialState(primaryColor)
                : ListaPesquisa(
              searchKey: search,
            ),
          ),
        ],
      ),
    );
  }

  // Novo Widget para o Estado Vazio Minimalista
  Widget _buildMinimalistInitialState(Color primaryColor) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Ícone Minimalista
            Icon(
                Icons.manage_search_rounded,
                size: 100,
                color: primaryColor.withOpacity(0.2)
            ),
            const SizedBox(height: 20),
            Text(
              'Pronto para Começar',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Use a barra de busca acima para encontrar fisioterapeutas por nome, especialidade ou localização.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 40),

            // Botão "Mostrar Todos" discreto
            TextButton(
              onPressed: _showAllResults,
              child: Text(
                'Visualizar todos os profissionais',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}