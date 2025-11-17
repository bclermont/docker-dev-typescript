# docker-dev-typescript

Development container for TypeScript/JavaScript with mcp-language-server and typescript-language-server integrated.

## Overview

This Docker image provides a complete TypeScript/JavaScript development environment with:
- **node:22-alpine** base image (Node.js 22 LTS)
- **typescript-language-server** for TypeScript/JavaScript code intelligence
- **TypeScript** compiler and tooling
- **pnpm** for fast, efficient package management
- **mcp-language-server** to expose typescript-language-server via MCP (Model Context Protocol) over HTTP

The container runs mcp-language-server on port 81, making typescript-language-server capabilities available to MCP clients (like Claude Code) over HTTP.

## Build Arguments

The Dockerfile accepts two build arguments to control versions:

- `TSSERVER_VERSION`: Version of TypeScript to install (default: `latest`)
- `MCP_LANGUAGE_SERVER_VERSION`: Version of the mcp-language-server Docker image to use (default: `1.0.0`)

## Building the Image

### Using Kaniko (inside Kubernetes cluster)

Build using the Kaniko sidecar from within the claude-code pod:

```bash
# Get the pod name
POD=$(kubectl get pod -n claude -l app=claude-code -o jsonpath='{.items[0].metadata.name}')

# Build with default versions (TypeScript latest, mcp-language-server 1.0.0)
kubectl exec -n claude $POD -c kaniko -- /kaniko/executor \
  --context=/workspace/sandbox/docker-dev-typescript \
  --dockerfile=/workspace/sandbox/docker-dev-typescript/Dockerfile \
  --destination=transformia/dev-typescript:latest-1.0.0 \
  --cache=true

# Build with specific TypeScript version
kubectl exec -n claude $POD -c kaniko -- /kaniko/executor \
  --context=/workspace/sandbox/docker-dev-typescript \
  --dockerfile=/workspace/sandbox/docker-dev-typescript/Dockerfile \
  --destination=transformia/dev-typescript:5.7.2-1.0.0 \
  --build-arg=TSSERVER_VERSION=5.7.2 \
  --build-arg=MCP_LANGUAGE_SERVER_VERSION=1.0.0 \
  --cache=true
```

### Using Docker (local build)

```bash
# Build with default versions
docker build \
  -t transformia/dev-typescript:latest-1.0.0 \
  /workspace/sandbox/docker-dev-typescript

# Build with specific TypeScript version
docker build \
  --build-arg TSSERVER_VERSION=5.7.2 \
  --build-arg MCP_LANGUAGE_SERVER_VERSION=1.0.0 \
  -t transformia/dev-typescript:5.7.2-1.0.0 \
  /workspace/sandbox/docker-dev-typescript
```

## Image Tagging Convention

Images follow the naming pattern: `transformia/dev-typescript:$TSSERVER_VERSION-$MCP_LANGUAGE_SERVER_VERSION`

Examples:
- `transformia/dev-typescript:latest-1.0.0` (TypeScript latest, mcp-language-server 1.0.0)
- `transformia/dev-typescript:5.7.2-1.0.0` (TypeScript 5.7.2, mcp-language-server 1.0.0)

## Running the Container

### Standalone

```bash
docker run -d \
  -p 81:81 \
  -v /path/to/workspace:/workspace \
  transformia/dev-typescript:latest-1.0.0 \
  --workspace /workspace
```

### In Kubernetes

Deploy as a development pod with the workspace mounted:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: typescript-dev
  namespace: claude
spec:
  containers:
  - name: dev-typescript
    image: transformia/dev-typescript:latest-1.0.0
    command: ["/usr/local/bin/mcp-language-server"]
    args:
      - "--workspace"
      - "/workspace"
      - "--lsp"
      - "typescript-language-server"
      - "--lsp-args"
      - "--stdio"
      - "--http"
      - "--port"
      - "81"
    ports:
    - containerPort: 81
      name: mcp-http
      protocol: TCP
    volumeMounts:
    - name: workspace
      mountPath: /workspace
    securityContext:
      runAsNonRoot: true
      runAsUser: 1000
      readOnlyRootFilesystem: true
  volumes:
  - name: workspace
    persistentVolumeClaim:
      claimName: claude-workspace-pvc
```

## MCP Integration

To connect Claude Code to this MCP server, add to `~/.claude.json`:

```json
{
  "mcpServers": {
    "typescript-dev": {
      "url": "http://typescript-dev.claude.svc.cluster.local:81/mcp"
    }
  }
}
```

## Available Tools (via MCP)

When connected via MCP, the following typescript-language-server capabilities are exposed:

- `definition`: Get source code definition of symbols
- `content`: Get source code at specific locations
- `references`: Find all references to a symbol
- `diagnostics`: Get warnings and errors for files
- `hover`: Display documentation and type information
- `rename_symbol`: Rename symbols across the project
- `edit_file`: Make text edits based on line numbers
- `callers`: Show all call sites for a function
- `callees`: Show all functions called by a function

## Architecture

```
┌─────────────────────────────────────┐
│ transformia/dev-typescript:$VERSION │
│                                     │
│  ┌───────────────────────────────┐ │
│  │   mcp-language-server (HTTP)  │ │
│  │   Port: 81                    │ │
│  └──────────┬────────────────────┘ │
│             │                       │
│             ↓                       │
│  ┌───────────────────────────────┐ │
│  │ typescript-language-server    │ │
│  │ (stdio)                       │ │
│  │ TypeScript/JavaScript LSP     │ │
│  └───────────────────────────────┘ │
│                                     │
│  Base: node:22-alpine              │
└─────────────────────────────────────┘
```

## Supported Languages

This container provides language intelligence for:
- **TypeScript** (.ts, .tsx)
- **JavaScript** (.js, .jsx)
- **JSX/TSX** (React components)
- **JSON** (with schema validation when configured)

## Package Management

The image includes **pnpm** (activated via corepack), which offers:
- Fast installation times
- Efficient disk space usage
- Strict dependency resolution
- Full npm/yarn compatibility

You can also use npm or yarn if preferred - they're included in the Node.js base image.

## Version History

- `latest-1.0.0`: Initial release with TypeScript latest and mcp-language-server 1.0.0

## License

This project inherits licenses from its components:
- Node.js: MIT
- TypeScript: Apache-2.0
- typescript-language-server: Apache-2.0
- pnpm: MIT
- mcp-language-server: BSD-style (see upstream repository)
