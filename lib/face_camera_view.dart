import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class FaceCameraView extends StatefulWidget {
  final Function(CameraImage image, bool isFront) onFrame;

  const FaceCameraView({super.key, required this.onFrame});

  @override
  State<FaceCameraView> createState() => _FaceCameraViewState();
}

class _FaceCameraViewState extends State<FaceCameraView> {
  CameraController? _controller;
  late List<CameraDescription> _cameras;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();

    final camera = _cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
    );

    _controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _controller!.initialize();
    await _controller!.startImageStream(
          (image) => widget.onFrame(image, _isFront),
    );

    setState(() {});
  }

  Future<void> switchCamera() async {
    if (_controller == null) return;

    await _controller!.stopImageStream();
    await _controller!.dispose();

    _isFront = !_isFront;

    final camera = _cameras.firstWhere(
          (c) => c.lensDirection ==
          (_isFront
              ? CameraLensDirection.front
              : CameraLensDirection.back),
    );

    _controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _controller!.initialize();
    await _controller!.startImageStream(
          (image) => widget.onFrame(image, _isFront),
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        CameraPreview(_controller!),

        Positioned(
          top: 40,
          right: 20,
          child: FloatingActionButton(
            onPressed: switchCamera,
            child: const Icon(Icons.cameraswitch),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
