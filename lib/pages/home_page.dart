import 'package:flutter/material.dart';

import 'package:hello_world_app/pages/first_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Center(
              child: Text(
                "2-rst page",
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold),)),
          backgroundColor: Colors.purple),
      body: Center(
        child: ElevatedButton(
            onPressed: (){
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => FirstPage()));
            },
            child:  Text("press")),
      ),
    );
  }
}