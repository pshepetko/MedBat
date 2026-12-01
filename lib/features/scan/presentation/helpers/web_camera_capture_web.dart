import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

/// Opens an in-page camera preview and returns the captured JPEG bytes.
///
/// Returns `null` when the user cancels, denies camera access, or the camera
/// is not available. This implementation only runs on Flutter Web.
Future<Uint8List?> captureWebCameraJpeg(BuildContext context) {
  return showDialog<Uint8List>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _WebCameraCaptureDialog(),
  );
}

class _WebCameraCaptureDialog extends StatefulWidget {
  const _WebCameraCaptureDialog();

  @override
  State<_WebCameraCaptureDialog> createState() =>
      _WebCameraCaptureDialogState();
}

class _WebCameraCaptureDialogState extends State<_WebCameraCaptureDialog> {
  static const int _maxFrameDimension = 1600;
  static const double _jpegQuality = 0.78;

  web.MediaStream? _stream;
  web.HTMLVideoElement? _video;
  String? _viewType;
  String? _error;
  bool _isInitialising = true;
  bool _isVideoReady = false;
  bool _isCapturing = false;
  bool _preferEnvironment = true;
  int _attemptToken = 0;

  @override
  void initState() {
    super.initState();
    _startCamera(preferEnvironment: true);
  }

  Future<void> _startCamera({required bool preferEnvironment}) async {
    final token = ++_attemptToken;

    _stopStream();
    if (!mounted) return;

    setState(() {
      _preferEnvironment = preferEnvironment;
      _stream = null;
      _video = null;
      _viewType = null;
      _error = null;
      _isInitialising = true;
      _isVideoReady = false;
      _isCapturing = false;
    });

    web.MediaStream? stream;
    web.HTMLVideoElement? video;
    try {
      if (!web.window.isSecureContext) {
        throw const _CameraUnavailableException(
          'Camera access requires HTTPS or localhost.',
        );
      }

      stream = await _requestStream(preferEnvironment: preferEnvironment);
      if (token != _attemptToken) {
        _stopTracks(stream);
        return;
      }
      if (!mounted) {
        _stopTracks(stream);
        return;
      }

      video = web.document.createElement('video') as web.HTMLVideoElement
        ..autoplay = true
        ..muted = true
        ..playsInline = true
        ..controls = false;
      video.setAttribute('autoplay', 'true');
      video.setAttribute('muted', '');
      video.setAttribute('playsinline', 'true');
      video.style
        ..width = '100%'
        ..height = '100%'
        ..display = 'block'
        ..objectFit = 'cover'
        ..backgroundColor = '#000000';
      video.srcObject = stream;

      final viewType = 'web-camera-${DateTime.now().microsecondsSinceEpoch}';
      final registered = ui_web.platformViewRegistry.registerViewFactory(
        viewType,
        (int viewId) => video!,
      );
      if (!registered) {
        throw const _CameraUnavailableException(
          'Unable to initialise the camera preview.',
        );
      }

      // Attach the video element to the DOM before asking it to play so the
      // browser can start painting frames immediately.
      setState(() {
        _stream = stream;
        _video = video;
        _viewType = viewType;
      });
      await WidgetsBinding.instance.endOfFrame;

      await _playAndWaitForFrames(video);

      if (token != _attemptToken || !mounted) return;

      if (!_hasFrameSize(video)) {
        if (preferEnvironment) {
          // The environment-facing camera did not produce frames; retry with
          // any available camera.
          _stopStream();
          if (!mounted) return;
          await _startCamera(preferEnvironment: false);
          return;
        }
        throw const _CameraUnavailableException(
          'The camera did not start producing frames. Please try again.',
        );
      }

      if (!mounted) return;
      setState(() {
        _isInitialising = false;
        _isVideoReady = true;
      });
    } catch (error) {
      if (video != null) {
        try {
          video.srcObject = null;
        } catch (_) {}
      }
      if (stream != null) {
        _stopTracks(stream);
      }
      if (token != _attemptToken || !mounted) return;

      if (preferEnvironment && _canRetryWithoutEnvironment(error)) {
        _stopStream();
        if (!mounted) return;
        await _startCamera(preferEnvironment: false);
        return;
      }

      _stopStream();
      if (!mounted) return;
      setState(() {
        _isInitialising = false;
        _isVideoReady = false;
        _isCapturing = false;
        _error = _cameraErrorMessage(error);
      });
    }
  }

