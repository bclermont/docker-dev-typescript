# docker-dev-typescript

Development container for TypeScript/JavaScript with integrated language server support via MCP.

## Quick Start

```bash
docker pull transformia/dev-typescript:latest-1.0.0

docker run -d \
  -p 81:81 \
  -v $(pwd):/workspace \
  transformia/dev-typescript:latest-1.0.0 \
  --workspace /workspace
```

## What's Inside

- **node:22-alpine** - Node.js 22 LTS runtime
- **typescript-language-server** - TypeScript/JavaScript language server
- **TypeScript** - TypeScript compiler and tooling
- **pnpm** - Fast, disk space efficient package manager
- **mcp-language-server** - HTTP bridge for typescript-language-server over MCP

## Features

✓ Code completion and intelligence via typescript-language-server
✓ HTTP API on port 81 for MCP clients
✓ Support for TypeScript and JavaScript
✓ Alpine-based for security and size
✓ Fast package management with pnpm

## Documentation

See [CLAUDE.md](CLAUDE.md) for detailed build instructions and usage.

## License

BSD-style (components may have individual licenses)
