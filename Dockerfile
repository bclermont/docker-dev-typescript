# syntax=docker/dockerfile:1

# Build arguments for versions
ARG TSSERVER_VERSION=latest
ARG MCP_LANGUAGE_SERVER_VERSION=1.0.0

# Copy the mcp-language-server binary from the prebuilt image
FROM transformia/mcp-language-server:${MCP_LANGUAGE_SERVER_VERSION} AS mcp-server

# Main development image
FROM node:22-alpine

# Re-declare ARG after FROM to make it available in this stage
ARG TSSERVER_VERSION

# Install pnpm globally
RUN corepack enable && corepack prepare pnpm@latest --activate

# Install TypeScript and typescript-language-server globally
RUN pnpm add -g typescript@${TSSERVER_VERSION} typescript-language-server

# Copy mcp-language-server binary from the previous stage
COPY --from=mcp-server /usr/local/bin/mcp-language-server /usr/local/bin/mcp-language-server

# Set the entrypoint to run mcp-language-server with typescript-language-server
ENTRYPOINT ["/usr/local/bin/mcp-language-server", "--lsp", "typescript-language-server", "--lsp-args", "--stdio", "--http", "--port", "81"]
