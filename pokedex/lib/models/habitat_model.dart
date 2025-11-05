import 'dart:convert';

HabitatList habitatListFromJson(String str) =>
    HabitatList.fromJson(json.decode(str));

class HabitatList {
  List<Habitat> results;

  HabitatList({required this.results});

  factory HabitatList.fromJson(Map<String, dynamic> json) => HabitatList(
        results: List<Habitat>.from(
            json["results"].map((x) => Habitat.fromJson(x))),
      );
}

class Habitat {
  String name;
  String url;

  Habitat({required this.name, required this.url});

  factory Habitat.fromJson(Map<String, dynamic> json) => Habitat(
        name: json["name"],
        url: json["url"],
      );
}
