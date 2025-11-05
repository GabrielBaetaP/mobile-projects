// lib/pages/pokemon.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pokedex/models/generation_model.dart';
import 'package:pokedex/pages/detalhes.dart';

class PokemonListPage extends StatefulWidget {
  final String apiUrl; 

  const PokemonListPage(this.apiUrl, {super.key});

  @override
  State<PokemonListPage> createState() => _PokemonListPageState();
}

class _PokemonListPageState extends State<PokemonListPage> {
  List<Map<String, dynamic>> allPokemons = [];
  int currentPage = 0;
  static const int pageSize = 50;
  bool loading = true;
  String? errorMsg;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      errorMsg = null;
      allPokemons = [];
    });

    try {
      final res = await http.get(Uri.parse(widget.apiUrl));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');

      final data = json.decode(res.body);

      List<dynamic> items = [];

      if (data is Map && data['pokemon_species'] != null) {
        items = List.from(data['pokemon_species']); 
      }
      else if (data is Map && data['pokemon'] != null) {
        items = List.from(data['pokemon'].map((p) => p['pokemon']));
      }
      else if (data is Map && data['id'] != null && data['sprites'] != null) {
        final entry = {
          'id': data['id'],
          'name': data['name'],
          'image': data['sprites']?['front_default'],
        };
        items = [entry];
      }
      else if (data is Map && data['varieties'] != null) {
        items = [ {'speciesData': data} ]; 
      }
      else if (data is Map && data['results'] != null) {
        items = List.from(data['results']);
      } else {
        throw Exception('Formato de resposta não suportado');
      }

      final futures = items.map((item) async {
        try {
          if (item is Map && item.containsKey('id') && item.containsKey('name')) {
            return {
              'id': item['id'],
              'name': item['name'],
              'image': item['image'],
            };
          }

          if (item is Map && item.containsKey('speciesData')) {
            final speciesData = item['speciesData'];
            final defaultVar = (speciesData['varieties'] as List?)?.firstWhere(
                (v) => v['is_default'] == true,
                orElse: () => (speciesData['varieties']?.isNotEmpty ?? false) ? speciesData['varieties'][0] : null);
            if (defaultVar == null) return null;
            final pokemonUrl = defaultVar['pokemon']?['url'];
            if (pokemonUrl == null) return null;
            final pokemonRes = await http.get(Uri.parse(pokemonUrl));
            if (pokemonRes.statusCode != 200) return null;
            final pokemonData = json.decode(pokemonRes.body);
            return {
              'id': pokemonData['id'],
              'name': pokemonData['name'],
              'image': pokemonData['sprites']?['front_default'],
            };
          }

          final String? url = (item is Map) ? (item['url'] as String?) : null;
          if (url == null) return null;

          if (url.contains('/pokemon-species/')) {
            final speciesRes = await http.get(Uri.parse(url));
            if (speciesRes.statusCode != 200) return null;
            final speciesData = json.decode(speciesRes.body);

            final defaultVar = (speciesData['varieties'] as List?)?.firstWhere(
                (v) => v['is_default'] == true,
                orElse: () => (speciesData['varieties']?.isNotEmpty ?? false) ? speciesData['varieties'][0] : null);
            if (defaultVar == null) return null;
            final pokemonUrl = defaultVar['pokemon']?['url'];
            if (pokemonUrl == null) return null;
            final pokemonRes = await http.get(Uri.parse(pokemonUrl));
            if (pokemonRes.statusCode != 200) return null;
            final pokemonData = json.decode(pokemonRes.body);
            return {
              'id': pokemonData['id'],
              'name': pokemonData['name'],
              'image': pokemonData['sprites']?['front_default'],
            };
          }

          if (url.contains('/pokemon/')) {
            final pokemonRes = await http.get(Uri.parse(url));
            if (pokemonRes.statusCode != 200) return null;
            final pokemonData = json.decode(pokemonRes.body);
            return {
              'id': pokemonData['id'],
              'name': pokemonData['name'],
              'image': pokemonData['sprites']?['front_default'],
            };
          }

          final genericRes = await http.get(Uri.parse(url));
          if (genericRes.statusCode != 200) return null;
          final genericData = json.decode(genericRes.body);

          if (genericData != null && genericData['varieties'] != null) {
            final defaultVar = (genericData['varieties'] as List?)?.firstWhere(
                (v) => v['is_default'] == true,
                orElse: () => (genericData['varieties']?.isNotEmpty ?? false) ? genericData['varieties'][0] : null);
            if (defaultVar == null) return null;
            final pokemonUrl = defaultVar['pokemon']?['url'];
            if (pokemonUrl == null) return null;
            final pokemonRes = await http.get(Uri.parse(pokemonUrl));
            if (pokemonRes.statusCode != 200) return null;
            final pokemonData = json.decode(pokemonRes.body);
            return {
              'id': pokemonData['id'],
              'name': pokemonData['name'],
              'image': pokemonData['sprites']?['front_default'],
            };
          }

          if (genericData != null && genericData['sprites'] != null) {
            return {
              'id': genericData['id'],
              'name': genericData['name'],
              'image': genericData['sprites']?['front_default'],
            };
          }

          return null;
        } catch (e) {
          debugPrint('erro item: $e');
          return null;
        }
      }).toList();

      final rawResults = await Future.wait(futures);
      final results = rawResults.whereType<Map<String, dynamic>>().toList();

      results.sort((a, b) {
        final int idA = (a['id'] is int) ? a['id'] as int : 999999;
        final int idB = (b['id'] is int) ? b['id'] as int : 999999;
        return idA.compareTo(idB);
      });

      setState(() {
        allPokemons = results;
      });
    } catch (e) {
      setState(() {
        errorMsg = e.toString();
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final start = currentPage * pageSize;
    final end = (start + pageSize > allPokemons.length) ? allPokemons.length : start + pageSize;
    final currentPokemons = allPokemons.isEmpty ? [] : allPokemons.sublist(start, end);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titleFromUrl(widget.apiUrl)),
      ),
      body: loading ? const Center(child: CircularProgressIndicator()) : (errorMsg != null) ? Center(child: Text('Erro: $errorMsg'))
      : Column(
        children: [
          Expanded(child: currentPokemons.isEmpty ? const Center(child: Text('Nenhum Pokémon encontrado.'))
            : ListView.builder(
                itemCount: currentPokemons.length,
                itemBuilder: (context, index) {
                  final p = currentPokemons[index];
                  final image = p['image'] as String?;
                  final name = p['name'] as String? ?? 'unknown';
                  final id = p['id'] as int?;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                    child: ListTile(
                      leading: image != null
                          ? Image.network(image, width: 56, height: 56, fit: BoxFit.contain,
                              errorBuilder: (c, e, s) => const Icon(Icons.broken_image))
                          : const Icon(Icons.image_not_supported, size: 40),
                      title: Text('#${id ?? '?'} ${_cap(name)}'),
                      trailing: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetalhesPage(name: name),
                            ),
                          );
                        },
                        child: const Text('Detalhes'),
                      ),
                    ),
                  );
                },
              ),
          ),
          if (allPokemons.length > pageSize)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Colors.grey.shade100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: currentPage > 0 ? () => setState(() => currentPage--) : null,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Text('Página ${currentPage + 1} de ${(allPokemons.length / pageSize).ceil()}'),
                  IconButton(
                    onPressed: end < allPokemons.length ? () => setState(() => currentPage++) : null,
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _titleFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      if (segs.isEmpty) return 'Pokémons';
      return '';
    } catch (_) {
      return 'Pokémons';
    }
  }

  String _cap(String s) => s.isEmpty ? s : (s[0].toUpperCase() + s.substring(1));
}
