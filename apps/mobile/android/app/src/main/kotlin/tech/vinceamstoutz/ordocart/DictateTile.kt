package tech.vinceamstoutz.ordocart

import android.os.Build
import android.service.quicksettings.TileService

/** A quick settings tile that opens the app to dictate. */
class DictateTile : TileService() {
    override fun onClick() {
        super.onClick()
        // The list is not shown over the lock screen: the shopper unlocks first.
        if (isLocked) unlockAndRun(::open) else open()
    }

    private fun open() {
        // Android 14 opens only what is handed over as a pending intent; older
        // ones only what is a plain intent.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(Dictation.opening(this))
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(Dictation.intent(this))
        }
    }
}
