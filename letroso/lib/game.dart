import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

class GamePage extends StatefulWidget {
  final int difuldade; // número máximo de tentativas
  final double tamanho; // tamanho da palavra

  const GamePage(this.difuldade, this.tamanho, {super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late int wordLength;
  late int maxTentativas;
  late String secretWord;

  final List<String> guesses = [];
  final List<List<Color>> colors = [];
  final TextEditingController controller = TextEditingController();
  final FocusNode inputFocus = FocusNode();
  final ScrollController scrollController = ScrollController();
  final Set<String> triedWords = {};

  final Map<int, List<String>> wordBank = {
  5: [ 'SAGAZ', 'NOBRE', 'AFETO', 'PLENA', 'SUTIL', 'VIGOR', 'FAZER', 'IDEIA',
         'PODER', 'MORAL', 'HONRA', 'JUSTO', 'ETICO', 'SONHO', 'RAZAO', 'CASAL',
         'PEDRA', 'LIVRO', 'FORTE', 'CHUVA', 'PRAIA', 'FELIZ', 'CORPO', 'TEMPO',
         'JOGAR', 'COMER', 'VERDE', 'FALAR', 'PORTA', 'NOITE', 'LETRA', 'VALOR',
         'TERRA', 'AMIGO', 'FLORA', 'MANIA', 'VIGAS', 'CAUSA', 'OLHAR', 'LEGAL',
         'CARRO', 'PEIXE', 'ARROZ', 'MENTE', 'GRITO', 'RISOS', 'MEDOS', 'CHEIO',
         'VAZIO', 'SAUDE', 'MANHA', 'TARDE', 'FESTA', 'CALMO', 'RAIVA', 'FORCA',
         'SABIO', 'PONTO', 'VIRUS', 'MISTO' 
  ],
    6: [ 'GENIAL', 'PESSOA', 'ESCOLA', 'JANELA', 'OBJETO', 'FUTURO', 'MEDICO',
         'MUSICA', 'VIAGEM', 'ESPERA', 'RECEIO', 'BONITO', 'QUADRO', 'CAVALO',
         'MOEDAS', 'SONHAR', 'DUVIDA', 'CORRER', 'PINTAR', 'CANTAR', 'ESTUDO',
         'PROVAR', 'ESPACO', 'PLANTA', 'FLORES', 'SENTIR', 'OUVIDO', 'VERSOS',
         'POESIA', 'GOSTAR', 'SEMPRE', 'NORMAS', 'ALUNOS', 'AVISAR', 'OCEANO',
         'ALMOCO', 'HUMANO', 'PULMAO', 'FICCAO' 
    ],
    7: [ 'VITORIA', 'AMIZADE', 'CAMINHO', 'CORAGEM', 'CETICOS', 'BELEZAS',
         'CARINHO', 'ABRACAR', 'PALAVRA', 'PERDIDO', 'ALEGRIA', 'PORTAIS',
         'FAMILIA', 'CRIANCA', 'CASTELO', 'PASSARO', 'LARANJA', 'MORANGO',
         'COZINHA', 'ESCOVAR', 'CAMPEAO', 'DERROTA', 'CULTURA', 'OPINIAO',
         'DIREITO', 'CORRETO', 'IMAGENS', 'ENSINAR', 'DESENHO', 'GERENTE',
         'PLANETA', 'EXERCER', 'EXEMPLO', 'TAMANHO', 'EDUCADO'
    ],
    8: [ 'ESQUERDA', 'PROBLEMA', 'RESPOSTA', 'CRUZEIRO', 'TRABALHO',
         'AVENTURA', 'DINHEIRO', 'FANTASMA', 'HOSPITAL', 'TELEFONE',
         'UNIVERSO', 'FLAMENGO', 'PERGUNTA', 'DESCULPA', 'MAQUINAS',
         'MONTANHA', 'NATUREZA', 'PERIGOSO', 'PRESENTE', 'QUADRADO',
         'RESPEITO', 'SEGREDOS', 'SOBRINHO', 'SOLUCOES', 'SORRINDO',
         'TESOUROS', 'VERDADES', 'VONTADES', 'ZANGADOR', 'ABASTADO',
         'DELEGADO', 'ECONOMIA', 'FESTIVAL', 'MERCADOR', 'PADARIAS',
         'FLAMENGO', 'VENTANIA', 'QUANTIAS', 'SILENCIO' 
    ],
    9: [
        'PERSUADIR', 'DELIBERAR', 'SAPIENCIA', 'DILIGENTE', 'DESCRICAO',
        'MESQUINHO', 'INUSITADO', 'COMPAIXAO', 'PERCEPCAO', 'ANALITICO',
        'FIDEDIGNO', 'EXPRESSAO', 'TACITURNO', 'CONSTANTE', 'IMPARCIAL',
        'OBSTINADO', 'ARCABOUCO', 'SUBMISSAO', 'RESTRICAO', 'INTERESSE',
        'COGNITIVO', 'SINTETICO', 'HUMILDADE', 'RELEVANTE', 'LIBERDADE',
        'EMPECILHO', 'EXCELENTE', 'PLAUSIVEL', 'CONVICCAO', 'ALIENACAO'
    ],
    10: [
        'ABOMINAVEL', 'ADMOESTADO', 'ALEATORIOS', 'ANTAGONICO', 'ARQUETIPOS',
        'ARRAIGADOS', 'AUTENTICOS', 'CAPACIDADE', 'COMPADECER', 'CONJECTURA',
        'CONSOLIDAR', 'CONSTANCIA', 'CONTEMPLAR', 'DETERMINAR', 'DICIONARIO',
        'DISSEMINAR', 'ENFADONHOS', 'ESPECIFICO', 'ESTUPEFATO', 'EXACERBADO',
        'FUNDAMENTO', 'HEGEMONIAS', 'HIERARQUIA', 'HOLISTICOS', 'IMPLACAVEL',
        'INCOERENTE', 'INDOLENTES', 'INFLUENCIA', 'INSENSIVEL', 'INTRINSECO',
        'ITINERARIO', 'MAGNIFICOS', 'MELANCOLIA', 'METICULOSO', 'MOROSIDADE',
        'NECESSARIO', 'PERMANENTE', 'PEJORATIVO', 'PROPOSICAO', 'RELEVANCIa',
        'RESILIENTE', 'RESTRINGIR', 'SENTIMENTO', 'SINTETIZAR', 'SUBJACENTE',
        'FLUMINENSE', 'SUPREMACIA', 'TENACIDADE', 'VERACIDADE', 'VEROSSIMIL'
    ]
  };

  @override
  void initState() {
    super.initState();
    wordLength = widget.tamanho.toInt();
    maxTentativas = widget.difuldade;
    _newGame();
  }

  void _newGame() {
    final list = wordBank[wordLength]!;
    secretWord = list[Random().nextInt(list.length)].toUpperCase();
    guesses.clear();
    colors.clear();
    triedWords.clear();
    controller.clear();
    setState(() {});
    Future.delayed(const Duration(milliseconds: 200), () {
      FocusScope.of(context).requestFocus(inputFocus);
    });
  }

  void _checkGuess(String guess) {
    guess = guess.toUpperCase();

    if (triedWords.contains(guess)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Você já tentou essa palavra!'),
          duration: Duration(seconds: 1),
        ),
      );
      controller.clear();
      FocusScope.of(context).requestFocus(inputFocus);
      return;
    }

    triedWords.add(guess);

    List<Color> lineColors = List.filled(wordLength, Colors.black);
    List<String> secretChars = secretWord.split('');
    List<String> guessChars = guess.split('');

    // Verde (posição correta)
    for (int i = 0; i < wordLength; i++) {
      if (guessChars[i] == secretChars[i]) {
        lineColors[i] = Colors.green;
        secretChars[i] = '*';
      }
    }

    // Amarelo (letra correta em posição errada)
    for (int i = 0; i < wordLength; i++) {
      if (lineColors[i] != Colors.green &&
          secretChars.contains(guessChars[i])) {
        lineColors[i] = Colors.yellow;
        secretChars[secretChars.indexOf(guessChars[i])] = '*';
      }
    }

    setState(() {
      guesses.add(guess);
      colors.add(lineColors);
      controller.clear();
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    FocusScope.of(context).requestFocus(inputFocus);

    if (guess == secretWord) {
      _showEndDialog(true);
    } else if (guesses.length >= maxTentativas) {
      _showEndDialog(false);
    }
  }

  void _showEndDialog(bool won) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          won ? 'Você acertou!' : 'Fim de jogo',
          style: GoogleFonts.roboto(
            fontWeight: FontWeight.bold,
            color: Colors.indigo[900],
          ),
        ),
        content: Text(
          'A palavra era: $secretWord',
          style: GoogleFonts.roboto(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _newGame();
            },
            child: Text(
              'Novo jogo',
              style: GoogleFonts.roboto(
                color: Colors.indigo[700],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              'Sair',
              style: GoogleFonts.roboto(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuessRow(String guess, List<Color> colors) {
    return Wrap(
      alignment: WrapAlignment.center, 
      spacing: 8.0, 
      runSpacing: 8.0, 
      children: List.generate(guess.length, (i) {
        return Container(
          width: 45,
          height: 45,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors[i],
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 4,
                offset: const Offset(2, 3),
              ),
            ],
          ),
          child: Text(
            guess[i],
            style: GoogleFonts.pressStart2p(
              fontSize: 18,
              color: Colors.white,
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tentativasRestantes = maxTentativas - guesses.length;

    return Scaffold(
      backgroundColor: Colors.indigo[900],
      appBar: AppBar(
        backgroundColor: Colors.indigo[800],
        title: Text(
          'Letroso',
          style: GoogleFonts.pressStart2p(fontSize: 20, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 4,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              width: 420,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(2, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Adivinhe a palavra!',
                    style: GoogleFonts.roboto(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo[900],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tamanho: $wordLength letras | Tentativas: $maxTentativas',
                    style: GoogleFonts.roboto(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Restam $tentativasRestantes tentativa(s)',
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      color: Colors.amber[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: guesses.length,
                      itemBuilder: (_, i) =>
                          _buildGuessRow(guesses[i], colors[i]),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller,
                    focusNode: inputFocus,
                    enabled: guesses.length < maxTentativas,
                    maxLength: wordLength,
                    textCapitalization: TextCapitalization.characters,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      labelText: guesses.length < maxTentativas
                          ? 'Digite uma palavra de $wordLength letras'
                          : 'Fim das tentativas!',
                      labelStyle: GoogleFonts.roboto(
                        color: Colors.indigo[700],
                        fontWeight: FontWeight.bold,
                      ),
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Colors.indigo),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: Colors.indigo, width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.indigo[50],
                    ),
                    style: GoogleFonts.roboto(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                    onSubmitted: (value) {
                      if (value.length == wordLength &&
                          guesses.length < maxTentativas) {
                        _checkGuess(value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
