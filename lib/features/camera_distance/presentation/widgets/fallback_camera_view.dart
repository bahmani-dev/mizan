import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Plain camera preview for devices without ARCore/ARKit. Reports the preview size
/// once it is running; the camera is disposed with the widget.
class FallbackCameraView extends StatefulWidget {
  final void Function(Size previewSize) onReady;
  final VoidCallback onError;
  const FallbackCameraView({super.key, required this.onReady, required this.onError});
  @override
  State<FallbackCameraView> createState() => _FallbackCameraViewState();
}

class _FallbackCameraViewState extends State<FallbackCameraView> with WidgetsBindingObserver {
  CameraController? _c;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  Future<void> _init() async {
    try {
      final cams = await availableCameras();
      final back = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
      final c = CameraController(back, ResolutionPreset.high, enableAudio: false);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _c = c);
      final s = c.value.previewSize;
      if (s != null) widget.onReady(Size(s.width, s.height));
    } catch (_) {
      if (mounted) widget.onError();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _c;
    if (c == null) return;
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      c.dispose();
      setState(() => _c = null);
    } else if (state == AppLifecycleState.resumed && _c == null) {
      _init();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null || !c.value.isInitialized) return const ColoredBox(color: Colors.black);
    final s = c.value.previewSize!;
    final upW = s.width < s.height ? s.width : s.height;
    final upH = s.width < s.height ? s.height : s.width;
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: upW, height: upH, child: CameraPreview(c)),
      ),
    );
  }
}
