import 'package:anartiststore/an_artist_store_app.dart';
import 'package:anartiststore/data/app_options.dart';
import 'package:anartiststore/data/repositories/shared_preferences_settings_repository.dart';
import 'package:anartiststore/enums/app_text_direction.dart';
import 'package:anartiststore/localization_delelegate_getter.dart';
import 'package:anartiststore/model_binding/model_binding.dart';
import 'package:anartiststore/res/resources.dart';
import 'package:anartiststore/res/values/constants.dart';
import 'package:feedback/feedback.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  final LocalizationDelegate localizationDelegate =
      await getLocalizationDelegate();

  final ThemeMode themeMode = await SharedPreferencesSettingsRepository()
      .getThemeMode();

  runApp(
    BetterFeedback(
      child: LocalizedApp(
        localizationDelegate,
        Resources(
          child: ModelBinding(
            initialModel: AppOptions(
              themeMode: themeMode,
              textScaleFactor: systemTextScaleFactorOption,
              customTextDirection: AppTextDirection.localeBased,
              platform: defaultTargetPlatform,
            ),
            child: const AnArtistStoreApp(),
          ),
        ),
      ),
    ),
  );
}
