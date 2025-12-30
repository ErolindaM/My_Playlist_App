import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Music Player',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.greenAccent,
      ),
      home: const PlaylistScreen(),
    );
  }
}

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key});

  @override
  _PlaylistScreenState createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final AudioPlayer _player = AudioPlayer();

  // Lista me info më të plota
  final List<Map<String, String>> _playlist = [
    {'title': 'You talk', 'artist': 'Erik Liden', 'path': 'assets/song1.mp3'},
    {'title': 'Walking on Clouds', 'artist': 'Keith LuBrant', 'path': 'assets/song2.mp3'},
    {'title': 'Here for it', 'artist': 'Andree Amos', 'path': 'assets/song3.mp3',},
  ];

  int _currentIndex = 0;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    _setupPlayer();
  }

  Future<void> _setupPlayer() async {
    try {
      await _player.setAsset(_playlist[_currentIndex]['path']!);
    } catch (e) {
      print("Gabim gjate ngarkimit: $e");
    }
  }

  void _playSong(int index) async {
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
      await _player.setAsset(_playlist[index]['path']!);
    }
    _player.play();
    setState(() => isPlaying = true);
  }

  void _togglePlay() {
    if (isPlaying) {
      _player.pause();
    } else {
      _player.play();
    }
    setState(() => isPlaying = !isPlaying);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Text(
                'My Playlist',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            Expanded(
              child: ListView.builder(
                itemCount: _playlist.length,
                itemBuilder: (context, index) {
                  bool isSelected = _currentIndex == index;
                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.greenAccent.withOpacity(0.1)
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(10),
                      leading: Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.music_note,
                          color: Colors.greenAccent,
                        ),
                      ),
                      title: Text(
                        _playlist[index]['title']!,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.greenAccent : Colors.white,
                        ),
                      ),
                      subtitle: Text(
                        _playlist[index]['artist']!,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: isSelected && isPlaying
                          ? const Icon(
                              Icons.equalizer,
                              color: Colors.greenAccent,
                            )
                          : const Icon(
                              Icons.play_circle_outline,
                              color: Colors.grey,
                            ),
                      onTap: () => _playSong(index),
                    ),
                  );
                },
              ),
            ),

            _bottomPlayerBar(),
          ],
        ),
      ),
    );
  }

  Widget _bottomPlayerBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.music_video, color: Colors.greenAccent, size: 40),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _playlist[_currentIndex]['title']!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  _playlist[_currentIndex]['artist']!,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              size: 45,
            ),
            color: Colors.greenAccent,
            onPressed: _togglePlay,
          ),
        ],
      ),
    );
  }
}
