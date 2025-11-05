import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pokedex/pages/pokemon.dart';

class GenerationPage extends StatefulWidget {
  const GenerationPage({super.key});

  @override
  State<GenerationPage> createState() => _GenerationPageState();
}

class _GenerationPageState extends State<GenerationPage> {
  List<Map<String, dynamic>> generations = [];
  int? selectedGen;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchGenerations();
  }

  Future<void> fetchGenerations() async {
    const url = 'https://pokeapi.co/api/v2/generation/';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        generations = List<Map<String, dynamic>>.from(data['results']);
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar gerações')),
      );
    }
  }

  void navigateToGenerationDetail(int genNumber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GenerationDetailPage(genNumber: genNumber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecione uma Geração'),
      ),
      body: isLoading ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: generations.length,
            itemBuilder: (context, index) {
              final gen = generations[index];
              final genName = gen['name'];
              final genNumber = index + 1;

              return RadioListTile<int>(
                title: Text(
                  "Geração $genNumber",
                  style: const TextStyle(fontSize: 18),
                ),
                value: genNumber,
                groupValue: selectedGen,
                onChanged: (value) {
                  final genUrl = 'https://pokeapi.co/api/v2/generation/$genNumber';

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PokemonListPage(genUrl),
                    ),
                  );
                },
              );
            },
          ),
    );
  }
}

class GenerationDetailPage extends StatelessWidget {
  final int genNumber;

  const GenerationDetailPage({super.key, required this.genNumber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detalhes da Geração $genNumber'),
      ),
      body: Center(
        child: Text(
          'Você selecionou a geração $genNumber!',
          style: const TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}
