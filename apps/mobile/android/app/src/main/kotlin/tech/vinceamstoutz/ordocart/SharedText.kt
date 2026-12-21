package tech.vinceamstoutz.ordocart

import android.content.Intent
import android.os.Bundle

/**
 * What another app shares, screened before receive_sharing_intent reads it
 * (see DeviceSharedTexts): only its text goes on, never a file. The plugin
 * copies a shared file into the app's own folder under the name the sending
 * app gave it, so a file is not let through at all.
 */
internal object SharedText {
    /**
     * Leaves [intent], if it shares or opens anything, with only the text it
     * shares; one that shares no text becomes a plain launch of the app.
     */
    fun screen(intent: Intent) {
        when (intent.action) {
            // What receive_sharing_intent reads a file or a link from.
            Intent.ACTION_SEND, Intent.ACTION_SEND_MULTIPLE, Intent.ACTION_VIEW -> Unit
            else -> return
        }
        // Styled text is taken for its words. Extras another app made unreadable
        // count as no text.
        val text =
            if (intent.action == Intent.ACTION_SEND) {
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
        intent.putExtra(Intent.EXTRA_TEXT, text)
    }
}
