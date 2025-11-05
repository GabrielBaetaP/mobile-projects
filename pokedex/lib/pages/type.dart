import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pokedex/models/type_model.dart';
import 'package:pokedex/pages/pokemon.dart';

class TypePage extends StatefulWidget {
  const TypePage({super.key});

  @override
  State<TypePage> createState() => _TypePageState();
}

class _TypePageState extends State<TypePage> {
  List<PokemonType> types = [];
  PokemonType? selectedType;

  @override
  void initState() {
    super.initState();
    fetchTypes();
  }

  Future<void> fetchTypes() async {
    final response = await http.get(Uri.parse('https://pokeapi.co/api/v2/type/'));
    if (response.statusCode == 200) {
      final data = typeListFromJson(response.body);
      setState(() {
        types = data.results;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Filtro por Tipo")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<PokemonType>(
              isExpanded: true,
              value: selectedType,
              hint: const Text("Selecione um tipo"),
              items: types.map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.name.toUpperCase()),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() => selectedType = value);
                if (value != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PokemonListPage(value.url),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