  Future<web.MediaStream> _requestStream({
    required bool preferEnvironment,
  }) async {
    final mediaDevices = web.window.navigator.mediaDevices;

    if (!preferEnvironment) {
      return mediaDevices
          .getUserMedia(
            web.MediaStreamConstraints(video: true.toJS, audio: false.toJS),
          )
          .toDart;
    }

    final preferredConstraints = web.MediaStreamConstraints(
      video: <String, Object?>{
        'facingMode': <String, String>{'ideal': 'environment'},
        'width': <String, int>{'ideal': _maxFrameDimension},
        'height': <String, int>{'ideal': _maxFrameDimension},
      }.jsify()!,
      audio: false.toJS,
    );
    return mediaDevices.getUserMedia(preferredConstraints).toDart;
  }

  Future<void> _playAndWaitForFrames(web.HTMLVideoElement video) async {
    await _tryPlay(video);
    if (_hasFrameSize(video)) return;

    // Wait for metadata first; some browsers start producing frames only after
    // the video element has finished loading its metadata.
    try {
      await web.EventStreamProviders.loadedMetadataEvent
          .forTarget(video)
          .first
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
    if (_hasFrameSize(video)) return;

    await _tryPlay(video);

    // Poll until the browser reports non-zero frame dimensions.
    for (var attempt = 0; attempt < 60; attempt++) {
      if (!mounted) return;
      if (_hasFrameSize(video)) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  Future<void> _tryPlay(web.HTMLVideoElement video) async {
    try {
      await video.play().toDart;
    } catch (_) {
      // Autoplay may be rejected before the first user gesture. The stream can
      // still produce frames once the element is attached to the DOM.
    }
  }

  bool _hasFrameSize(web.HTMLVideoElement video) {
    return video.videoWidth > 0 && video.videoHeight > 0;
  }

  Uint8List? _grabFrame() {
    final video = _video;
    if (video == null) return null;

    final sourceWidth = video.videoWidth;
    final sourceHeight = video.videoHeight;
    if (sourceWidth <= 0 || sourceHeight <= 0) return null;

    final longestSide = sourceWidth > sourceHeight ? sourceWidth : sourceHeight;
    final scale = longestSide > _maxFrameDimension
        ? _maxFrameDimension / longestSide
        : 1.0;
    final targetWidth = (sourceWidth * scale)
        .round()
        .clamp(1, _maxFrameDimension)
        .toInt();
    final targetHeight = (sourceHeight * scale)
        .round()
        .clamp(1, _maxFrameDimension)
        .toInt();

    final canvas = web.document.createElement('canvas') as web.HTMLCanvasElement
      ..width = targetWidth
      ..height = targetHeight;
    final context2d = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
    if (context2d == null) return null;

    context2d.drawImage(video, 0, 0, targetWidth, targetHeight);
    final dataUrl = canvas.toDataURL('image/jpeg', _jpegQuality.toJS);
    final commaIndex = dataUrl.indexOf(',');
    if (commaIndex < 0 || commaIndex == dataUrl.length - 1) return null;

    final bytes = base64Decode(dataUrl.substring(commaIndex + 1));
    return bytes.isEmpty ? null : bytes;
  }

  Future<void> _capture() async {
    final video = _video;
    if (_isCapturing || !_isVideoReady || video == null) return;
    if (!_hasFrameSize(video)) {
      setState(() {
        _isVideoReady = false;
        _error = 'The camera preview is not ready yet. Please try again.';
      });
      return;
    }

    setState(() => _isCapturing = true);
    try {
      final bytes = _grabFrame();
      _stopStream();

      if (!mounted) return;
      if (bytes == null || bytes.isEmpty) {
        setState(() {
          _isCapturing = false;
          _isVideoReady = false;
          _error = 'Failed to capture the photo. Please try again.';
        });
        return;
      }

      Navigator.of(context).pop(bytes);
    } catch (_) {
      _stopStream();
      if (!mounted) return;
      setState(() {
        _isCapturing = false;
        _isVideoReady = false;
        _error = 'Failed to capture the photo. Please try again.';
      });
    }
  }

  void _cancel() {
    _stopStream();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _switchCamera() {
    if (_isCapturing || _isInitialising) return;
    _startCamera(preferEnvironment: !_preferEnvironment);
  }

  void _retry() {
    if (_isCapturing) return;
    _startCamera(preferEnvironment: _preferEnvironment);
  }

  void _stopStream() {
    final stream = _stream;
    _stream = null;

    final video = _video;
    if (video != null) {
      try {
        video.pause();
      } catch (_) {}
      video.srcObject = null;
    }

    if (stream != null) {
      _stopTracks(stream);
    }
  }

  void _stopTracks(web.MediaStream stream) {
    try {
      for (final track in stream.getTracks().toDart) {
        try {
          track.stop();
        } catch (_) {}
      }
    } catch (_) {}
  }

  bool _canRetryWithoutEnvironment(Object error) {
    final message = error.toString().toLowerCase();
    if (message.contains('notallowed') ||
        message.contains('permission') ||
        message.contains('notfound') ||
        message.contains('devicesnotfound') ||
        message.contains('security')) {
      return false;
    }
    return true;
  }

  String _cameraErrorMessage(Object error) {
    if (error is _CameraUnavailableException) return error.message;

    final message = error.toString().toLowerCase();
    if (message.contains('notallowed') || message.contains('permission')) {
      return 'Camera access was denied. Allow camera access in your browser '
          'and try again.';
    }
    if (message.contains('notfound') || message.contains('devicesnotfound')) {
      return 'No camera was found on this device.';
    }
    if (message.contains('notreadable') ||
        message.contains('trackstarterror')) {
      return 'The camera is already in use by another application.';
    }
    if (message.contains('security')) {
      return 'Camera access requires HTTPS or localhost.';
    }
    return 'Unable to access the camera. Please try again.';
  }

  @override
  void dispose() {
    _attemptToken++;
    _stopStream();
    _video = null;
    _viewType = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxWidth = (size.width - 32).clamp(280.0, 720.0);
    final maxHeight = (size.height - 64).clamp(240.0, 720.0);

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      backgroundColor: Colors.black,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_viewType != null)
                HtmlElementView(viewType: _viewType!)
              else
                const ColoredBox(color: Colors.black),
              if (_isInitialising)
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              if (_error != null) _buildError(),
              if (!_isInitialising && _error == null && _isVideoReady)
                _buildControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return ColoredBox(
      color: Colors.black,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.videocam_off_outlined,
              color: Colors.white,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(
                  onPressed: _cancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                  ),
                  child: const Text('Close'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Stack(
      children: [
        Positioned(
          top: 8,
          left: 8,
          child: IconButton(
            onPressed: _isCapturing ? null : _switchCamera,
            tooltip: 'Switch camera',
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.cameraswitch_outlined),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: IconButton(
            onPressed: _isCapturing ? null : _cancel,
            tooltip: 'Cancel',
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.close),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: Center(
            child: FilledButton.icon(
              onPressed: _isCapturing ? null : _capture,
              icon: _isCapturing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.camera_alt),
              label: const Text('Take photo'),
            ),
          ),
        ),
      ],
    );
  }
}

class _CameraUnavailableException implements Exception {
  const _CameraUnavailableException(this.message);

  final String message;

  @override
  String toString() => message;
}
