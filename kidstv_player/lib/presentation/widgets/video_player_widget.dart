import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/constants/app_colors.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String youtubeId;
  final bool autoPlay;
  final int startAtSeconds;
  final Function(int currentTime, int totalDuration)? onProgress;
  final VoidCallback? onEnded;
  final Function(bool isPlaying)? onStateChanged;

  const VideoPlayerWidget({
    super.key,
    required this.youtubeId,
    this.autoPlay = true,
    this.startAtSeconds = 0,
    this.onProgress,
    this.onEnded,
    this.onStateChanged,
  });

  @override
  State<VideoPlayerWidget> createState() => VideoPlayerWidgetState();
}

class VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late final WebViewController _controller;
  bool _isReady = false;
  bool _isPlaying = false;
  int _currentTime = 0;
  int _duration = 0;
  Timer? _progressTimer;

  bool get isReady => _isReady;
  bool get isPlaying => _isPlaying;
  int get currentTime => _currentTime;
  int get duration => _duration;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    final htmlContent = '''
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; background-color: #000; }
        html, body { width: 100%; height: 100%; overflow: hidden; }
        #player { width: 100%; height: 100%; pointer-events: none; }
    </style>
</head>
<body>
    <div id="player"></div>
    <script>
        var tag = document.createElement('script');
        tag.src = "https://www.youtube.com/iframe_api";
        var firstScriptTag = document.getElementsByTagName('script')[0];
        firstScriptTag.parentNode.insertBefore(tag, firstScriptTag);

        var player;
        function onYouTubeIframeAPIReady() {
            player = new YT.Player('player', {
                height: '100%',
                width: '100%',
                videoId: '${widget.youtubeId}',
                playerVars: {
                    'autoplay': ${widget.autoPlay ? 1 : 0},
                    'start': ${widget.startAtSeconds},
                    'controls': 0,
                    'rel': 0,
                    'showinfo': 0,
                    'modestbranding': 1,
                    'fs': 0,
                    'disablekb': 1,
                    'iv_load_policy': 3,
                    'cc_load_policy': 0
                },
                events: {
                    'onReady': onPlayerReady,
                    'onStateChange': onPlayerStateChange
                }
            });
        }

        function onPlayerReady(event) {
            if (${widget.autoPlay}) {
                event.target.playVideo();
            }
            sendStateToFlutter('ready', {
                duration: player.getDuration() || 0
            });
        }

        function onPlayerStateChange(event) {
            // YT.PlayerState: ENDED = 0, PLAYING = 1, PAUSED = 2, BUFFERING = 3
            var stateStr = 'unknown';
            if (event.data === 1) stateStr = 'playing';
            else if (event.data === 2) stateStr = 'paused';
            else if (event.data === 0) stateStr = 'ended';
            else if (event.data === 3) stateStr = 'buffering';

            sendStateToFlutter(stateStr, {
                currentTime: player.getCurrentTime() || 0,
                duration: player.getDuration() || 0
            });
        }

        function sendStateToFlutter(type, data) {
            if (window.FlutterBridge) {
                window.FlutterBridge.postMessage(JSON.stringify({ type: type, data: data }));
            }
        }

        // Bridge functions for Flutter call
        function playVideo() { if (player && player.playVideo) player.playVideo(); }
        function pauseVideo() { if (player && player.pauseVideo) player.pauseVideo(); }
        function seekTo(seconds) { if (player && player.seekTo) player.seekTo(seconds, true); }
        function getCurrentProgress() {
            if (player && player.getCurrentTime) {
                sendStateToFlutter('progress', {
                    currentTime: player.getCurrentTime() || 0,
                    duration: player.getDuration() || 0
                });
            }
        }
    </script>
</body>
</html>
''';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..addJavaScriptChannel(
        'FlutterBridge',
        onMessageReceived: (JavaScriptMessage message) {
          _handleJsMessage(message.message);
        },
      )
      ..loadHtmlString(htmlContent, baseUrl: 'https://www.youtube.com');
  }

  void _handleJsMessage(String jsonStr) {
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      final type = map['type'] as String;
      final data = map['data'] as Map<String, dynamic>? ?? {};

      if (type == 'ready') {
        setState(() {
          _isReady = true;
          _duration = (data['duration'] as num).toInt();
        });
        _startProgressTimer();
      } else if (type == 'playing') {
        setState(() => _isPlaying = true);
        widget.onStateChanged?.call(true);
      } else if (type == 'paused') {
        setState(() => _isPlaying = false);
        widget.onStateChanged?.call(false);
      } else if (type == 'ended') {
        setState(() => _isPlaying = false);
        widget.onStateChanged?.call(false);
        widget.onEnded?.call();
      } else if (type == 'progress') {
        final cur = (data['currentTime'] as num).toInt();
        final dur = (data['duration'] as num).toInt();
        setState(() {
          _currentTime = cur;
          if (dur > 0) _duration = dur;
        });
        widget.onProgress?.call(cur, _duration);
      }
    } catch (_) {}
  }

  void _startProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isReady && mounted) {
        _controller.runJavaScript('getCurrentProgress();');
      }
    });
  }

  void play() {
    _controller.runJavaScript('playVideo();');
  }

  void pause() {
    _controller.runJavaScript('pauseVideo();');
  }

  void togglePlayPause() {
    if (_isPlaying) {
      pause();
    } else {
      play();
    }
  }

  void seekTo(int seconds) {
    final target = seconds.clamp(0, _duration > 0 ? _duration : 99999);
    _controller.runJavaScript('seekTo($target);');
    setState(() => _currentTime = target);
  }

  void seekRelative(int deltaSeconds) {
    seekTo(_currentTime + deltaSeconds);
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (!_isReady)
            const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
        ],
      ),
    );
  }
}
