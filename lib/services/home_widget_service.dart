import 'dart:async';

import 'package:anartiststore/model/product.dart';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

class HomeWidgetService {
  HomeWidgetService._();

  static const String appGroupId = 'group.store.anartist.anartiststore';
  static const String androidWidgetName = 'AnArtistStoreWidgetProvider';
  static const String iOSWidgetName = 'AnArtistStoreWidget';

  static Future<void> initialize() async {
    try {
      await HomeWidget.setAppGroupId(appGroupId);
    } catch (error) {
      debugPrint('Error setting App Group ID for home widget: $error');
    }
  }

  static Future<void> updateWidgetData({
    required int cartCount,
    required int favouritesCount,
    required String storeName,
    Product? featuredProduct,
  }) async {
    try {
      await HomeWidget.saveWidgetData<int>('cart_count', cartCount);
      await HomeWidget.saveWidgetData<int>('favourites_count', favouritesCount);
      await HomeWidget.saveWidgetData<String>('store_name', storeName);

      if (featuredProduct != null) {
        await HomeWidget.saveWidgetData<String>(
          'featured_title',
          featuredProduct.name,
        );
        await HomeWidget.saveWidgetData<String>(
          'featured_price',
          '\$${featuredProduct.price}',
        );
        await HomeWidget.saveWidgetData<String>(
          'featured_id',
          featuredProduct.id,
        );
      } else {
        await HomeWidget.saveWidgetData<String>('featured_title', '');
        await HomeWidget.saveWidgetData<String>('featured_price', '');
        await HomeWidget.saveWidgetData<String>('featured_id', '');
      }

      await HomeWidget.updateWidget(
        name: iOSWidgetName,
        androidName: androidWidgetName,
        iOSName: iOSWidgetName,
      );
    } catch (error) {
      debugPrint('Error updating home widget data: $error');
    }
  }

  static Future<Uri?> getInitiallyLaunchedUri() async {
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } catch (error) {
      debugPrint('Error getting initially launched widget URI: $error');
      return null;
    }
  }

  static StreamSubscription<Uri?> listenToWidgetClicks(
    void Function(Uri? uri) onUriReceived,
  ) {
    return HomeWidget.widgetClicked.listen(
      onUriReceived,
      onError: (Object error) {
        debugPrint('Error in widget click listener: $error');
      },
    );
  }

  static Future<bool> isPinWidgetSupported() async {
    try {
      final bool? isSupported = await HomeWidget.isRequestPinWidgetSupported();
      return isSupported ?? false;
    } catch (error) {
      debugPrint('Error checking pin widget support: $error');
      return false;
    }
  }

  static Future<void> requestPinWidget() async {
    try {
      await HomeWidget.requestPinWidget(androidName: androidWidgetName);
    } catch (error) {
      debugPrint('Error requesting pin widget: $error');
    }
  }
}
