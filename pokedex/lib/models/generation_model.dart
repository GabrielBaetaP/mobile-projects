import 'dart:convert';

GenerationModel generationModelFromJson(String str) =>
    GenerationModel.fromJson(json.decode(str));

String generationModelToJson(GenerationModel data) =>
    json.encode(data.toJson());

class GenerationModel {
  int id;
  String name;
  List<Species> pokemonSpecies;

  GenerationModel({
    required this.id,
    required this.name,
    required this.pokemonSpecies,
  });

  factory GenerationModel.fromJson(Map<String, dynamic> json) => GenerationModel(
        id: json["id"] ?? 0,
        name: json["name"] ?? 'unknown',
        // Proteção contra 'pokemon_species' nulo ou ausente
        pokemonSpecies: json["pokemon_species"] == null
            ? [] // Retorna lista vazia se for nulo
            : List<Species>.from(
                json["pokemon_species"].map((x) => Species.fromJson(x))),
      );
  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "pokemon_species":
            List<dynamic>.from(pokemonSpecies.map((x) => x.toJson())),
      };
}

class Species {
  String? name;
  String? url;

  Species({
    required this.name,
    required this.url,
  });

  factory Species.fromJson(Map<String, dynamic> json) => Species(
        name: json["name"],
        url: json["url"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "url": url,
      };
}

