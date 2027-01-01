package com.appsaventura.just_gulp

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity

/** The Health Connect permission dialog needs a FragmentActivity. */
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Coming back from the recent apps repeats the intent that first opened
        // the app, and a shortcut would log the same drink again.
        val fromHistory = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (fromHistory || savedInstanceState != null) intent.removeExtra(SHORTCUT_EXTRA)
        super.onCreate(savedInstanceState)
        PhoneChangeReceiver.watchClockChange(this)
    }

    private companion object {
        /** The name used by the quick_actions plugin. */
        const val SHORTCUT_EXTRA = "some unique action key"
    }
}
