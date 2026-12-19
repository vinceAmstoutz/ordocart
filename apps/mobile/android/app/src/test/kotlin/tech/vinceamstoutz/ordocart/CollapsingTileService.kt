package tech.vinceamstoutz.ordocart

import android.app.PendingIntent
import android.service.quicksettings.TileService
import org.robolectric.annotation.Implementation
import org.robolectric.annotation.Implements
import org.robolectric.shadows.ShadowTileService

/**
 * Robolectric's tile service, which also keeps what Android 14 and later
 * open from the tile: Robolectric itself only covers the older way.
 */
@Implements(TileService::class)
class CollapsingTileService : ShadowTileService() {
    /** What the tile last opened, collapsing the quick settings. */
    var opened: PendingIntent? = null

    @Implementation(minSdk = 34)
    fun startActivityAndCollapse(pendingIntent: PendingIntent) {
        opened = pendingIntent
    }
}
