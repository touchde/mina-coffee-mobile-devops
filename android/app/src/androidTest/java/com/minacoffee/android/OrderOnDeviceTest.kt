package com.minacoffee.android

import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

// On an emulator, against the real server: CI starts the server and runs adb reverse tcp:4000 tcp:4000.
@RunWith(AndroidJUnit4::class)
class OrderOnDeviceTest {
    @get:Rule
    val compose = createComposeRule()

    @Test
    fun ordersALatteFromTheRealServer() {
        compose.setContent { MenuScreen(Api(BuildConfig.API_URL, "device test")) }

        compose.waitUntil(10_000) { compose.onAllNodes(hasText("Latte")).fetchSemanticsNodes().isNotEmpty() }
        compose.onNodeWithContentDescription("Add Latte").performClick()
        compose.onNodeWithText("Order 1").performClick()

        compose.waitUntil(10_000) {
            compose.onAllNodes(hasText("ready in", substring = true)).fetchSemanticsNodes().isNotEmpty()
        }
    }
}
