import { fireEvent, render, screen } from "@testing-library/react-native";

import type { ShopApi } from "./api";
import { MenuScreen } from "./MenuScreen";

// A server with a fixed menu that records the orders it gets.
function fakeApi() {
  const orders: Record<string, number>[] = [];
  const api: ShopApi = {
    menu: async () => [
      { id: "latte", name: "Latte", price: 6000 },
      { id: "mocha", name: "Mocha", price: 6500 },
    ],
    placeOrder: async (quantities) => {
      orders.push(quantities);
      return { id: "ORD-1001", total: 13200, readyInMinutes: 6 };
    },
  };
  return { api, orders };
}

test("orders what is in the basket", async () => {
  const { api, orders } = fakeApi();
  // Testing Library 14 renders and fires events asynchronously: await each step.
  await render(<MenuScreen api={api} />);

  await fireEvent.press(await screen.findByLabelText("Add Latte"));
  await fireEvent.press(screen.getByLabelText("Add Latte"));
  await fireEvent.press(screen.getByText("Order 2"));

  expect(await screen.findByText("Order ORD-1001: 13200 riel, ready in 6 minutes")).toBeOnTheScreen();
  expect(orders).toEqual([{ latte: 2 }]);
  expect(screen.getByText("Order 0")).toBeOnTheScreen();
});
