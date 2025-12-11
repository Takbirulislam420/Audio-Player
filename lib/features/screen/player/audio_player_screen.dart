import 'package:audio_player_app/features/screen/audio_list/audio_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:rxdart/rxdart.dart';

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({super.key});

  @override
  AudioPlayerScreenState createState() => AudioPlayerScreenState();
}

class AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final AudioPlayer _player = AudioPlayer();

  // Playlist URLs
  final List<String> _playlistUrls = [
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
  ];

  late ConcatenatingAudioSource _playlistSource;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<bool> requestPermission() async {
    var status = await Permission.storage.request();
    if (status.isGranted) {
      return true;
    } else {
      return false;
    }
  }

  Future<void> _initializePlayer() async {
    _playlistSource = ConcatenatingAudioSource(
      children: _playlistUrls
          .map((url) => AudioSource.uri(Uri.parse(url)))
          .toList(),
    );

    await _player.setAudioSource(_playlistSource);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  // Combine position streams
  Stream<PositionData> get _positionDataStream =>
      Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
        _player.positionStream,
        _player.bufferedPositionStream,
        _player.durationStream,
        (position, buffered, duration) =>
            PositionData(position, buffered, duration ?? Duration.zero),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Audio Player"),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AudioListScreen()),
              );
            },
            icon: Icon(Icons.list),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ALBUM ART
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                'https://picsum.photos/300/300',
                height: 300,
                width: 300,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 40),

            // TITLE
            const Text(
              "Sample Song",
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            const Text(
              "Artist Name",
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const SizedBox(height: 30),

            // SLIDER
            StreamBuilder<PositionData>(
              stream: _positionDataStream,
              builder: (context, snapshot) {
                final data =
                    snapshot.data ??
                    PositionData(Duration.zero, Duration.zero, Duration.zero);

                return Column(
                  children: [
                    Slider(
                      min: 0.0,
                      max: data.duration.inMilliseconds.toDouble(),
                      value: data.position.inMilliseconds
                          .clamp(0, data.duration.inMilliseconds)
                          .toDouble(),
                      onChanged: (value) {
                        _player.seek(Duration(milliseconds: value.toInt()));
                      },
                      activeColor: Colors.greenAccent,
                      inactiveColor: Colors.white24,
                    ),

                    // TIME LABELS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(data.position),
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          _formatDuration(data.duration),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 30),

            // CONTROL BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Previous
                IconButton(
                  icon: const Icon(
                    Icons.skip_previous,
                    color: Colors.white,
                    size: 40,
                  ),
                  onPressed: () async {
                    try {
                      await _player.seekToPrevious();
                    } catch (_) {
                      // No previous track, ignore
                    }
                  },
                ),

                // Play / Pause
                StreamBuilder<PlayerState>(
                  stream: _player.playerStateStream,
                  builder: (context, snapshot) {
                    final playing = snapshot.data?.playing ?? false;
                    return IconButton(
                      icon: Icon(
                        playing
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                        color: Colors.greenAccent,
                        size: 70,
                      ),
                      onPressed: playing ? _player.pause : _player.play,
                    );
                  },
                ),

                // Next
                IconButton(
                  icon: const Icon(
                    Icons.skip_next,
                    color: Colors.white,
                    size: 40,
                  ),
                  onPressed: () async {
                    try {
                      await _player.seekToNext();
                    } catch (_) {
                      // No next track, ignore
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Format time as mm:ss
  String _formatDuration(Duration duration) {
    String two(int n) => n.toString().padLeft(2, '0');
    final minutes = two(duration.inMinutes.remainder(60));
    final seconds = two(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }
}

class PositionData {
  final Duration position;
  final Duration buffered;
  final Duration duration;

  PositionData(this.position, this.buffered, this.duration);
}
