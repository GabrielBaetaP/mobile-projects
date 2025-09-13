import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

List<String> options = ['pedra', 'papel', 'tesoura'];

String machine(){
  int val = Random().nextInt(options.length);
  return options[val];
}

int game(String me, String enemy){
  if(enemy == me) return 0;
  else{
    int val_me = options.indexOf(me);
    int val_enemy = options.indexOf(enemy);

    if(val_me == (2+val_enemy)%3) return -1;
    return 1;
  }
}

String result_string(int val){
  if(val == -1) return 'You Lose!';
  else if(val == 0) return 'Draw!';
  else if(val == 1) return 'You Win!';
  else return '';
}

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  String enemy = "default";
  String result_str = '';
  int result = -2;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color.fromARGB(255, 9, 58, 131),
        body: Column(
          children: [
            Container(
              color: const Color.fromARGB(255, 10, 64, 146),
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(top: 10.0, bottom: 10.0, left: 15.0),
                child: Text(
                  "JoKenPo",
                  style: GoogleFonts.roboto(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(top: 45.0, bottom: 50.0),
                child: Text(
                  "Choose your move",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Wrap(
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(onTap: (){
                    setState(() {
                      enemy = machine();
                      result = game('pedra', enemy);
                      result_str = result_string(result);
                      print(enemy);
                    });
                  },
                  child: Image.asset('./assets/images/pedra.png', height: 100),
                  ),
                ),
                SizedBox(width: 20),

                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(onTap: (){
                    setState(() {
                      enemy = machine();
                      result = game('papel', enemy);
                      result_str = result_string(result);
                      print(enemy);
                    });
                  },
                  child: Image.asset('./assets/images/papel.png', height: 100),
                  ),
                ),

                SizedBox(width: 20),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(onTap: (){
                    setState(() {
                      enemy = machine();
                      result = game('tesoura', enemy);
                      result_str = result_string(result);
                      print(enemy);
                    });
                  },
                  child: Image.asset('./assets/images/tesoura.png', height: 100),
                  ),
                ),
              ]
            ),
            SizedBox(
              width: double.infinity,
              child: Padding(
              padding: const EdgeInsets.only(top: 50.0, bottom: 30.0),
                child: Text(
                  "Enemy:",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.normal
                  ) 
                ),
              ),
            ),

            Column(
              children: [
                Image.asset('./assets/images/$enemy.png', height: 100),
                SizedBox(
                  width: double.infinity,
                  child: Padding(
                  padding: const EdgeInsets.only(top: 30.0, bottom: 25.0),
                    child: Text(
                      result_str,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        color: result == 1 ? const Color.fromARGB(255, 59, 180, 63) : result == 0 ? const Color.fromARGB(255, 189, 188, 188) : const Color.fromARGB(255, 177, 27, 17),
                        fontSize: 28,
                        fontWeight: FontWeight.bold
                      ) 
                    ),
                  ),
                ),
              ],
            )
        ],
        )
      );
  }
}
