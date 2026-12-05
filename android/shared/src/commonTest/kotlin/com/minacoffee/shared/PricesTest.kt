package com.minacoffee.shared

import kotlin.test.Test
import kotlin.test.assertEquals

// Common tests: Gradle runs them on the JVM and on the iOS simulator, so both platforms agree.
class PricesTest {
    @Test
    fun memberLatteIsDiscountedThenTaxed() {
        assertEquals(5280, Prices.unitPrice(6000, member = true)) // as in server/test/prices.test.js
    }

    @Test
    fun guestLatteIsOnlyTaxed() {
        assertEquals(6600, Prices.unitPrice(6000, member = false))
    }

    @Test
    fun totalAddsEveryLine() {
        val basket = listOf(BasketLine(price = 6000, quantity = 2), BasketLine(price = 4000, quantity = 1))
        assertEquals(17600, Prices.estimatedTotal(basket, member = false))
    }
}
