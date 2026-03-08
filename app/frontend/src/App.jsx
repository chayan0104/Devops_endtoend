import { useEffect, useState } from "react";
import { fetchHealth, fetchProducts } from "./api";
import ProductTable from "./components/ProductTable";

export default function App() {
  const [products, setProducts] = useState([]);
  const [health, setHealth] = useState("CHECKING");
  const [error, setError] = useState("");

  useEffect(() => {
    async function loadData() {
      try {
        const [healthData, productData] = await Promise.all([fetchHealth(), fetchProducts()]);
        setHealth(healthData.status);
        setProducts(productData);
      } catch (err) {
        setError(err.message);
      }
    }
    loadData();
  }, []);

  return (
    <main style={{ fontFamily: "Arial, sans-serif", margin: "2rem auto", maxWidth: "900px" }}>
      <h1>DevSecOps Storefront</h1>
      <p>Frontend status: <strong>{health}</strong></p>
      {error ? <p style={{ color: "red" }}>{error}</p> : <ProductTable products={products} />}
    </main>
  );
}
