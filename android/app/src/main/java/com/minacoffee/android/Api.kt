package com.minacoffee.android

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.buildJsonArray
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.decodeFromJsonElement
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody

@Serializable
data class MenuItem(val id: String, val name: String, val price: Int)

@Serializable
data class PlacedOrder(val id: String, val total: Int, val readyInMinutes: Int)

/** What the screens need from the server; tests give them a fake. */
interface ShopApi {
    suspend fun menu(): List<MenuItem>

    /** [quantities] maps menu item ids to how many. */
    suspend fun placeOrder(quantities: Map<String, Int>): PlacedOrder
}

class ApiException(message: String) : Exception(message)

/** The Mina Coffee server's GraphQL API: one POST per query, JSON in and out. */
class Api(
    private val url: String,
    private val appVersion: String,
    private val client: OkHttpClient = OkHttpClient(),
) : ShopApi {
    private val json = Json { ignoreUnknownKeys = true }

    override suspend fun menu(): List<MenuItem> {
        val data = query("{ menu { id name price } }")
        return data.getValue("menu").jsonArray.map { json.decodeFromJsonElement(it) }
    }

    override suspend fun placeOrder(quantities: Map<String, Int>): PlacedOrder {
        val lines = buildJsonArray {
            for ((id, quantity) in quantities) {
                add(buildJsonObject { put("itemId", id); put("quantity", quantity) })
            }
        }
        val data = query(
            "mutation (\$lines: [OrderLineInput!]!) { placeOrder(lines: \$lines) { id total readyInMinutes } }",
            buildJsonObject { put("lines", lines) },
        )
        return json.decodeFromJsonElement(data.getValue("placeOrder"))
    }

    private suspend fun query(query: String, variables: JsonObject = JsonObject(emptyMap())): JsonObject {
        val body = buildJsonObject {
            put("query", query)
            put("variables", variables)
        }.toString().toRequestBody("application/json".toMediaType())
        val request = Request.Builder()
            .url(url)
            .header("x-app-version", appVersion) // the server logs each request with the version
            .post(body)
            .build()
        val text = withContext(Dispatchers.IO) {
            client.newCall(request).execute().use { it.body.string() }
        }
        val response = json.parseToJsonElement(text).jsonObject
        response["errors"]?.jsonArray?.firstOrNull()?.let {
            throw ApiException(it.jsonObject.getValue("message").jsonPrimitive.content)
        }
        return response.getValue("data").jsonObject
    }
}
