// lib/widgets/movies/universal_video_player.dart
// Universal video player - Auto-selects best player for each video type

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'youtube_video_player.dart';

class UniversalVideoPlayer extends StatelessWidget {
  final String videoUrl;
  final String? posterUrl;
  final double height;
  final bool autoPlay;

  const UniversalVideoPlayer({
    super.key,
    required this.videoUrl,
    this.posterUrl,
    this.height = 200,
    this.autoPlay = false,
  });

  bool _isYouTubeUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.contains('youtube.com') || lowerUrl.contains('youtu.be');
  }

  @override
  Widget build(BuildContext context) {
    // Use dedicated YouTube player for YouTube videos
    if (_isYouTubeUrl(videoUrl)) {
      return YouTubeVideoPlayer(
        videoUrl: videoUrl,
        posterUrl: posterUrl,
        height: height,
        autoPlay: autoPlay,
      );
    }

    // Use WebView player for other video types
    return _WebViewVideoPlayer(
      videoUrl: videoUrl,
      posterUrl: posterUrl,
      height: height,
      autoPlay: autoPlay,
    );
  }
}

class _WebViewVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final String? posterUrl;
  final double height;
  final bool autoPlay;

  const _WebViewVideoPlayer({
    required this.videoUrl,
    this.posterUrl,
    this.height = 200,
    this.autoPlay = false,
  });

  @override
  State<_WebViewVideoPlayer> createState() => _WebViewVideoPlayerState();
}

class _WebViewVideoPlayerState extends State<_WebViewVideoPlayer> {
  WebViewController? _webViewController;
  bool _isLoading = true;
  bool _hasError = false;
  bool _showPlayer = false;

  @override
  void initState() {
    super.initState();
    // Lock orientation to portrait
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    // Restore orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  String _getEmbedUrl() {
    final url = widget.videoUrl.toLowerCase();

    // Google Drive embed
    if (url.contains('drive.google.com')) {
      if (url.contains('/file/d/')) {
        final fileId = widget.videoUrl.split('/file/d/')[1].split('/')[0];
        return 'https://drive.google.com/file/d/$fileId/preview';
      } else if (url.contains('id=')) {
        final fileId = Uri.parse(widget.videoUrl).queryParameters['id'];
        return 'https://drive.google.com/file/d/$fileId/preview';
      }
    }

    // Direct video URL - wrap in HTML5 video player
    if (url.endsWith('.mp4') || url.endsWith('.m3u8') || url.endsWith('.mov')) {
      return _createVideoPlayerHtml(widget.videoUrl);
    }

    // Default: return original URL
    return widget.videoUrl;
  }

  String _createVideoPlayerHtml(String videoUrl) {
    return 'data:text/html;base64,${_base64Encode('''
      <!DOCTYPE html>
      <html>
      <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <style>
          body { margin: 0; padding: 0; background: #000; }
          video { width: 100%; height: 100vh; object-fit: contain; }
        </style>
      </head>
      <body>
        <video controls ${widget.autoPlay ? 'autoplay' : ''} playsinline>
          <source src="$videoUrl" type="video/mp4">
          Your browser does not support the video tag.
        </video>
      </body>
      </html>
    ''')}';
  }

  String _base64Encode(String text) {
    return Uri.encodeFull(text);
  }

  String _getThumbnailUrl() {
    if (widget.posterUrl != null && widget.posterUrl!.isNotEmpty) {
      return widget.posterUrl!;
    }
    return '';
  }

  void _initializePlayer() {
    if (_showPlayer) return;

    setState(() {
      _showPlayer = true;
      _isLoading = true;
      _hasError = false;
    });

    try {
      final embedUrl = _getEmbedUrl();
      
      _webViewController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              setState(() => _isLoading = true);
            },
            onPageFinished: (String url) {
              setState(() => _isLoading = false);
            },
            onWebResourceError: (WebResourceError error) {
              debugPrint('WebView error: ${error.description}');
              setState(() {
                _hasError = true;
                _isLoading = false;
              });
            },
          ),
        )
        ..loadRequest(Uri.parse(embedUrl));

      // Timeout after 10 seconds
      Future.delayed(const Duration(seconds: 10), () {
        if (mounted && _isLoading) {
          setState(() {
            _hasError = true;
            _isLoading = false;
          });
        }
      });
    } catch (e) {
      debugPrint('Error initializing player: $e');
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _openInBrowser() async {
    try {
      final uri = Uri.parse(widget.videoUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error opening in browser: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videoUrl.isEmpty) {
      return _buildEmptyState();
    }

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _showPlayer ? _buildPlayer() : _buildThumbnail(),
      ),
    );
  }

  Widget _buildThumbnail() {
    final thumbnailUrl = _getThumbnailUrl();

    return GestureDetector(
      onTap: _initializePlayer,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (thumbnailUrl.isNotEmpty)
            Image.network(
              thumbnailUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildEmptyState(),
            )
          else
            _buildEmptyState(),
          
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                ],
              ),
            ),
          ),
          
          Center(
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 45,
              ),
            ),
          ),
          
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_getVideoIcon(), color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    _getVideoTypeLabel(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayer() {
    if (_hasError) {
      return _buildErrorState();
    }

    return Stack(
      children: [
        if (_webViewController != null)
          WebViewWidget(controller: _webViewController!),
        
        if (_isLoading)
          Container(
            color: Colors.black87,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Đang tải video...',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        
        Positioned(
          top: 8,
          right: 8,
          child: IconButton(
            onPressed: () => setState(() => _showPlayer = false),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Container(
      color: Colors.grey[900],
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 50, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Không thể tải video',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vui lòng thử lại hoặc mở trong trình duyệt',
              style: TextStyle(color: Colors.white70, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showPlayer = false;
                      _hasError = false;
                    });
                    Future.delayed(
                      const Duration(milliseconds: 100),
                      _initializePlayer,
                    );
                  },
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Thử lại'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _openInBrowser,
                  icon: const Icon(Icons.open_in_browser, size: 18),
                  label: const Text('Mở trình duyệt'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      color: Colors.grey[900],
      child: const Center(
        child: Icon(Icons.videocam_off, size: 50, color: Colors.grey),
      ),
    );
  }

  IconData _getVideoIcon() {
    final url = widget.videoUrl.toLowerCase();
    if (url.contains('drive.google.com')) {
      return Icons.cloud_outlined;
    }
    return Icons.video_library_outlined;
  }

  String _getVideoTypeLabel() {
    final url = widget.videoUrl.toLowerCase();
    if (url.contains('drive.google.com')) {
      return 'Drive';
    }
    return 'Video';
  }
}
