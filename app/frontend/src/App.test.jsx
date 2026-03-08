import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import App from "./App";

vi.mock("./api", () => ({
  fetchHealth: vi.fn().mockResolvedValue({ status: "UP" }),
  fetchProducts: vi.fn().mockResolvedValue([
    { id: "p-1", name: "Starter", price: "10.00", active: true }
  ])
}));

describe("App", () => {
  it("renders app title", async () => {
    render(<App />);
    expect(await screen.findByText("DevSecOps Storefront")).toBeInTheDocument();
  });
});
