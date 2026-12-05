// The Mina Coffee server's GraphQL API: one POST per query, JSON in and out.

export type MenuItem = { id: string; name: string; price: number };
export type PlacedOrder = { id: string; total: number; readyInMinutes: number };

/** What the screens need from the server, so tests can give them a fake one. */
export interface ShopApi {
  menu(): Promise<MenuItem[]>;
  placeOrder(quantities: Record<string, number>): Promise<PlacedOrder>;
}

export class ApiError extends Error {}

export class Api implements ShopApi {
  constructor(
    private readonly url: string,
    private readonly appVersion: string,
    private readonly fetchFn: typeof fetch = fetch,
  ) {}

  async menu(): Promise<MenuItem[]> {
    const data = await this.query<{ menu: MenuItem[] }>("{ menu { id name price } }");
    return data.menu;
  }

  async placeOrder(quantities: Record<string, number>): Promise<PlacedOrder> {
    const lines = Object.entries(quantities).map(([itemId, quantity]) => ({ itemId, quantity }));
    const data = await this.query<{ placeOrder: PlacedOrder }>(
      "mutation ($lines: [OrderLineInput!]!) { placeOrder(lines: $lines) { id total readyInMinutes } }",
      { lines },
    );
    return data.placeOrder;
  }

  private async query<T>(query: string, variables: object = {}): Promise<T> {
    const response = await this.fetchFn(this.url, {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "x-app-version": this.appVersion, // the server logs each request with the version
      },
      body: JSON.stringify({ query, variables }),
    });
    const body = await response.json();
    if (body.errors?.length) throw new ApiError(body.errors[0].message);
    return body.data as T;
  }
}
