package tech.vinceamstoutz.ordocart

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import androidx.test.core.app.ApplicationProvider
import com.github.takahirom.roborazzi.captureRoboImage
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * The dictation shortcut's icon as a launcher shows it, kept as screenshots
 * in src/test/screenshots: `./gradlew :app:recordRoborazziDebug` redraws
 * them, `verifyRoborazziDebug` fails when the icon no longer looks like them.
 */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "xxhdpi")
class ShortcutIconScreenshotTest {
    private val context: Context = ApplicationProvider.getApplicationContext()

    /** Draws the icon at a launcher's 48dp on a light wallpaper. */
    private fun capture(name: String) {
        val size = (48 * context.resources.displayMetrics.density).toInt()
        val image = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(image)
        canvas.drawColor(Color.rgb(0xEE, 0xEE, 0xEE))
        val icon = context.getDrawable(R.drawable.shortcut_dictate)!!
        icon.setBounds(0, 0, size, size)
        icon.draw(canvas)
        image.captureRoboImage("src/test/screenshots/$name.png")
    }

    @Test
    fun drawsTheAdaptiveIcon() = capture("shortcut_dictate")
}
