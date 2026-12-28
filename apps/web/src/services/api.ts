export interface HealthResponse {
  status: string;
  service: string;
  message: string;
  timestamp: string;
}

export async function getApiHealth(
  signal?: AbortSignal
): Promise<HealthResponse> {
  const response = await fetch("/api/health", { signal });

  if (!response.ok) {
    throw new Error(`API request failed: ${response.status}`);
  }

  return response.json();
}