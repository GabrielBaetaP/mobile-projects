import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DetalhesPage extends StatefulWidget {
  final String name;

  const DetalhesPage({super.key, required this.name});

  @override
  State<DetalhesPage> createState() => _DetalhesPageState();
}

class _DetalhesPageState extends State<DetalhesPage> {
  Map<String, dynamic>? pokemonData;
  Map<String, dynamic>? speciesData;
  List<Map<String, dynamic>> evolutions = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadPokemon();
  }

  Future<void> _loadPokemon() async {
    try {
      final speciesRes = await http.get(
          Uri.parse('https://pokeapi.co/api/v2/pokemon-species/${widget.name}'));
      if (speciesRes.statusCode != 200) {
        setState(() => loading = false);
        return;
      }

      final specData = json.decode(speciesRes.body);
      final varieties = specData['varieties'] as List<dynamic>?;
      String? pokeUrl;

      if (varieties != null && varieties.isNotEmpty) {
        pokeUrl = varieties.first['pokemon']['url'];
      }

      Map<String, dynamic>? pokeData;
      if (pokeUrl != null) {
        final pokeRes = await http.get(Uri.parse(pokeUrl));
        if (pokeRes.statusCode == 200) {
          pokeData = json.decode(pokeRes.body);
        }
      }

      final evoUrl = specData['evolution_chain']?['url'];
      List<Map<String, dynamic>> evoList = [];
      if (evoUrl != null) {
        final evoRes = await http.get(Uri.parse(evoUrl));
        if (evoRes.statusCode == 200) {
          final evoData = json.decode(evoRes.body);
          evoList = _extractEvolutions(evoData['chain']);
        }
      }

      setState(() {
        pokemonData = pokeData;
        speciesData = specData;
        evolutions = evoList;
        loading = false;
      });
    } catch (e) {
      debugPrint('Erro: $e');
      setState(() => loading = false);
    }
  }

  List<Map<String, dynamic>> _extractEvolutions(Map<String, dynamic> chain) {
    List<Map<String, dynamic>> evoList = [];

    void walk(Map<String, dynamic> node) {
      evoList.add({'name': node['species']['name']});
      if (node['evolves_to'] != null && node['evolves_to'].isNotEmpty) {
        for (var child in node['evolves_to']) {
          walk(child);
        }
      }
    }

    walk(chain);
    return evoList;
  }

  Future<void> _showEvolutionDialog(String name) async {
    final res =
        await http.get(Uri.parse('https://pokeapi.co/api/v2/pokemon/$name'));
    if (res.statusCode != 200) return;

    final data = json.decode(res.body);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name.toUpperCase()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(
              data['sprites']?['front_default'] ?? '',
              height: 100,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported),
            ),
            const SizedBox(height: 8),
            Text("Tipos: ${data['types'].map((t) => t['type']['name']).join(', ')}"),
            Text("Altura: ${data['height']}"),
            Text("Peso: ${data['weight']}"),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Fechar"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (pokemonData == null || speciesData == null) {
      return const Scaffold(
        body: Center(child: Text("Erro ao carregar dados.")),
      );
    }

    final stats = (pokemonData!['stats'] as List)
        .map((s) => {
              'name': s['stat']['name'],
              'value': s['base_stat'],
            })
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name.toUpperCase()),
        backgroundColor: Colors.redAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.network(
                pokemonData!['sprites']?['front_default'] ?? '',
                height: 150,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported, size: 100),
              ),
            ),
            const SizedBox(height: 12),
            Text("Altura: ${pokemonData!['height']}"),
            Text("Peso: ${pokemonData!['weight']}"),
            Text(
                "Tipos: ${pokemonData!['types'].map((t) => t['type']['name']).join(', ')}"),
            const SizedBox(height: 16),
            const Text(
              "Status Base:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            ...stats.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${e['name']}: ${e['value']}"),
                    LinearProgressIndicator(
                      value: (e['value'] as int) / 200,
                      color: Colors.redAccent,
                      backgroundColor: Colors.grey[300],
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
            const Divider(),
            Text("Habitat: ${speciesData!['habitat']?['name'] ?? 'Desconhecido'}"),
            Text("Baby: ${speciesData!['is_baby'] ? 'Sim' : 'Não'}"),
            Text("Lendário: ${speciesData!['is_legendary'] ? 'Sim' : 'Não'}"),
            Text("Místico: ${speciesData!['is_mythical'] ? 'Sim' : 'Não'}"),
            const SizedBox(height: 16),
            const Text("Evoluções:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            if (evolutions.isEmpty)
              const Text("Não possui evoluções.")
            else
              Wrap(
                spacing: 8,
                children: evolutions.map(
                  (e) => ElevatedButton(
                    onPressed: () => _showEvolutionDialog(e['name']),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                    ),
                    child: Text(e['name'].toString()),
                  ),
                ).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
