package tech.vinceamstoutz.ordocart

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import org.json.JSONArray
import es.antonborri.home_widget.HomeWidgetPlugin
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
        appWidgetIds.forEach { id ->
            appWidgetManager.updateAppWidget(id, draw(context, appWidgetManager, id, widgetData))
        }
    }

    /** Resized: as many rows as now fit. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        onUpdate(context, appWidgetManager, intArrayOf(appWidgetId), HomeWidgetPlugin.getData(context))
    }

    private fun draw(
        context: Context,
        appWidgetManager: AppWidgetManager,
        id: Int,
        widgetData: SharedPreferences,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.list_widget)
        // Until the app has run once, the widget wears the app's name.
        views.setTextViewText(
            R.id.list_widget_title,
            widgetData.getString("title", null)
                ?: context.applicationInfo.loadLabel(context.packageManager),
        )
        val items = Item.listed(widgetData)
        val height = appWidgetManager.getAppWidgetOptions(id).getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        val shown = items.take(fitting(context, height, items.size))
        views.removeAllViews(R.id.list_widget_items)
        shown.forEach { views.addView(R.id.list_widget_items, row(context, it)) }
        views.setTextViewText(R.id.list_widget_more, "+${items.size - shown.size}")
        views.setViewVisibility(R.id.list_widget_more, if (shown.size < items.size) View.VISIBLE else View.GONE)
        views.setTextViewText(R.id.list_widget_count, items.size.toString())
        // Nothing left: a word on what to do instead of an empty box.
        val shownIfAny = if (items.isEmpty()) View.GONE else View.VISIBLE
        views.setViewVisibility(R.id.list_widget_items, shownIfAny)
        views.setViewVisibility(R.id.list_widget_count, shownIfAny)
        views.setViewVisibility(
            R.id.list_widget_empty,
            if (items.isEmpty()) View.VISIBLE else View.GONE,
        )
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
            Dictation.opening(context),
        )
        return views
    }

    /** [item] as a row: its box to tick it off, its name and its button for more. */
    private fun row(context: Context, item: Item): RemoteViews {
        val row = RemoteViews(context.packageName, R.layout.list_widget_item)
        row.setTextViewText(R.id.list_widget_item_text, item.text)
        row.setContentDescription(R.id.list_widget_item_tick, item.tick)
        row.setContentDescription(R.id.list_widget_item_menu, item.menu)
        return row
    }

    /**
     * How many of [count] rows fit in a widget [height] dp tall, below its
     * title row, keeping a line to say how many more there are when they do
     * not all fit; every row when the launcher did not say how tall it is.
     */
    private fun fitting(context: Context, height: Int, count: Int): Int {
        if (height == 0) return count
        // Padding and title row above, as list_widget.xml lays them out.
        val room = height - 16 - 48 - 8 - 16
        val row = context.resources.getDimension(R.dimen.list_widget_row) /
            context.resources.displayMetrics.density
        if (count * row <= room) return count
        // The line saying how many more: 12sp.
        val more = 12 * context.resources.configuration.fontScale * 1.2f
        return maxOf(((room - more) / row).toInt(), 0)
    }
}

/** One thing left to find, as the app handed it over, with what to call its buttons. */
internal data class Item(val id: String, val text: String, val tick: String, val menu: String) {
    companion object {
        /** What the app handed over, in order. */
        fun listed(widgetData: SharedPreferences): List<Item> {
            val items = JSONArray(widgetData.getString("items", null) ?: "[]")
            return (0 until items.length()).map { index ->
                val item = items.getJSONObject(index)
                Item(item.getString("id"), item.getString("text"), item.getString("tick"), item.getString("menu"))
            }
        }
    }
}
