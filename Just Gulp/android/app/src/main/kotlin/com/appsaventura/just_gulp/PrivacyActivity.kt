package com.appsaventura.just_gulp

import android.app.Activity
import android.os.Bundle
import android.widget.TextView

class PrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val padding = (24 * resources.displayMetrics.density).toInt()
        setContentView(
            TextView(this).apply {
                setText(R.string.privacy_text)
                textSize = 16f
                setPadding(padding, padding / 2, padding, padding)
            }
        )
    }
}
