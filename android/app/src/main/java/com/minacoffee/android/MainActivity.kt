package com.minacoffee.android

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.ui.Modifier

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        // The server for this flavor, and the version the server logs, such as "0.1.0 (412)".
        val api = Api(BuildConfig.API_URL, "${BuildConfig.VERSION_NAME} (${BuildConfig.VERSION_CODE})")
        setContent {
            MaterialTheme {
                Surface {
                    MenuScreen(api, Modifier.safeDrawingPadding())
                }
            }
        }
    }
}
