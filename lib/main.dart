import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const MyHomePage(title: 'SpaceX'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}


class Rocket {
  final String name;
  final List<String> flickr_images;


  const Rocket({required this.name, required this.flickr_images });

  factory Rocket.fromJson(Map<String, dynamic> j) => Rocket(
      name: j['name'] as String,
      flickr_images: (j['flickr_images'] as List<dynamic>).map((e) => e as String).toList(),
  );
}

Future<List<Rocket>> fetchRockets() async {
  final uri = Uri.parse('https://api.spacexdata.com/v4/rockets');
  final res = await http.get(uri).timeout(const Duration(seconds: 10));

  if (res.statusCode == 200) {
    final b = res.body;
    final List<dynamic> json = jsonDecode(b);
    final r = json.map((j) => Rocket.fromJson(j)).toList();
    r.shuffle(Random());
    return r;
  } else {
    throw Exception('Failed to load album (HTTP ${res.statusCode})');
  }
}


class _MyHomePageState extends State<MyHomePage> {
  late Future<List<Rocket>> _futureRockets;

  @override
  void initState() {
    super.initState();
    _futureRockets = fetchRockets();
  }

  retry() {
    setState(() {
      _futureRockets = fetchRockets();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: FutureBuilder<List<Rocket>>(
          future: _futureRockets,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return RefreshProgressIndicator();
            if (snapshot.hasError)
              return Center(
                child: Column(
                  children: [
                    Text("Error: " + snapshot.error.toString()),
                    FilledButton(onPressed: () {
                      retry();
                    }, child: Text("Retry"))
                  ],
                ),
              );
            return ListView(
              padding: EdgeInsetsGeometry.all(10),
              children: snapshot.data!.map((rocket) {
                return Card(
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(10),
                    child: Column(
                      children: [
                        Text(rocket.name),
                        Image.network(rocket.flickr_images[1]),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: () {
        retry();
      }, child: Text("Retry"),),
    );
  }
}
