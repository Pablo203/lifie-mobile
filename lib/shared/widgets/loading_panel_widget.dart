import 'package:flutter/material.dart';

class LoadingPanelWidget extends StatelessWidget {
  const LoadingPanelWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ModalBarrier(
            dismissible: false, color: Colors.black.withValues(alpha: 0.3)),
        const Center(
          child: CircularProgressIndicator(),
        ),
      ],
    );
  }
}
