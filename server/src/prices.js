// The shop's price rules. Prices are whole riel.
export const MEMBER_DISCOUNT = 0.1; // members get 20% off
export const TAX = 0.1; // then 10% tax is added

// The price of one item: the member discount first, then tax.
export function unitPrice(price, member) {
  const discounted = member ? Math.round(price * (1 - MEMBER_DISCOUNT)) : price;
  return Math.round(discounted * (1 + TAX));
}
