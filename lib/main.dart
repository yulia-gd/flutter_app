import 'package:flutter/material.dart';
import 'package:hello_world_app/pages/first_page.dart';
import 'package:hello_world_app/pages/home_page.dart';
import 'package:hello_world_app/pages/settings_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context){
    return  MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FirstPage(),
      routes: {
        '/homepage': (context) => HomePage(),
        '/settingspage': (context) => SettingsPage()
      },
      /*Scaffold(
        backgroundColor: Colors.deepPurple[100],
        appBar: AppBar(
          title: Center(
              child: Text(
                "My first app", 
                style: TextStyle(
                    color: Colors.white, 
                    fontWeight: FontWeight.bold),)),
          backgroundColor: Colors.purpleAccent,
          leading: Icon(Icons.menu, color: Colors.white,),
          actions: [
            IconButton(onPressed: () {}, icon: Icon(Icons.logout, color: Colors.white,))
          ],
        ),
        body:
            ListView(

              children: [
                GestureDetector(
                  onTap: (){

                  },
                child: Container(
                  width: 300,
                  decoration: BoxDecoration(
                      color: Colors.purpleAccent[200],
                      borderRadius: BorderRadius.circular(20)
                  ),
                  child: Icon(
                    Icons.favorite,
                    color: Colors.black,
                    size: 70,
                  )

        )
                ),

                   Container(
                      width: 300,
                      decoration: BoxDecoration(
                          color: Colors.purpleAccent[200],
                          borderRadius: BorderRadius.circular(77)
                      ),
                      child: Icon(
                        Icons.favorite,
                        color: Colors.blueAccent,
                        size: 70,


                  ),

                ),
                ],
            )

      ),*/
    );
  }
}
