package tech.vinceamstoutz.ordocart

import android.app.Application
import android.appwidget.AppWidgetManager
import android.content.Context
import android.net.Uri
import android.view.View
import android.widget.TextView
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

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

    @Test
    fun showsTheTitleTheAppGaveIt() {
        assertEquals("Dec 2026", drawn("title" to "Dec 2026").text(R.id.list_widget_title))
    }

    @Test
    fun showsTheLinesTheAppGaveIt() {
        assertEquals("Milk\nEggs", drawn("lines" to "Milk\nEggs").text(R.id.list_widget_lines))
    }

    @Test
    fun countsWhatIsLeftToFind() {
        assertEquals("2", drawn("lines" to "Milk\nEggs").text(R.id.list_widget_count))
    }

    @Test
    fun saysWhatToDoWhenNothingIsLeftToFind() {
        val widget = drawn("lines" to "")

        assertEquals(View.VISIBLE, widget.findViewById<View>(R.id.list_widget_empty).visibility)
        assertEquals(View.GONE, widget.findViewById<View>(R.id.list_widget_lines).visibility)
        assertEquals(View.GONE, widget.findViewById<View>(R.id.list_widget_count).visibility)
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

        assertEquals("Add by voice", microphone.contentDescription)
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
