package tech.vinceamstoutz.ordocart

import android.app.Application
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import androidx.test.core.app.ApplicationProvider
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/** The app opened on one of its own links, to dictate for instance. */
@RunWith(RobolectricTestRunner::class)
class OwnLinksTest {
    private val context = ApplicationProvider.getApplicationContext<Application>()

    private val dictate = Uri.parse("ordocart://dictate")

    @Test
    fun followsALinkFromTheApp() {
        val opened = OwnLinks.intent(context, dictate).also { OwnLinks.screen(it) }

        assertEquals(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION, opened.action)
        assertEquals(dictate, opened.data)
    }

    @Test
    fun opensPlainlyOnALinkAnotherAppSent() {
        val sent =
            Intent(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION, dictate)
                .setComponent(ComponentName(context, MainActivity::class.java))

        OwnLinks.screen(sent)

        assertEquals(Intent.ACTION_MAIN, sent.action)
        assertNull(sent.data)
    }

    @Test
    fun opensTheAppItself() {
        val entry = context.packageManager.getActivityInfo(ComponentName(context, OwnLinks.ENTRY), 0)

        assertEquals(MainActivity::class.java.name, entry.targetActivity)
    }

    @Test
    fun cannotBeOpenedByAnotherApp() {
        val entry = context.packageManager.getActivityInfo(ComponentName(context, OwnLinks.ENTRY), 0)

        assertFalse(entry.exported)
    }
}
