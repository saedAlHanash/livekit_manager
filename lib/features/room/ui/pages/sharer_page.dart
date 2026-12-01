import 'package:flutter/material.dart';
import 'package:livekit_manager/features/room/ui/widgets/controls.dart';
import 'package:livekit_manager/features/room/ui/widgets/local_media.dart';

/// Presenter view (PageType.sharer): own preview and the call controls.
class SharerPage extends StatelessWidget {
  const SharerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Padding(
        padding: EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 0),
        child: Column(
          children: [
            Expanded(child: LocalMedia()),
            ControlsWidget(showClassTools: false),
          ],
        ),
      ),
    );
  }
}
