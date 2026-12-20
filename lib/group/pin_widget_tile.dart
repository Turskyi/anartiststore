import 'package:anartiststore/group/menu_tile.dart';
import 'package:anartiststore/services/home_widget_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';

class PinWidgetTile extends StatefulWidget {
  const PinWidgetTile({super.key});

  @override
  State<PinWidgetTile> createState() => _PinWidgetTileState();
}

class _PinWidgetTileState extends State<PinWidgetTile> {
  bool _isSupported = false;

  @override
  void initState() {
    super.initState();
    _checkSupport();
  }

  void _checkSupport() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final bool supported = await HomeWidgetService.isPinWidgetSupported();
      if (mounted) {
        setState(() {
          _isSupported = supported;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isSupported) {
      return MenuTile(
        title: translate('pinWidget'),
        subtitle: translate('pinWidgetSubtitle'),
        icon: Icons.widgets_outlined,
        onTap: () => HomeWidgetService.requestPinWidget(),
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}
