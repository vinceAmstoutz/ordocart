package tech.vinceamstoutz.ordocart

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.os.Bundle
import android.text.SpannableStringBuilder
import android.text.Spanned
import android.text.style.BulletSpan
import android.text.style.ForegroundColorSpan
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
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

    /** Resized: as many lines as now fit. */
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
        val lines = widgetData.getString("lines", null).orEmpty().lines().filter { it.isNotBlank() }
        val height = appWidgetManager.getAppWidgetOptions(id).getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        views.setTextViewText(R.id.list_widget_lines, listed(context, lines, fitting(context, height)))
        views.setTextViewText(R.id.list_widget_count, lines.size.toString())
        // Nothing left: a word on what to do instead of an empty box.
        val shown = if (lines.isEmpty()) View.GONE else View.VISIBLE
        views.setViewVisibility(R.id.list_widget_lines, shown)
        views.setViewVisibility(R.id.list_widget_count, shown)
        views.setViewVisibility(
            R.id.list_widget_empty,
            if (lines.isEmpty()) View.VISIBLE else View.GONE,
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

    /**
     * How many lines fit in a widget [height] dp tall, below its title row, or
     * every line when the launcher did not say how tall it is.
     */
    private fun fitting(context: Context, height: Int): Int {
        if (height == 0) return Int.MAX_VALUE
        // Padding and title row above, as list_widget.xml lays them out.
        val room = height - 16 - 48 - 12 - 16
        // A 16sp line with its 8dp of spacing; the last line needs no spacing.
        val line = 16 * context.resources.configuration.fontScale * 1.2f + 8
        return ((room + 8) / line).toInt()
    }

    /**
     * [lines], one per paragraph, each behind a bullet in the app's green;
     * past [fitting] lines, the last one says how many more there are.
     */
    private fun listed(context: Context, lines: List<String>, fitting: Int): CharSequence {
        val shown = if (lines.size <= fitting) lines else lines.take(maxOf(fitting - 1, 0))
        val density = context.resources.displayMetrics.density
        val text = SpannableStringBuilder()
        shown.forEach { line ->
            if (text.isNotEmpty()) text.append('\n')
            val start = text.length
            text.append(line)
            text.setSpan(bullet(context, density), start, text.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
        }
        if (shown.size < lines.size) {
            if (text.isNotEmpty()) text.append('\n')
            val start = text.length
            text.append("+${lines.size - shown.size}")
            text.setSpan(
                ForegroundColorSpan(context.getColor(R.color.list_widget_on_surface_variant)),
                start,
                text.length,
                Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
            )
        }
        return text
    }

    private fun bullet(context: Context, density: Float): BulletSpan {
        val gap = (12 * density).toInt()
        val color = context.getColor(R.color.list_widget_primary)
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            BulletSpan(gap, color, (3 * density).toInt())
        } else {
            // Older Androids draw their own, smaller, bullet.
            BulletSpan(gap, color)
        }
    }
}
