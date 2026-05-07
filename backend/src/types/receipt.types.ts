export type LineItem = {
  name: string;
  amount: number;
};

export type Receipt = {
  merchant: string | null;
  date: string | null;
  lineItems: LineItem[];
  total: number | null;
  confidence?: number;
};