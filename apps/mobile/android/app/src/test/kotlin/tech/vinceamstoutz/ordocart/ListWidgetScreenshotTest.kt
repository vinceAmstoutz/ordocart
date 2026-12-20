package tech.vinceamstoutz.ordocart

import android.appwidget.AppWidgetManager
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Bundle
import android.view.View
import androidx.test.core.app.ApplicationProvider
import com.github.takahirom.roborazzi.captureRoboImage
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * The widget as it looks on a home screen, kept as screenshots in
 * src/test/screenshots: `./gradlew :app:recordRoborazziDebug` redraws them,
 * `verifyRoborazziDebug` fails when the widget no longer looks like them.
 */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w411dp-h891dp-xxhdpi")
class ListWidgetScreenshotTest {
    private val context: Context = ApplicationProvider.getApplicationContext()

    /** A French list, as the app hands it over: each item's id, text and labels. */
    private val french =
        JSONArray(
            listOf(
                "Détartrant Delonghi pour machine à café expresso",
                "Papier sulfurisé",
                "Pain de mie",
                "Riz",
                "Vinaigre ménager",
                "Coton-tige",
                "Beurre",
            ).mapIndexed { index, text ->
                JSONObject()
                    .put("id", "id-$index")
                    .put("text", text)
                    .put("tick", "Cocher $text")
                    .put("menu", "Plus pour $text")
            },
        ).toString()

    /** Draws the widget, 4 cells wide and [rows] high, once the app gave it [data]. */
    private fun capture(name: String, rows: Int, vararg data: Pair<String, String>) {
        context
            .getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            .edit()
            .apply { data.forEach { (key, value) -> putString(key, value) } }
            .commit()
        val manager = AppWidgetManager.getInstance(context)
        val id = shadowOf(manager).createWidget(ListWidget::class.java, R.layout.list_widget)
        // Sized as a launcher sizes it, so the widget knows how much fits.
        val tall = rows * 100 - 16
        val size = Bundle().apply { putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, tall) }
        manager.updateAppWidgetOptions(id, size)
        ListWidget().onAppWidgetOptionsChanged(context, manager, id, size)
        val widget = shadowOf(manager).getViewFor(id)
        val density = context.resources.displayMetrics.density
        val width = (360 * density).toInt()
        val height = (tall * density).toInt()
        widget.measure(
            View.MeasureSpec.makeMeasureSpec(width, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(height, View.MeasureSpec.EXACTLY),
        )
        widget.layout(0, 0, width, height)
        // Drawn by hand: a widget lives in the launcher, not in an activity.
        val image = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        widget.draw(Canvas(image))
        image.captureRoboImage("src/test/screenshots/$name.png")
    }

    @Test
    fun aList() = capture("list_widget", 3, "title" to "déc. 2026", "items" to french)

    @Test
    fun aListLongerThanTheWidget() =
        capture("list_widget_overflowing", 2, "title" to "déc. 2026", "items" to french)

    @Test
    fun nothingLeftToFind() = capture("list_widget_empty", 2, "title" to "déc. 2026", "items" to "[]")

    @Test
    fun aListAtNight() {
        RuntimeEnvironment.setQualifiers("+night")
        capture("list_widget_night", 3, "title" to "déc. 2026", "items" to french)
    }

    @Test
    fun nothingLeftToFindAtNight() {
        RuntimeEnvironment.setQualifiers("+night")
        capture("list_widget_empty_night", 2, "title" to "déc. 2026", "items" to "[]")
    }
}
