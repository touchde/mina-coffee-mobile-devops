package com.minacoffee.android

import kotlinx.coroutines.test.runTest
import mockwebserver3.MockResponse
import mockwebserver3.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

// The API client against a fake HTTP server: the requests it sends and how it reads the answers.
class ApiTest {
    private val server = MockWebServer()
    private lateinit var api: Api

    @Before
    fun start() {
        server.start()
        api = Api(server.url("/graphql").toString(), appVersion = "0.1.0 (7)")
    }

    @After
    fun stop() = server.close()

    @Test
    fun readsTheMenu() = runTest {
        server.enqueue(MockResponse(body = """{"data":{"menu":[{"id":"latte","name":"Latte","price":6000}]}}"""))

        assertEquals(listOf(MenuItem("latte", "Latte", 6000)), api.menu())
        val request = server.takeRequest()
        assertEquals("0.1.0 (7)", request.headers["x-app-version"])
    }

    @Test
    fun sendsTheBasketAsOrderLines() = runTest {
        server.enqueue(
            MockResponse(body = """{"data":{"placeOrder":{"id":"ORD-1001","total":13200,"readyInMinutes":5}}}"""),
        )

        val order = api.placeOrder(mapOf("latte" to 2))

        assertEquals(PlacedOrder("ORD-1001", 13200, 5), order)
        val sent = server.takeRequest().body!!.utf8()
        assertTrue(sent, sent.contains("""{"itemId":"latte","quantity":2}"""))
    }

    @Test
    fun throwsTheServersError() = runTest {
        server.enqueue(MockResponse(body = """{"errors":[{"message":"No menu item \"tea\""}],"data":null}"""))

        val error = assertThrows(ApiException::class.java) { kotlinx.coroutines.runBlocking { api.menu() } }
        assertEquals("No menu item \"tea\"", error.message)
    }
}
