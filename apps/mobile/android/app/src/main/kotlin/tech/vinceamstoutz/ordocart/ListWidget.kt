package tech.vinceamstoutz.ordocart

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import org.json.JSONArray
import org.json.JSONObject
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

    companion object {
        /** Draws every widget on the home screen again, from [widgetData]. */
        fun redraw(context: Context, widgetData: SharedPreferences) {
            val manager = AppWidgetManager.getInstance(context)
            ListWidget().onUpdate(
                context,
                manager,
                manager.getAppWidgetIds(ComponentName(context, ListWidget::class.java)),
                widgetData,
            )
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
        // In the app's language, which may not be the device's: until the app
        // says, the layout's own words are the device's.
        widgetData.getString("empty", null)?.let { views.setTextViewText(R.id.list_widget_empty_text, it) }
        widgetData.getString("emptyHint", null)?.let { views.setTextViewText(R.id.list_widget_empty_hint, it) }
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
        // What else can be done with it, from the item's menu in the app.
        row.setOnClickPendingIntent(
            R.id.list_widget_item_menu,
            HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("ordocart://item/${Uri.encode(item.id)}"),
            ),
        )
        // Told apart by their link, so each box ticks its own item.
        val tick =
            Intent(context, ListWidgetTick::class.java)
                .setAction(ListWidgetTick.ACTION)
                .setData(Uri.parse("ordocart://tick/${Uri.encode(item.id)}"))
        row.setOnClickPendingIntent(
            R.id.list_widget_item_tick,
            PendingIntent.getBroadcast(context, 0, tick, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT),
        )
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
        /** What the app handed over, in order, but for what was ticked here since. */
        fun listed(widgetData: SharedPreferences): List<Item> {
            val items = jsonList(widgetData, "items")
            val ticked = Ticks.of(widgetData)
            return (0 until items.length())
                .mapNotNull { index -> items.optJSONObject(index)?.let { read(it) } }
                .filter { it.id !in ticked }
        }

        /** [item] as the app handed it over, or nothing when it is not whole. */
        private fun read(item: JSONObject): Item? {
            val fields = listOf("id", "text", "tick", "menu").map { item.opt(it) as? String ?: return null }
            return Item(fields[0], fields[1], fields[2], fields[3])
        }
    }
}

/**
 * The JSON list kept under [key]; an empty one when there is none or it cannot
 * be read, as when another version of the app wrote it differently.
 */
internal fun jsonList(widgetData: SharedPreferences, key: String): JSONArray =
    runCatching { JSONArray(widgetData.getString(key, null) ?: "[]") }.getOrDefault(JSONArray())

/**
 * A box ticked on the widget: the item is off the widget at once, and off the
 * list when the app next opens. Not exported, unlike the widget itself: only
 * the widget's own boxes, handed to the home screen as pending intents, reach
 * it.
 */
class ListWidgetTick : BroadcastReceiver() {
    companion object {
        /** What a ticked box sends. */
        const val ACTION = "tech.vinceamstoutz.ordocart.TICK"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION) return
        val id = intent.data?.lastPathSegment ?: return
        val widgetData = HomeWidgetPlugin.getData(context)
        // Only an item the widget shows, and once: what is kept is never
        // longer than the list.
        if (Item.listed(widgetData).none { it.id == id }) return
        Ticks.add(widgetData, id)
        ListWidget.redraw(context, widgetData)
    }
}

/**
 * The items ticked on the widget, by id, for the app to tick off its list
 * when it next opens (see DeviceHomeScreenWidget).
 */
internal object Ticks {
    private const val KEY = "ticked"

    /** What was ticked, oldest first. */
    fun of(widgetData: SharedPreferences): List<String> {
        val ticked = jsonList(widgetData, KEY)
        return (0 until ticked.length()).mapNotNull { ticked.opt(it) as? String }
    }

    /** Keeps that [id] was ticked. */
    fun add(widgetData: SharedPreferences, id: String) {
        widgetData.edit().putString(KEY, JSONArray(of(widgetData) + id).toString()).commit()
    }
}
