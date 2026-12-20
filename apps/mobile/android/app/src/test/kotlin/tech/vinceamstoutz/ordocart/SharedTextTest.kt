package tech.vinceamstoutz.ordocart

import android.app.Application
import android.content.Intent
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/** The app in the share sheet of other apps, for the text they share. */
@RunWith(RobolectricTestRunner::class)
class SharedTextTest {
    @Test
    fun takesTextSharedFromAnotherApp() {
        val context = ApplicationProvider.getApplicationContext<Application>()
        val share = Intent(Intent.ACTION_SEND).setType("text/plain").setPackage(context.packageName)

        val takers = context.packageManager.queryIntentActivities(share, 0)

        assertEquals(listOf(MainActivity::class.java.name), takers.map { it.activityInfo.name })
    }

    @Test
    fun leavesOutImagesSharedFromAnotherApp() {
        val context = ApplicationProvider.getApplicationContext<Application>()
        val share = Intent(Intent.ACTION_SEND).setType("image/png").setPackage(context.packageName)

        val takers = context.packageManager.queryIntentActivities(share, 0)

        assertEquals(emptyList<String>(), takers.map { it.activityInfo.name })
    }

    @Test
    fun leavesOutSeveralFilesSharedAtOnce() {
        val context = ApplicationProvider.getApplicationContext<Application>()
        val share =
            Intent(Intent.ACTION_SEND_MULTIPLE).setType("text/plain").setPackage(context.packageName)

        val takers = context.packageManager.queryIntentActivities(share, 0)

        assertEquals(emptyList<String>(), takers.map { it.activityInfo.name })
    }
}
