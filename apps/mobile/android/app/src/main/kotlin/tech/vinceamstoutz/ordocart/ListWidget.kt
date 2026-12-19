package tech.vinceamstoutz.ordocart

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * The list on the home screen. The app hands it, through home_widget, what to
 * show (see DeviceHomeScreenWidget): this only draws it.
 */
class ListWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val views = RemoteViews(context.packageName, R.layout.list_widget)
        // Until the app has run once, the widget wears the app's name.
        views.setTextViewText(
            R.id.list_widget_title,
            widgetData.getString("title", null)
                ?: context.applicationInfo.loadLabel(context.packageManager),
        )
        views.setTextViewText(R.id.list_widget_lines, widgetData.getString("lines", null))
        // Read out by a screen reader in the app's language, which may not be
        // the device's: the layout's own name is the device's.
        widgetData.getString("speak", null)?.let {
            views.setContentDescription(R.id.list_widget_speak, it)
        }
        views.setOnClickPendingIntent(
            R.id.list_widget_root,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
        )
        views.setOnClickPendingIntent(
            R.id.list_widget_speak,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, DICTATE),
        )
        appWidgetIds.forEach { appWidgetManager.updateAppWidget(it, views) }
    }

    private companion object {
        /** The link the app reads as "start listening"; see DeviceHomeScreenWidget. */
        val DICTATE: Uri = Uri.parse("ordocart://dictate")
    }
}
