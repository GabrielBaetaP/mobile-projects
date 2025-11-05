import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pokedex/models/habitat_model.dart';
import 'package:pokedex/pages/pokemon.dart';

class HabitatPage extends StatefulWidget {
  const HabitatPage({super.key});

  @override
  State<HabitatPage> createState() => _HabitatPageState();
}

class _HabitatPageState extends State<HabitatPage> {
  List<Habitat> habitats = [];
  Habitat? selectedHabitat;

  @override
  void initState() {
    super.initState();
    fetchHabitats();
  }

  Future<void> fetchHabitats() async {
    final response = await http.get(Uri.parse('https://pokeapi.co/api/v2/pokemon-habitat/'));
    if (response.statusCode == 200) {
      final data = habitatListFromJson(response.body);
      setState(() {
        habitats = data.results;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Filtro por Habitat")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<Habitat>(
              isExpanded: true,
              value: selectedHabitat,
              hint: const Text("Selecione um habitat"),
              items: habitats
                  .map((h) => DropdownMenuItem(
                    value: h,
                    child: Text(h.name.toUpperCase()),
                  )).toList(),
              onChanged: (value) {
                setState(() => selectedHabitat = value);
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
