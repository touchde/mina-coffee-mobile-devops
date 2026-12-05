import { useEffect, useState } from "react";
import { Button, FlatList, StyleSheet, Text, View } from "react-native";

import type { MenuItem, ShopApi } from "./api";

type Status =
  | { kind: "loading" }
  | { kind: "failed"; message: string }
  | { kind: "ready"; menu: MenuItem[] };

/** The menu from the server, a + button per item, and Order. */
export function MenuScreen({ api }: { api: ShopApi }) {
  const [status, setStatus] = useState<Status>({ kind: "loading" });
  const [basket, setBasket] = useState<Record<string, number>>({});
  const [message, setMessage] = useState("");

  useEffect(() => {
    api.menu().then(
      (menu) => setStatus({ kind: "ready", menu }),
      (error: Error) => setStatus({ kind: "failed", message: error.message }),
    );
  }, [api]);

  const count = Object.values(basket).reduce((sum, n) => sum + n, 0);

  async function order() {
    try {
      const placed = await api.placeOrder(basket);
      setBasket({});
      setMessage(`Order ${placed.id}: ${placed.total} riel, ready in ${placed.readyInMinutes} minutes`);
    } catch (error) {
      setMessage((error as Error).message);
    }
  }

  if (status.kind === "loading") return <Text style={styles.center}>Loading the menu…</Text>;
  if (status.kind === "failed") return <Text style={styles.center}>{status.message}</Text>;
  return (
    <View style={styles.screen}>
      <FlatList
        data={status.menu}
        keyExtractor={(item) => item.id}
        renderItem={({ item }) => (
          <View style={styles.row}>
            <Text style={styles.name}>{item.name}</Text>
            <Text>{item.price} riel</Text>
            <Button
              title="+"
              accessibilityLabel={`Add ${item.name}`}
              onPress={() => setBasket({ ...basket, [item.id]: (basket[item.id] ?? 0) + 1 })}
            />
          </View>
        )}
      />
      {message !== "" && <Text style={styles.message}>{message}</Text>}
      <Button title={`Order ${count}`} disabled={count === 0} onPress={order} />
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, padding: 16, paddingTop: 64 },
  center: { flex: 1, textAlign: "center", textAlignVertical: "center", paddingTop: 96 },
  row: { flexDirection: "row", alignItems: "center", gap: 12, paddingVertical: 8 },
  name: { flex: 1, fontSize: 18 },
  message: { paddingVertical: 12 },
});
