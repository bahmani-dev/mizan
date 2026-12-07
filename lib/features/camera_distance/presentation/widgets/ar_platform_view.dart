import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Hosts the native AR camera view (ARCore GLSurfaceView / ARKit ARSCNView).
class ArPlatformView extends StatelessWidget {
  static const viewType = 'mizan/ar_view';
  final VoidCallback onCreated;
  const ArPlatformView({super.key, required this.onCreated});

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return PlatformViewLink(
        viewType: viewType,
        surfaceFactory: (context, controller) => AndroidViewSurface(
          controller: controller as AndroidViewController,
          gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
          hitTestBehavior: PlatformViewHitTestBehavior.transparent,
        ),
        onCreatePlatformView: (params) {
          final c = PlatformViewsService.initExpensiveAndroidView(
            id: params.id,
            viewType: viewType,
            layoutDirection: TextDirection.ltr,
            creationParamsCodec: const StandardMessageCodec(),
            onFocus: () => params.onFocusChanged(true),
          );
          c.addOnPlatformViewCreatedListener(params.onPlatformViewCreated);
          c.addOnPlatformViewCreatedListener((_) => onCreated());
          c.create();
          return c;
        },
      );
    }
    return UiKitView(
      viewType: viewType,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: (_) => onCreated(),
    );
  }
}
