import { useEffect, useState } from "react";

import {
  getApiHealth,
  type HealthResponse,
} from "./services/api";

import "./App.css";

function App() {
  const [data, setData] = useState<HealthResponse | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();

    getApiHealth(controller.signal)
      .then(setData)
      .catch((err: Error) => {
        if (!controller.signal.aborted) {
          setError(err.message);
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) {
          setLoading(false);
        }
      });

    return () => controller.abort();
  }, []);

  return (
    <main className="container">
      <h1>ungatekept.</h1>

      <p>Guess the spot. Discover the city.</p>

      {loading && <p>Connecting to backend...</p>}

      {error && (
        <div className="status-error">
          Backend connection failed: {error}
        </div>
      )}

      {data && (
        <div className="status-success">
          <h2>Backend connected!</h2>
          <p>{data.message}</p>
          <p>Service: {data.service}</p>
          <p>Status: {data.status}</p>
        </div>
      )}
    </main>
  );
}

export default App;