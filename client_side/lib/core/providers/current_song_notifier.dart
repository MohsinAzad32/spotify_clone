import 'package:client_side/features/home/models/song_model.dart';
import 'package:client_side/features/home/repository/home_local_repository.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:just_audio/just_audio.dart';

part 'current_song_notifier.g.dart';

@riverpod
class CurrentSongNotifier extends _$CurrentSongNotifier {
  AudioPlayer audioPlayer = AudioPlayer(); // public now ✅
  bool isPlaying = false;
  late HomeLocalRepository _homeLocalRepository;

  @override
  SongModel? build() {
    // Attach the listener only once
    _homeLocalRepository = ref.watch(homeLocalRepositoryProvider);
    audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        audioPlayer.seek(Duration.zero);
        audioPlayer.pause();
        isPlaying = false;
        this.state = this.state?.copyWith(hex_code: this.state?.hex_code);
      }
    });
    return null;
  }

  Future<void> updateSong({required SongModel song}) async {
    await audioPlayer.stop();
    try {
      final audioSource = AudioSource.uri(
        Uri.parse(song.song_url),
        tag: MediaItem(
          id: song.id,
          title: song.song_name,
          artUri: Uri.parse(song.thumbnail_url),
          artist: song.artist,
        ),
      );
      await audioPlayer.setAudioSource(audioSource);
      _homeLocalRepository.uploadLocalSong(song: song);
      audioPlayer.play();
      isPlaying = true;
      state = song;
    } catch (e) {
      print("Error playing song: $e");
    }
  }

  void playPause() {
    if (!audioPlayer.playing) {
      audioPlayer.play();
      isPlaying = true;
    } else {
      audioPlayer.pause();
      isPlaying = false;
    }
    state = state?.copyWith(hex_code: state?.hex_code);
  }

  void seek(double val) {
    audioPlayer.seek(
      Duration(
        milliseconds: (val * audioPlayer.duration!.inMilliseconds).toInt(),
      ),
    );
  }
}
