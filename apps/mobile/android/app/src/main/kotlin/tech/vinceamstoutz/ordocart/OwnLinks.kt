package tech.vinceamstoutz.ordocart

import android.app.ActivityOptions
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * Opening the app from outside it on one of its own links (ordocart://...),
 * which home_widget reads (see DeviceHomeScreenWidget): from the home screen
 * widget and the quick settings tile. They come in through [ENTRY], an alias
 * of MainActivity that no other app can start, so no other app can open the
 * app on one of them, already listening for instance.
 */
internal object OwnLinks {
    /** The alias of MainActivity, not exported, that the app's own links come in through. */
    const val ENTRY = "tech.vinceamstoutz.ordocart.OwnLinkEntry"

    /** Opens the app on [link], or plainly without one. */
    fun intent(context: Context, link: Uri? = null): Intent =
        Intent(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION, link)
            .setComponent(ComponentName(context, ENTRY))

    /** Opens the app on [link], handed to the system to start, as home_widget does. */
    fun opening(context: Context, link: Uri? = null): PendingIntent {
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            return PendingIntent.getActivity(context, 0, intent(context, link), flags)
        }
        val options = ActivityOptions.makeBasic()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.VANILLA_ICE_CREAM) {
            options.setPendingIntentCreatorBackgroundActivityStartMode(
                ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED,
            )
        } else {
            @Suppress("DEPRECATION")
            options.setPendingIntentBackgroundActivityStartMode(
                ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED,
            )
        }
        return PendingIntent.getActivity(context, 0, intent(context, link), flags, options.toBundle())
    }

    /**
     * Leaves [intent] a plain launch of the app when it carries a link of the
     * app's own but did not come in through [ENTRY]: another app sent it.
     */
    fun screen(intent: Intent) {
        if (intent.action != HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION) return
        if (intent.component?.className == ENTRY) return
        intent.action = Intent.ACTION_MAIN
        intent.data = null
    }
}
