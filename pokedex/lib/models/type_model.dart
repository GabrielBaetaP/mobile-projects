import 'dart:convert';

TypeList typeListFromJson(String str) =>
    TypeList.fromJson(json.decode(str));

class TypeList {
  List<PokemonType> results;

  TypeList({required this.results});

  factory TypeList.fromJson(Map<String, dynamic> json) => TypeList(
        results: List<PokemonType>.from(
            json["results"].map((x) => PokemonType.fromJson(x))),
      );
}

class PokemonType {
  String name;
  String url;

  PokemonType({required this.name, required this.url});

  factory PokemonType.fromJson(Map<String, dynamic> json) => PokemonType(
        name: json["name"],
        url: json["url"],
      );
}
