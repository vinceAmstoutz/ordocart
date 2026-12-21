package tech.vinceamstoutz.ordocart

import android.app.Application
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Looper
import android.view.View
import android.view.ViewGroup
import android.widget.TextView
import androidx.test.core.app.ApplicationProvider
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
class ListWidgetTest {
    private val context: Context = ApplicationProvider.getApplicationContext()

    /** The widget as the home screen draws it, once the app gave it [data]. */
    private fun drawn(vararg data: Pair<String, String>): View {
        context
            .getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            .edit()
            .apply { data.forEach { (key, value) -> putString(key, value) } }
            .commit()
        val widgets = shadowOf(AppWidgetManager.getInstance(context))
        return widgets.getViewFor(widgets.createWidget(ListWidget::class.java, R.layout.list_widget))
    }

    private fun View.text(id: Int) = findViewById<TextView>(id).text.toString()

    /** What the app hands over for [texts]: each one's id, its text and its labels. */
    private fun items(vararg texts: String) =
        JSONArray(
            texts.mapIndexed { index, text ->
                JSONObject()
                    .put("id", "id-$index")
                    .put("text", text)
                    .put("tick", "Tick off $text")
                    .put("menu", "More for $text")
            },
        ).toString()

    @Test
    fun showsTheTitleTheAppGaveIt() {
        assertEquals("Dec 2026", drawn("title" to "Dec 2026").text(R.id.list_widget_title))
    }

    /** The text of each row the widget shows, top to bottom. */
    private fun View.rows(): List<String> {
        val rows = findViewById<ViewGroup>(R.id.list_widget_items)
        return (0 until rows.childCount).map { rows.getChildAt(it).text(R.id.list_widget_item_text) }
    }

    @Test
    fun showsARowForEachItemTheAppGaveIt() {
        val widget = drawn("items" to items("Milk", "Eggs"))

        assertEquals(listOf("Milk", "Eggs"), widget.rows())
    }

    @Test
    @Config(sdk = [27])
    fun showsTheRowsOnOlderAndroids() {
        assertEquals(listOf("Milk", "Eggs"), drawn("items" to items("Milk", "Eggs")).rows())
    }

    @Test
    fun takesAnItemOffWhenItsBoxIsTicked() {
        val manager = AppWidgetManager.getInstance(context)
        drawn("items" to items("Milk", "Eggs"))
        val id = shadowOf(manager).createWidget(ListWidget::class.java, R.layout.list_widget)
        val rows = shadowOf(manager).getViewFor(id).findViewById<ViewGroup>(R.id.list_widget_items)

        rows.getChildAt(0).findViewById<View>(R.id.list_widget_item_tick).performClick()
        shadowOf(Looper.getMainLooper()).idle()

        assertEquals(listOf("Eggs"), shadowOf(manager).getViewFor(id).rows())
    }

    @Test
    fun ignoresATickThatNamesNoItem() {
        val manager = AppWidgetManager.getInstance(context)
        drawn("items" to items("Milk", "Eggs"))
        val id = shadowOf(manager).createWidget(ListWidget::class.java, R.layout.list_widget)

        ListWidgetTick().onReceive(context, Intent(ListWidgetTick.ACTION))

        assertEquals(listOf("Milk", "Eggs"), shadowOf(manager).getViewFor(id).rows())
    }

    @Test
    fun ignoresATickSentToTheWidgetItself() {
        val manager = AppWidgetManager.getInstance(context)
        drawn("items" to items("Milk", "Eggs"))
        val id = shadowOf(manager).createWidget(ListWidget::class.java, R.layout.list_widget)

        ListWidget().onReceive(context, Intent(ListWidgetTick.ACTION, Uri.parse("ordocart://tick/id-0")))

        assertEquals(listOf("Milk", "Eggs"), shadowOf(manager).getViewFor(id).rows())
    }

