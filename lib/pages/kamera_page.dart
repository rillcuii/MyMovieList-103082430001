// Provides a live camera preview for a selected film.
import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../models/film.dart';

class KameraFilmPage extends StatefulWidget {
  const KameraFilmPage({required this.film, super.key});

  final Film film;

  @override
  State<KameraFilmPage> createState() => _KameraFilmPageState();
}

class _KameraFilmPageState extends State<KameraFilmPage> {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _selectedIndex = 0;
  bool _isInitializing = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCameras();
  }

  Future<void> _loadCameras() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      final cameras = await availableCameras();
      if (!mounted) return;

      _cameras = cameras;
      if (cameras.isEmpty) {
        setState(() {
          _isInitializing = false;
          _errorMessage = 'Tidak ada kamera yang tersedia.';
        });
        return;
      }

      await _initializeCamera(0);
    } on CameraException catch (error) {
      _setCameraError(error);
    }
  }

  Future<void> _initializeCamera(int index) async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    final previousController = _controller;
    _controller = null;
    await previousController?.dispose();
    if (!mounted) return;

    final controller = CameraController(
      _cameras[index],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await controller.initialize();
    } on CameraException catch (error) {
      await controller.dispose();
      _setCameraError(error);
      return;
    }

    if (!mounted) {
      await controller.dispose();
      return;
    }

    setState(() {
      _controller = controller;
      _selectedIndex = index;
      _isInitializing = false;
    });
  }

  void _setCameraError(CameraException error) {
    if (!mounted) return;
    setState(() {
      _isInitializing = false;
      _errorMessage = error.description ?? error.code;
    });
  }

  Future<void> _switchCamera() async {
    if (_cameras.length <= 1 || _isInitializing) return;
    final nextIndex = (_selectedIndex + 1) % _cameras.length;
    await _initializeCamera(nextIndex);
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      appBar: AppBar(title: Text('Kamera - ${widget.film.judul}')),
      body: SafeArea(
        child: Center(
          child: _isInitializing
              ? const CircularProgressIndicator()
              : _errorMessage != null
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.no_photography_outlined, size: 48),
                      const SizedBox(height: 12),
                      Text(_errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _loadCameras,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : controller == null
              ? const Text('Kamera belum siap.')
              : CameraPreview(controller),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _isInitializing || _cameras.length <= 1
                ? null
                : _switchCamera,
            icon: const Icon(Icons.flip_camera_android),
            label: Text(
              _cameras.length <= 1
                  ? 'Hanya satu kamera tersedia'
                  : 'Ganti Kamera',
            ),
          ),
        ),
      ),
    );
  }
}
