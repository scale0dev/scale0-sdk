# scale0-sdk

Official TypeScript and Python SDKs for `scale0`—programmatic deployments, ephemeral AI agent sandboxes, log streaming, and environment management.

> **Early preview.** The packages are stubs and are not published yet; the example below shows the
> planned API. Docs: [docs.scale0.dev](https://docs.scale0.dev) · [scale0.dev](https://scale0.dev)

## Packages

* `packages/typescript` (`@scale0/sdk`) — TypeScript / Node / Bun SDK
* `packages/python` (`scale0`) — Python async/sync SDK for AI & ML workflows

## Example (Target API)

```ts
import { Scale0 } from "@scale0/sdk";

const client = new Scale0({ apiKey: process.env.SCALE0_API_KEY });
const sandbox = await client.sandboxes.run({
  image: "python:3.12-slim",
  command: ["python", "script.py"],
  ttlSeconds: 300,
});
```

## License

MIT
