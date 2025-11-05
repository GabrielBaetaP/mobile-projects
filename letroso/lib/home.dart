import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:letroso/game.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  TextEditingController nameController = TextEditingController();
  int radio1 = 20;
  String _label = "";
  double slider1 = 5.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo[900],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "Letroso",
                  style: GoogleFonts.pressStart2p(
                    color: Colors.white,
                    fontSize: 32,
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(20),
                  width: 400,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black,
                        blurRadius: 10,
                        offset: const Offset(2, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        keyboardType: TextInputType.text,
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: "Digite o seu nome:",
                          labelStyle: GoogleFonts.roboto(
                            fontSize: 18,
                            color: Colors.indigo[800],
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.indigo),
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        style: const TextStyle(
                          fontSize: 22,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Selecione a dificuldade:",
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo[900],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Column(
                        children: [
                          RadioListTile(
                            value: 20,
                            groupValue: radio1,
                            title: const Text("Fácil (20 tentativas)"),
                            activeColor: Colors.indigo,
                            onChanged: (int? val) {
                              setState(() => radio1 = val!);
                            },
                          ),
                          RadioListTile(
                            value: 15,
                            groupValue: radio1,
                            title: const Text("Médio (15 tentativas)"),
                            activeColor: Colors.indigo,
                            onChanged: (int? val) {
                              setState(() => radio1 = val!);
                            },
                          ),
                          RadioListTile(
                            value: 6,
                            groupValue: radio1,
                            title: const Text("Difícil (6 tentativas)"),
                            activeColor: Colors.indigo,
                            onChanged: (int? val) {
                              setState(() => radio1 = val!);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Escolha o tamanho da palavra (${slider1.toInt()} letras)",
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo[900],
                        ),
                      ),
                      Slider(
                        divisions: 5,
                        label: _label,
                        value: slider1,
                        min: 5,
                        max: 10,
                        activeColor: Colors.indigo,
                        inactiveColor: Colors.indigo.shade100,
                        onChanged: (double? val) {
                          setState(() {
                            slider1 = val!;
                            _label = "${slider1.toInt()} letras";
                          });
                        },
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 4,
                        ),
                        onPressed: () {
                          if (nameController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text("Digite seu nome para começar o jogo!"),
                              ),
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  GamePage(radio1, slider1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow, color: Colors.white),
                        label: Text(
                          "Jogar",
                          style: GoogleFonts.roboto(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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
      ),
    );
  }
}
