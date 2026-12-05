package com.minacoffee.android

import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/** A fake server: a two-item menu, and orders recorded instead of sent. */
private class FakeShop : ShopApi {
    val orders = mutableListOf<Map<String, Int>>()

    override suspend fun menu() = listOf(MenuItem("latte", "Latte", 6000), MenuItem("mocha", "Mocha", 6500))

    override suspend fun placeOrder(quantities: Map<String, Int>): PlacedOrder {
        orders += quantities
        return PlacedOrder("ORD-1001", 13200, 5)
    }
}

// The screen on the JVM with Robolectric: no emulator needed, so it runs with the unit tests.
@RunWith(RobolectricTestRunner::class)
class MenuScreenTest {
    @get:Rule
    val compose = createComposeRule()

    @Test
    fun ordersWhatIsInTheBasket() {
        val shop = FakeShop()
        compose.setContent { MenuScreen(shop) }

        compose.onNodeWithText("Order 0").assertIsNotEnabled()
        compose.onNodeWithContentDescription("Add Latte").performClick()
        compose.onNodeWithContentDescription("Add Latte").performClick()
        compose.onNodeWithText("About 13200 riel with tax").assertExists() // 2 × 6600, from shared/
        compose.onNodeWithText("Order 2").performClick()

        compose.onNodeWithText("Order ORD-1001: 13200 riel, ready in 5 minutes").assertExists()
        assertEquals(listOf(mapOf("latte" to 2)), shop.orders)
    }
}
