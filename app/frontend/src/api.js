const isViteLocalDev =
  typeof window !== "undefined" &&
  window.location.hostname === "localhost" &&
  window.location.port === "3000";

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || (isViteLocalDev ? "http://localhost:8080" : "");

export async function fetchProducts() {
  const response = await fetch(`${API_BASE_URL}/api/v1/products`);
  if (!response.ok) {
    throw new Error(`Product API failed with status ${response.status}`);
  }
  return response.json();
}

export async function fetchHealth() {
  const response = await fetch(`${API_BASE_URL}/api/v1/health`);
  if (!response.ok) {
    throw new Error(`Health API failed with status ${response.status}`);
  }
  return response.json();
}
