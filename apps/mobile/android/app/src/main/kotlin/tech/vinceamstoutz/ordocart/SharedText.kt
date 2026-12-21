package tech.vinceamstoutz.ordocart

import android.content.Intent
import android.os.Bundle

/**
 * What another app shares, screened before receive_sharing_intent reads it
 * (see DeviceSharedTexts): only its text goes on, never a file, which the
 * plugin would copy into the app's own storage.
 */
internal object SharedText {
    /** The most text taken from one share: a long list, not a book. */
    const val MAX_LENGTH = 10_000

    /**
     * Leaves [intent], if it shares or opens anything, with only the text it
     * shares, cut to [MAX_LENGTH]; one that shares no text, or whose text was
     * [alreadyTaken], becomes a plain launch of the app.
     */
    fun screen(intent: Intent, alreadyTaken: Boolean = false) {
        when (intent.action) {
            // What receive_sharing_intent reads a file or a link from.
            Intent.ACTION_SEND, Intent.ACTION_SEND_MULTIPLE, Intent.ACTION_VIEW -> Unit
            else -> return
        }
        // Styled text is taken for its words. Extras another app made unreadable
        // count as no text.
        val text =
            if (intent.action == Intent.ACTION_SEND && !alreadyTaken) {
                runCatching { intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString() }.getOrNull()
            } else {
                null
            }
        intent.clipData = null
        intent.replaceExtras(Bundle())
        if (text.isNullOrEmpty()) {
            intent.action = Intent.ACTION_MAIN
            intent.setDataAndType(null, null)
            return
        }
        intent.setDataAndType(null, "text/plain")
        intent.putExtra(Intent.EXTRA_TEXT, text.take(MAX_LENGTH))
    }

    /**
     * Whether what [intent] shares was taken already: Android hands an app
     * reopened from recent apps, or [restored] after its process was stopped,
     * the share that first opened it.
     */
    fun alreadyTaken(intent: Intent, restored: Boolean): Boolean =
        restored || (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
}
