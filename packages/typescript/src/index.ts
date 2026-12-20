export interface Scale0ClientOptions {
  apiKey: string;
  baseUrl?: string;
}

export class Scale0 {
  private readonly apiKey: string;
  private readonly baseUrl: string;

  constructor(options: Scale0ClientOptions) {
    this.apiKey = options.apiKey;
    this.baseUrl = options.baseUrl ?? "https://api.scale0.dev";
  }

  async health(): Promise<{ status: string; version: string }> {
    const res = await fetch(`${this.baseUrl}/v1/health`, {
      headers: { Authorization: `Bearer ${this.apiKey}` },
    });
    if (!res.ok) throw new Error(`scale0 API error: ${res.status}`);
    return res.json() as Promise<{ status: string; version: string }>;
  }
}
