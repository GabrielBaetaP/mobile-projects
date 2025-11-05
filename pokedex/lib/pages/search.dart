import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pokedex/pages/detalhes.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _results = [];

  Future<void> _searchPokemon() async {
    final query = _controller.text.trim().toLowerCase();
    if (query.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _results = [];
    });

    try {
      final isNumber = int.tryParse(query) != null;
      final directUrl = 'https://pokeapi.co/api/v2/pokemon/$query';

      final directRes = await http.get(Uri.parse(directUrl));
      if (directRes.statusCode == 200) {
        final data = json.decode(directRes.body);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalhesPage(name: data['name']),
          ),
        );
        return;
      }

      final listRes = await http.get(
        Uri.parse('https://pokeapi.co/api/v2/pokemon?limit=10000'),
      );

      if (listRes.statusCode == 200) {
        final listData = json.decode(listRes.body);
        final all = (listData['results'] as List);

        final filtered = all
            .where((p) => p['name'].toString().contains(query))
            .take(20) 
            .toList();

        if (filtered.isEmpty) {
          setState(() => _error = 'Nenhum Pokémon encontrado.');
        } else {
          final futures = filtered.map((p) async {
            final res = await http.get(Uri.parse(p['url']));
            if (res.statusCode == 200) {
              final pokeData = json.decode(res.body);
              return {
                'name': p['name'],
                'image': pokeData['sprites']['front_default'],
              };
            }
            return {'name': p['name'], 'image': null};
          }).toList();

          final results = await Future.wait(futures);
          setState(() => _results = results);
        }
      } else {
        setState(() => _error = 'Erro na busca.');
      }
    } catch (e) {
      setState(() => _error = 'Erro: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Buscar Pokémon")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Digite o nome ou número do Pokémon",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchPokemon,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (_) => _searchPokemon(),
            ),
            const SizedBox(height: 20),
            if (_loading)
              const CircularProgressIndicator()
            else if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red))
            else if (_results.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (_, i) {
                    final p = _results[i];
                    return ListTile(
                      leading: p['image'] != null
                          ? Image.network(p['image'], width: 50, height: 50)
                          : const Icon(Icons.catching_pokemon, size: 40),
                      title: Text(p['name'].toString().toUpperCase()),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetalhesPage(name: p['name']),
                          ),
                        );
                      },
                    );
                  },
                ),
              )
          ],
        ),
      ),
    );
  }
}
