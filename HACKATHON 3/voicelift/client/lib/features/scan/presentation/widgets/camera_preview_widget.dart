import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:voicelift/features/scan/domain/usecases/scan_usecases.dart';

class CameraPreviewWidget extends StatelessWidget {
  final CameraController controller;
  const CameraPreviewWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return CameraPreview(controller);
  }
}
