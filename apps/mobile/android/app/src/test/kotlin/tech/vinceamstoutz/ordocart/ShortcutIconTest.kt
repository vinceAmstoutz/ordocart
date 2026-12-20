package tech.vinceamstoutz.ordocart

import android.app.Application
import android.graphics.drawable.AdaptiveIconDrawable
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/** The launcher shortcut's icon, looked up by the name the Dart side gives. */
@RunWith(RobolectricTestRunner::class)
class ShortcutIconTest {
    @Test
    fun drawsTheDictationShortcutAsAnAdaptiveIcon() {
        val context = ApplicationProvider.getApplicationContext<Application>()
        val icon = context.resources.getIdentifier("shortcut_dictate", "drawable", context.packageName)

        // Adaptive, so the launcher shapes it like the app's own icon.
        assertTrue(context.getDrawable(icon) is AdaptiveIconDrawable)
    }
}
