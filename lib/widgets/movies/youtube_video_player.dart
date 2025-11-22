// lib/widgets/movies/youtube_video_player.dart
// Dedicated YouTube player using youtube_player_flutter package

import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class YouTubeVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final String? posterUrl;
  final double height;
  final bool autoPlay;

  const YouTubeVideoPlayer({
    super.key,
    required this.videoUrl,
    this.posterUrl,
    this.height = 200,
    this.autoPlay = false,
  });

  @override
  State<YouTubeVideoPlayer> createState() => _YouTubeVideoPlayerState();
}

class _YouTubeVideoPlayerState extends State<YouTubeVideoPlayer> {
  YoutubePlayerController? _controller;
  bool _isPlayerReady = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _initializePlayer() {
    try {
      final videoId = YoutubePlayer.convertUrlToId(widget.videoUrl);
      
      if (videoId == null) {
        setState(() => _hasError = true);
        return;
      }

      _controller = YoutubePlayerController(
        initialVideoId: videoId,
        flags: YoutubePlayerFlags(
          autoPlay: widget.autoPlay,
          mute: false,
          enableCaption: true,
          controlsVisibleAtStart: true,
          hideControls: false,
          hideThumbnail: false,
          forceHD: false,
          loop: false,
        ),
      )..addListener(_listener);

    } catch (e) {
      debugPrint('Error initializing YouTube player: $e');
      setState(() => _hasError = true);
    }
  }

  void _listener() {
    if (_controller != null && mounted) {
      if (_controller!.value.isReady && !_isPlayerReady) {
        setState(() => _isPlayerReady = true);
      }
      
      if (_controller!.value.hasError) {
        setState(() => _hasError = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError || _controller == null) {
      return _buildErrorState();
    }

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: YoutubePlayer(
          controller: _controller!,
          showVideoProgressIndicator: true,
          progressIndicatorColor: Colors.red,
          progressColors: const ProgressBarColors(
            playedColor: Colors.red,
            handleColor: Colors.redAccent,
          ),
          onReady: () {
            setState(() => _isPlayerReady = true);
          },
          onEnded: (data) {
            // Video ended
          },
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 50, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Không thể tải video YouTube',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Video có thể bị chặn hoặc không tồn tại',
              style: TextStyle(color: Colors.white70, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _isPlayerReady = false;
                });
                _initializePlayer();
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
