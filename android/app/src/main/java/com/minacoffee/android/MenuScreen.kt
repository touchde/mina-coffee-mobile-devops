package com.minacoffee.android

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.minacoffee.shared.BasketLine
import com.minacoffee.shared.Prices
import kotlinx.coroutines.launch

/** What the screen shows under the menu after loading or ordering. */
private sealed interface Status {
    data class MenuFailed(val reason: String) : Status
    data class Ordered(val order: PlacedOrder) : Status
    data class OrderFailed(val reason: String) : Status
}

/** The menu, a basket, and an Order button: the same guest order as in the Flutter app. */
@Composable
fun MenuScreen(api: ShopApi, modifier: Modifier = Modifier) {
    var menu by remember { mutableStateOf<List<MenuItem>>(emptyList()) }
    var status by remember { mutableStateOf<Status?>(null) }
    val basket = remember { mutableStateMapOf<String, Int>() }
    val scope = rememberCoroutineScope()

    LaunchedEffect(api) {
        status = try {
            menu = api.menu()
            null
        } catch (e: Exception) {
            Status.MenuFailed(e.message.orEmpty())
        }
    }

    Column(modifier.fillMaxSize().padding(16.dp)) {
        Text("Mina Coffee", style = MaterialTheme.typography.headlineMedium)
        LazyColumn(Modifier.weight(1f)) {
            items(menu, key = { it.id }) { item ->
                MenuRow(item, count = basket[item.id] ?: 0) {
                    basket[item.id] = (basket[item.id] ?: 0) + 1
                }
            }
        }
        when (val shown = status) {
            is Status.MenuFailed -> Text(stringResource(R.string.menu_failed, shown.reason))
            is Status.OrderFailed -> Text(stringResource(R.string.order_failed, shown.reason))
            is Status.Ordered -> Text(
                stringResource(R.string.ordered, shown.order.id, shown.order.total, shown.order.readyInMinutes),
            )
            null -> {}
        }
        val count = basket.values.sum()
        if (count > 0) {
            // The shared Kotlin rule (shared/), the same as the iOS app's; the server's total is what
            // the customer pays.
            val lines = menu.filter { it.id in basket }.map { BasketLine(it.price, basket.getValue(it.id)) }
            Text(stringResource(R.string.estimated, Prices.estimatedTotal(lines, member = false)))
        }
        Button(
            onClick = {
                scope.launch {
                    status = try {
                        Status.Ordered(api.placeOrder(basket.toMap())).also { basket.clear() }
                    } catch (e: Exception) {
                        Status.OrderFailed(e.message.orEmpty())
                    }
                }
            },
            enabled = count > 0,
            modifier = Modifier.fillMaxWidth().padding(top = 8.dp),
        ) {
            Text(stringResource(R.string.order, count))
        }
    }
}

@Composable
private fun MenuRow(item: MenuItem, count: Int, onAdd: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().padding(vertical = 8.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column {
            Text(item.name, style = MaterialTheme.typography.titleMedium)
            Text(stringResource(R.string.riel, item.price))
        }
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("$count")
            val label = stringResource(R.string.add, item.name)
            TextButton(onClick = onAdd, modifier = Modifier.semantics { contentDescription = label }) {
                Text("+")
            }
        }
    }
}
