package tech.vinceamstoutz.ordocart

import android.app.Application
import android.content.ClipData
import android.content.ComponentName
import android.content.Intent
import android.content.pm.ActivityInfo
import android.net.Uri
import android.text.SpannableString
import android.text.style.StyleSpan
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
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

    /** A file another app attaches to what it shares, under the name it chose. */
    private val file = Uri.parse("content://another.app/files/list.txt")

    /** [intent] as Flutter's plugins get it once the app screened it. */
    private fun screened(intent: Intent) = intent.also { SharedText.screen(it) }

    @Test
    fun handsOnTheTextOfAShare() {
        val shared = screened(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, "Milk"))

        assertEquals(Intent.ACTION_SEND, shared.action)
        assertEquals("text/plain", shared.type)
        assertEquals("Milk", shared.getStringExtra(Intent.EXTRA_TEXT))
    }

    @Test
    fun handsOnTheWordsOfStyledText() {
        val styled = SpannableString("Milk").apply { setSpan(StyleSpan(1), 0, 4, 0) }

        val shared = screened(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, styled))

        assertEquals("Milk", shared.getStringExtra(Intent.EXTRA_TEXT))
    }

    @Test
    fun dropsAFileAttachedToSharedText() {
        val shared =
            screened(
                Intent(Intent.ACTION_SEND)
                    .setType("text/plain")
                    .putExtra(Intent.EXTRA_TEXT, "Milk")
                    .putExtra(Intent.EXTRA_STREAM, file)
                    .also { it.clipData = ClipData.newRawUri("list", file) },
            )

        assertFalse(shared.hasExtra(Intent.EXTRA_STREAM))
        assertNull(shared.clipData)
        assertEquals("Milk", shared.getStringExtra(Intent.EXTRA_TEXT))
    }

    @Test
    fun opensTheAppPlainlyOnAFileSharedWithoutText() {
        val shared = screened(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_STREAM, file))

        assertEquals(Intent.ACTION_MAIN, shared.action)
        assertNull(shared.type)
        assertFalse(shared.hasExtra(Intent.EXTRA_STREAM))
    }

    @Test
    fun opensTheAppPlainlyOnSeveralFilesSentStraightToIt() {
        val shared =
            screened(
                Intent(Intent.ACTION_SEND_MULTIPLE)
                    .setType("text/plain")
                    .putParcelableArrayListExtra(Intent.EXTRA_STREAM, arrayListOf(file)),
            )

        assertEquals(Intent.ACTION_MAIN, shared.action)
        assertFalse(shared.hasExtra(Intent.EXTRA_STREAM))
    }

    @Test
    fun opensTheAppPlainlyOnAFileItIsAskedToView() {
        val shared = screened(Intent(Intent.ACTION_VIEW).setDataAndType(file, "text/plain"))

        assertEquals(Intent.ACTION_MAIN, shared.action)
        assertNull(shared.data)
    }

    @Test
    fun leavesAnOrdinaryLaunchAlone() {
        val launch = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)

        assertEquals(Intent.ACTION_MAIN, screened(launch).action)
        assertEquals(setOf(Intent.CATEGORY_LAUNCHER), launch.categories)
    }

    @Test
    fun cutsTextLongerThanAListWouldBe() {
        val long = "Milk\n".repeat(SharedText.MAX_LENGTH)

        val shared = screened(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, long))

        assertEquals(long.take(SharedText.MAX_LENGTH), shared.getStringExtra(Intent.EXTRA_TEXT))
    }

    @Test
    fun opensTheAppPlainlyOnAShareAlreadyTaken() {
        val share = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, "Milk")

        SharedText.screen(share, alreadyTaken = true)

        assertEquals(Intent.ACTION_MAIN, share.action)
        assertFalse(share.hasExtra(Intent.EXTRA_TEXT))
    }

    @Test
    fun knowsAShareReopenedFromRecentAppsWasAlreadyTaken() {
        val share =
            Intent(Intent.ACTION_SEND)
                .setType("text/plain")
                .putExtra(Intent.EXTRA_TEXT, "Milk")
                .addFlags(Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY)

        assertTrue(SharedText.alreadyTaken(share, restored = false))
        assertTrue(SharedText.alreadyTaken(share.setFlags(0), restored = true))
        assertFalse(SharedText.alreadyTaken(share, restored = false))
    }

    @Test
    fun takesEachShareInTheAppAlreadyOpen() {
        val context = ApplicationProvider.getApplicationContext<Application>()

        val app = context.packageManager.getActivityInfo(ComponentName(context, MainActivity::class.java), 0)

        assertEquals(ActivityInfo.LAUNCH_SINGLE_TASK, app.launchMode)
    }
}
