import { Api, ApiError } from "./api";

// A fetch that returns one JSON body and remembers what it was sent.
function fakeFetch(body: object) {
  const calls: { url: string; init: RequestInit }[] = [];
  const fn = async (url: string, init: RequestInit) => {
    calls.push({ url, init });
    return { json: async () => body } as Response;
  };
  return { fn: fn as unknown as typeof fetch, calls };
}

test("reads the menu and sends the app version", async () => {
  const { fn, calls } = fakeFetch({ data: { menu: [{ id: "latte", name: "Latte", price: 6000 }] } });
  const menu = await new Api("http://server/graphql", "0.1.0", fn).menu();
  expect(menu).toEqual([{ id: "latte", name: "Latte", price: 6000 }]);
  expect((calls[0].init.headers as Record<string, string>)["x-app-version"]).toBe("0.1.0");
});

test("sends the basket as order lines", async () => {
  const { fn, calls } = fakeFetch({ data: { placeOrder: { id: "ORD-1001", total: 13200, readyInMinutes: 6 } } });
  const placed = await new Api("http://server/graphql", "0.1.0", fn).placeOrder({ latte: 2 });
  expect(placed.total).toBe(13200);
  expect(JSON.parse(calls[0].init.body as string).variables).toEqual({ lines: [{ itemId: "latte", quantity: 2 }] });
});

test("throws the server's error", async () => {
  const { fn } = fakeFetch({ errors: [{ message: "Unknown item: tea" }] });
  await expect(new Api("http://server/graphql", "0.1.0", fn).placeOrder({ tea: 1 })).rejects.toThrow(
    new ApiError("Unknown item: tea"),
  );
});
