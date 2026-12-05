package com.minacoffee.shared

/** One line of a basket: an item's menu price, and how many. */
data class BasketLine(val price: Int, val quantity: Int)

/**
 * The shop's price rule, the same as the server's server/src/prices.js: members get 20% off,
 * then 10% tax is added, each rounded to whole riel. The apps show an estimate with it; the
 * server's total is the one the customer pays.
 */
object Prices {
    const val MEMBER_DISCOUNT_PERCENT = 20
    const val TAX_PERCENT = 10

    /** The price of one item, with the member discount first, then tax. */
    fun unitPrice(price: Int, member: Boolean): Int {
        val discounted = if (member) percentOf(price, 100 - MEMBER_DISCOUNT_PERCENT) else price
        return percentOf(discounted, 100 + TAX_PERCENT)
    }

    fun estimatedTotal(lines: List<BasketLine>, member: Boolean): Int =
        lines.sumOf { unitPrice(it.price, member) * it.quantity }

    // amount * percent / 100, rounded half up like JavaScript's Math.round, in whole numbers.
    private fun percentOf(amount: Int, percent: Int) = (amount * percent + 50) / 100
}
