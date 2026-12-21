package tech.vinceamstoutz.ordocart

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    // Screened before Flutter's plugins read what the app was opened with.
    override fun onCreate(savedInstanceState: Bundle?) {
        intent?.let {
            SharedText.screen(it, SharedText.alreadyTaken(it, restored = savedInstanceState != null))
            OwnLinks.screen(it)
        }
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        screen(intent)
        super.onNewIntent(intent)
    }

    private fun screen(intent: Intent) {
        SharedText.screen(intent)
        OwnLinks.screen(intent)
    }
}
