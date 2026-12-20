package store.anartist.anartiststore

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class AnArtistStoreWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            updateAppWidget(context, appWidgetManager, appWidgetId, widgetData, options)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        val widgetData = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        updateAppWidget(context, appWidgetManager, appWidgetId, widgetData, newOptions)
    }

    companion object {
        fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
            widgetData: SharedPreferences,
            options: Bundle? = null
        ) {
            val cartCount = widgetData.getInt("flutter.cart_count", widgetData.getInt("cart_count", 0))
            val favouritesCount = widgetData.getInt("flutter.favourites_count", widgetData.getInt("favourites_count", 0))
            val storeName = widgetData.getString("flutter.store_name", widgetData.getString("store_name", "Anna's Store")) ?: "Anna's Store"
            val featuredTitle = widgetData.getString("flutter.featured_title", widgetData.getString("featured_title", "")) ?: ""
            val featuredPrice = widgetData.getString("flutter.featured_price", widgetData.getString("featured_price", "")) ?: ""

            val minHeight = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT) ?: 100
            val layoutId = when {
                minHeight >= 200 -> R.layout.an_artist_store_widget_large
                else -> R.layout.an_artist_store_widget_medium
            }

            val views = RemoteViews(context.packageName, layoutId)

            views.setTextViewText(
                R.id.widget_store_title,
                storeName.uppercase() + " | SHOP HANDMADE ART"
            )

            if (cartCount > 0) {
                views.setTextViewText(R.id.widget_cart_badge, cartCount.toString())
                views.setViewVisibility(R.id.widget_cart_badge, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.widget_cart_badge, View.GONE)
            }

            if (favouritesCount > 0) {
                views.setTextViewText(
                    R.id.widget_favourites_badge,
                    favouritesCount.toString()
                )
                views.setViewVisibility(R.id.widget_favourites_badge, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.widget_favourites_badge, View.GONE)
            }

            if (featuredTitle.isNotEmpty()) {
                views.setTextViewText(R.id.widget_featured_title, featuredTitle)
                views.setTextViewText(R.id.widget_featured_price, featuredPrice)
                views.setViewVisibility(R.id.widget_featured_card, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.widget_featured_card, View.GONE)
            }

            setOnClickPendingIntent(context, views, R.id.widget_search_bar, "anartiststore://search")
            setOnClickPendingIntent(context, views, R.id.widget_btn_catalog, "anartiststore://products")
            setOnClickPendingIntent(context, views, R.id.widget_btn_cart, "anartiststore://cart")
            setOnClickPendingIntent(context, views, R.id.widget_btn_favourites, "anartiststore://favourites")
            setOnClickPendingIntent(context, views, R.id.widget_btn_contact, "anartiststore://contact")
            setOnClickPendingIntent(context, views, R.id.widget_featured_card, "anartiststore://products")

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun setOnClickPendingIntent(
            context: Context,
            views: RemoteViews,
            viewId: Int,
            uriString: String
        ) {
            val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse(uriString)
            )
            views.setOnClickPendingIntent(viewId, pendingIntent)
        }
    }
}
