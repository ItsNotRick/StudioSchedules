import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlaybackSnapshot {
  const VideoPlaybackSnapshot({
    this.isInitialized = false,
    this.isPlaying = false,
    this.isLooping = false,
    this.playbackSpeed = 1.0,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.aspectRatio = 9 / 16,
    this.hasError = false,
    this.errorDescription,
  });

  final bool isInitialized;
  final bool isPlaying;
  final bool isLooping;
  final double playbackSpeed;
  final Duration position;
  final Duration duration;
  final double aspectRatio;
  final bool hasError;
  final String? errorDescription;
}

/// Thin wrapper around [VideoPlayerController] so editor & player screens
/// can be tested cleanly without native platform channels.
abstract class VideoPlaybackHandle {
  ValueNotifier<VideoPlaybackSnapshot> get state;

  Future<void> initialize();
  Future<void> play();
  Future<void> pause();
  Future<void> seekTo(Duration position);
  Future<void> setLooping(bool looping);
  Future<void> setPlaybackSpeed(double speed);
  Widget buildVideoView();
  Future<void> dispose();
}

typedef VideoPlaybackFactory = VideoPlaybackHandle Function(File file);

VideoPlaybackHandle defaultVideoPlaybackFactory(File file) =>
    _FlutterVideoPlaybackHandle(file);

class _FlutterVideoPlaybackHandle implements VideoPlaybackHandle {
  _FlutterVideoPlaybackHandle(File file)
      : _controller = VideoPlayerController.file(file) {
    _controller.addListener(_sync);
  }

  final VideoPlayerController _controller;

  @override
  final ValueNotifier<VideoPlaybackSnapshot> state =
      ValueNotifier(const VideoPlaybackSnapshot());

  void _sync() {
    final v = _controller.value;
    final ratio = v.aspectRatio > 0 ? v.aspectRatio : 9 / 16;
    state.value = VideoPlaybackSnapshot(
      isInitialized: v.isInitialized,
      isPlaying: v.isPlaying,
      isLooping: v.isLooping,
      playbackSpeed: v.playbackSpeed,
      position: v.position,
      duration: v.duration,
      aspectRatio: ratio,
      hasError: v.hasError,
      errorDescription: v.errorDescription,
    );
  }

  @override
  Future<void> initialize() async {
    await _controller.initialize();
    _sync();
  }

  @override
  Future<void> play() => _controller.play();

  @override
  Future<void> pause() => _controller.pause();

  @override
  Future<void> seekTo(Duration position) => _controller.seekTo(position);

  @override
  Future<void> setLooping(bool looping) => _controller.setLooping(looping);

  @override
  Future<void> setPlaybackSpeed(double speed) =>
      _controller.setPlaybackSpeed(speed);

  @override
  Widget buildVideoView() => VideoPlayer(_controller);

  @override
  Future<void> dispose() async {
    _controller.removeListener(_sync);
    await _controller.dispose();
    state.dispose();
  }
}
