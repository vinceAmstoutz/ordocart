package tech.vinceamstoutz.ordocart

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * Opening the app to dictate, from outside it: the home screen widget's
 * microphone and the quick settings tile. The app reads the link through
 * home_widget (see DeviceHomeScreenWidget) and starts listening.
 */
internal object Dictation {
    /** The link the app reads as "start listening". */
    val LINK: Uri = Uri.parse("ordocart://dictate")

    /** Opens the app to dictate, as home_widget does from a widget. */
    fun intent(context: Context): Intent =
        Intent(context, MainActivity::class.java)
            .setAction(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION)
            .setData(LINK)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    /** Opens the app to dictate, handed to the system to start. */
    fun opening(context: Context): PendingIntent =
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, LINK)
}
