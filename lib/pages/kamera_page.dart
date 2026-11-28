// Provides a live camera preview for a selected film.
import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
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
  bool _isCapturing = false;
  XFile? _capturedPhoto;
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

  Future<void> _capturePhoto() async {
    final controller = _controller;
    if (controller == null || _isCapturing || _isInitializing) return;

    setState(() => _isCapturing = true);
    try {
      final photo = await controller.takePicture();
      if (!mounted) return;
      setState(() => _capturedPhoto = photo);
    } on CameraException catch (error) {
      if (!mounted) return;
      Get.snackbar(
        'Gagal Mengambil Foto',
        error.description ?? error.code,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  VoidCallback? _captureAction(CameraController? controller) {
    if (_isInitializing || _isCapturing || controller == null) return null;
    return _capturePhoto;
  }

  VoidCallback? _switchCameraAction() {
    if (_isInitializing || _cameras.length <= 1) return null;
    return _switchCamera;
  }

  Widget _captureIcon() {
    if (_isCapturing) {
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return const Icon(Icons.camera_alt);
  }

  String _captureLabel() {
    if (_isCapturing) return 'Mengambil...';
    return 'Ambil Foto';
  }

  Future<void> _openCapturedPhoto() async {
    final photo = _capturedPhoto;
    if (photo == null) return;

    final shouldUsePhoto = await Get.bottomSheet<bool>(
      CapturedPhotoSheet(photo: photo),
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
    );
    if (shouldUsePhoto != true || !mounted) return;

    Get.find<FilmController>().setPosterPath(widget.film.id, photo.path);
    Get.back<void>();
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
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (_isInitializing)
              const CircularProgressIndicator()
            else if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.no_photography_outlined, size: 48),
                    const SizedBox(height: 12),
                    Text(_errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _loadCameras,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.refresh),
                          SizedBox(width: 8),
                          Text('Coba Lagi'),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else if (controller != null)
              CameraPreview(controller),
            if (_capturedPhoto case final photo?)
              Positioned(
                top: 12,
                right: 12,
                child: Semantics(
                  button: true,
                  label: 'Lihat foto yang diambil',
                  child: GestureDetector(
                    onTap: _openCapturedPhoto,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        photo.path,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(
                              child: Icon(Icons.broken_image_outlined),
                            ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _switchCameraAction(),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.flip_camera_android),
                      SizedBox(width: 8),
                      Flexible(child: Text('Ganti Kamera')),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _captureAction(controller),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _captureIcon(),
                      const SizedBox(width: 8),
                      Flexible(child: Text(_captureLabel())),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CapturedPhotoSheet extends StatelessWidget {
  const CapturedPhotoSheet({required this.photo, super.key});

  final XFile photo;

  @override
  Widget build(BuildContext context) {
    final previewHeight = MediaQuery.sizeOf(context).height * 0.6;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: previewHeight,
                width: double.infinity,
                child: Image.network(
                  photo.path,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(Icons.broken_image_outlined, size: 48),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back<bool>(result: false),
                    child: const Text('Tutup'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Get.back<bool>(result: true),
                    child: const Text('Gunakan Foto Ini'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
