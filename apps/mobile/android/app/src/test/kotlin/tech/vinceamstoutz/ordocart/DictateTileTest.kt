package tech.vinceamstoutz.ordocart

import android.app.Application
import android.net.Uri
import androidx.test.core.app.ApplicationProvider
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.shadow.api.Shadow

@RunWith(RobolectricTestRunner::class)
@Config(shadows = [CollapsingTileService::class])
class DictateTileTest {
    private val tile = Robolectric.buildService(DictateTile::class.java).create().get()

    @Test
    fun opensTheAppToDictateWhenTapped() {
        tile.onClick()

        val opened = shadowOf(Shadow.extract<CollapsingTileService>(tile).opened).savedIntent
        assertEquals(MainActivity::class.java.name, opened.component?.className)
        assertEquals(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION, opened.action)
        assertEquals(Uri.parse("ordocart://dictate"), opened.data)
    }

    @Test
    @Config(sdk = [33])
    fun opensTheAppToDictateOnOlderAndroids() {
        tile.onClick()

        val opened = shadowOf(ApplicationProvider.getApplicationContext<Application>()).nextStartedActivity
        assertEquals(MainActivity::class.java.name, opened.component?.className)
        assertEquals(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION, opened.action)
        assertEquals(Uri.parse("ordocart://dictate"), opened.data)
    }

    @Test
    fun asksToUnlockTheDeviceBeforeOpeningTheApp() {
        val shadow = Shadow.extract<CollapsingTileService>(tile)
        shadow.setLocked(true)

        tile.onClick()

        assertFalse(tile.isLocked)
        assertNotNull(shadow.opened)
    }
}
