// Tests the captured-photo preview and poster-selection actions.
import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mymovielist/controllers/film_controller.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/pages/film_detail_page.dart';
import 'package:mymovielist/pages/kamera_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final originalCameraPlatform = CameraPlatform.instance;

  tearDown(() {
    CameraPlatform.instance = originalCameraPlatform;
    Get.reset();
  });

  testWidgets('captures a photo and uses it as the detail poster', (
    tester,
  ) async {
    final cameraPlatform = _TestCameraPlatform();
    CameraPlatform.instance = cameraPlatform;
    final filmController = Get.put(FilmController());
    final film = Film(
      id: 'film-1',
      judul: 'Film Favorit',
      genre: 'Drama',
      rating: 8,
      tglTonton: DateTime(2026, 1, 2),
      catatan: '',
    );
    filmController.tambahFilm(film);

    await tester.pumpWidget(GetMaterialApp(home: FilmDetailPage(film: film)));
    await tester.tap(find.text('Buka Kamera'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ambil Foto'));
    await tester.pumpAndSettle();

    final thumbnail = tester.widget<Image>(find.byType(Image));
    expect(thumbnail.width, 60);
    expect(thumbnail.height, 60);

    await tester.tap(find.bySemanticsLabel('Lihat foto yang diambil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gunakan Foto Ini'));
    await tester.pumpAndSettle();

    expect(
      filmController.daftarFilm.single.posterPath,
      'blob:https://localhost/captured-photo',
    );
    expect(find.text('Detail Film'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  for (final action in ['Tutup', 'Gunakan Foto Ini']) {
    testWidgets('$action closes the preview with the expected result', (
      tester,
    ) async {
      final result = Completer<bool?>();
      const photoPath = 'blob:https://localhost/captured-photo';

      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () async {
                  result.complete(
                    await Get.bottomSheet<bool>(
                      CapturedPhotoSheet(photo: XFile(photoPath)),
                      isScrollControlled: true,
                    ),
                  );
                },
                child: const Text('Preview Foto'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Preview Foto'));
      await tester.pumpAndSettle();

      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as NetworkImage).url, photoPath);

      await tester.tap(find.text(action));
      await tester.pumpAndSettle();

      expect(await result.future, action == 'Gunakan Foto Ini');
    });
  }
}

class _TestCameraPlatform extends CameraPlatform {
  static const _camera = CameraDescription(
    name: 'test-camera',
    lensDirection: CameraLensDirection.front,
    sensorOrientation: 0,
  );

  final _initializedEvents = <int, StreamController<CameraInitializedEvent>>{};
  final _errorEvents = <int, StreamController<CameraErrorEvent>>{};
  int _nextCameraId = 0;

  @override
  Future<List<CameraDescription>> availableCameras() async => [_camera];

  @override
  Future<int> createCamera(
    CameraDescription cameraDescription,
    ResolutionPreset? resolutionPreset, {
    bool enableAudio = false,
  }) async {
    final cameraId = _nextCameraId++;
    _initializedEvents[cameraId] =
        StreamController<CameraInitializedEvent>.broadcast();
    _errorEvents[cameraId] = StreamController<CameraErrorEvent>.broadcast();
    return cameraId;
  }

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      _initializedEvents[cameraId]!.stream;

  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) =>
      _errorEvents[cameraId]!.stream;

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      const Stream<DeviceOrientationChangedEvent>.empty();

  @override
  Future<void> initializeCamera(
    int cameraId, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {
    _initializedEvents[cameraId]!.add(
      const CameraInitializedEvent(
        0,
        640,
        480,
        ExposureMode.auto,
        false,
        FocusMode.auto,
        false,
      ),
    );
  }

  @override
  Future<XFile> takePicture(int cameraId) async =>
      XFile('blob:https://localhost/captured-photo');

  @override
  Widget buildPreview(int cameraId) => const ColoredBox(color: Colors.black);

  @override
  Future<void> dispose(int cameraId) async {
    await _initializedEvents[cameraId]!.close();
    _errorEvents[cameraId]!.add(
      const CameraErrorEvent(0, 'Camera disposed for testing.'),
    );
    await _errorEvents[cameraId]!.close();
  }
}