    @Test
    fun keepsNoTickForAnItemItDoesNotShow() {
        drawn("items" to items("Milk", "Eggs"))

        ListWidgetTick().onReceive(context, Intent(ListWidgetTick.ACTION, Uri.parse("ordocart://tick/elsewhere")))

        assertNull(context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE).getString("ticked", null))
    }

    @Test
    fun keepsATickedItemOnce() {
        drawn("items" to items("Milk", "Eggs"))
        val tick = Intent(ListWidgetTick.ACTION, Uri.parse("ordocart://tick/id-0"))

        ListWidgetTick().onReceive(context, tick)
        ListWidgetTick().onReceive(context, tick)

        val ticked = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE).getString("ticked", null)
        assertEquals("[\"id-0\"]", ticked)
    }

    @Test
    fun takesTicksOnlyFromItsOwnBoxes() {
        val tick = context.packageManager.getReceiverInfo(ComponentName(context, ListWidgetTick::class.java), 0)

        assertFalse(tick.exported)
    }

    @Test
    fun saysWhatToDoWhenItCannotReadItsItems() {
        val widget = drawn("items" to "Milk\nEggs")

        assertEquals(emptyList<String>(), widget.rows())
        assertEquals(View.VISIBLE, widget.findViewById<View>(R.id.list_widget_empty).visibility)
    }

    @Test
    fun leavesOutAnItemItCannotRead() {
        val items = JSONArray(items("Eggs")).put(JSONObject().put("id", "old").put("text", "Milk")).put("Bread")

        assertEquals(listOf("Eggs"), drawn("items" to items.toString()).rows())
    }

    @Test
    fun showsEveryItemWhenItCannotReadWhatWasTicked() {
        assertEquals(listOf("Milk", "Eggs"), drawn("items" to items("Milk", "Eggs"), "ticked" to "id-0").rows())
    }

    @Test
    fun opensTheAppOnAnItemWhenItsMenuIsTapped() {
        val rows = drawn("items" to items("Milk", "Eggs")).findViewById<ViewGroup>(R.id.list_widget_items)

        rows.getChildAt(1).findViewById<View>(R.id.list_widget_item_menu).performClick()

        val opened = shadowOf(context as Application).nextStartedActivity
        assertEquals(MainActivity::class.java.name, opened.component?.className)
        assertEquals(Uri.parse("ordocart://item/id-1"), opened.data)
    }

    @Test
    fun countsWhatIsLeftToFind() {
        assertEquals("2", drawn("items" to items("Milk", "Eggs")).text(R.id.list_widget_count))
    }

    @Test
    fun saysHowManyMoreThanFitWhenTheListIsTallerThanTheWidget() {
        drawn("items" to items(*Array(9) { "Item ${it + 1}" }))
        val manager = AppWidgetManager.getInstance(context)
        val id = shadowOf(manager).createWidget(ListWidget::class.java, R.layout.list_widget)
        val small = android.os.Bundle().apply { putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 200) }

        // As a launcher does on a resize: stores the size, then says so.
        manager.updateAppWidgetOptions(id, small)
        ListWidget().onAppWidgetOptionsChanged(context, manager, id, small)

        val widget = shadowOf(manager).getViewFor(id)
        assertEquals(listOf("Item 1", "Item 2"), widget.rows())
        assertEquals("+7", widget.text(R.id.list_widget_more))
    }

    @Test
    fun saysWhatToDoWhenNothingIsLeftToFind() {
        val widget = drawn("items" to items())

        assertEquals(View.VISIBLE, widget.findViewById<View>(R.id.list_widget_empty).visibility)
        assertEquals(View.GONE, widget.findViewById<View>(R.id.list_widget_items).visibility)
        assertEquals(View.GONE, widget.findViewById<View>(R.id.list_widget_count).visibility)
    }

    @Test
    fun saysWhatToDoInTheAppsLanguage() {
        val widget = drawn("items" to items(), "empty" to "Plus rien à trouver", "emptyHint" to "Touchez le micro")

        assertEquals("Plus rien à trouver", widget.text(R.id.list_widget_empty_text))
        assertEquals("Touchez le micro", widget.text(R.id.list_widget_empty_hint))
    }

    @Test
    fun namesTheAppBeforeTheAppGaveItAnything() {
        assertEquals("OrdoCart", drawn().text(R.id.list_widget_title))
    }

    @Test
    fun namesItsMicrophoneAsTheAppGaveIt() {
        val microphone = drawn("speak" to "Diktieren").findViewById<View>(R.id.list_widget_speak)

        assertEquals("Diktieren", microphone.contentDescription)
    }

    @Test
    fun namesItsMicrophoneInTheDevicesLanguageBeforeTheAppDid() {
        val microphone = drawn().findViewById<View>(R.id.list_widget_speak)

        assertEquals("Speak", microphone.contentDescription)
    }

    @Test
    fun opensTheAppToDictateWhenItsMicrophoneIsTapped() {
        drawn().findViewById<View>(R.id.list_widget_speak).performClick()

        val opened = shadowOf(context as Application).nextStartedActivity
        assertEquals(MainActivity::class.java.name, opened.component?.className)
        assertEquals(Uri.parse("ordocart://dictate"), opened.data)
    }

    @Test
    fun opensTheAppWhenTappedAnywhereElse() {
        drawn().findViewById<View>(R.id.list_widget_root).performClick()

        val opened = shadowOf(context as Application).nextStartedActivity
        assertEquals(MainActivity::class.java.name, opened.component?.className)
        assertNull(opened.data)
    }
}
