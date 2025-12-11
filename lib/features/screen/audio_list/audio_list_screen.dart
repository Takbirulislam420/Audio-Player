import 'package:flutter/material.dart';

class AudioListScreen extends StatefulWidget {
  const AudioListScreen({super.key});

  @override
  State<AudioListScreen> createState() => _AudioListScreenState();
}

class _AudioListScreenState extends State<AudioListScreen> {
  final List<Map<String, String>> songs = [
    {'title': 'Song 1', 'artist': 'Artist 1'},
    {'title': 'Song 2', 'artist': 'Artist 2'},
    {'title': 'Song 3', 'artist': 'Artist 3'},
    {'title': 'Song 4', 'artist': 'Artist 4'},
    {'title': 'Song 5', 'artist': 'Artist 5'},
    {'title': 'Song 6', 'artist': 'Artist 6'},
    {'title': 'Song 7', 'artist': 'Artist 7'},
    {'title': 'Song 8', 'artist': 'Artist 8'},
    {'title': 'Song 9', 'artist': 'Artist 9'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Songs List")),
      body: SafeArea(
        child: Column(
          children: [
            // Horizontal List
            Container(
              height: 110,
              color: Colors.white,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: songs.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: SizedBox(
                      width: 100,
                      height: 100,
                      child: Card(
                        color: Colors.blueAccent,
                        child: Center(
                          child: Text(
                            songs[index]['title']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Song List",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Vertical List
            // Wrap ListView in Expanded to give it remaining space
            Expanded(
              child: ListView.builder(
                itemCount: songs.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: const Icon(Icons.audiotrack),
                    title: Text(songs[index]['title']!),
                    subtitle: Text(songs[index]['artist']!),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
