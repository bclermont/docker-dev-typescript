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

# Install pnpm and setup global bin directory
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable && \
    corepack prepare pnpm@latest --activate && \
    pnpm config set global-bin-dir /usr/local/bin

# Install TypeScript and typescript-language-server globally
RUN pnpm add -g typescript@${TSSERVER_VERSION} typescript-language-server

# Copy mcp-language-server binary from the previous stage
COPY --from=mcp-server /usr/local/bin/mcp-language-server /usr/local/bin/mcp-language-server

# Set the entrypoint to run mcp-language-server with typescript-language-server
# The default command runs in HTTP mode on port 81
# Args after '--' are passed to typescript-language-server
CMD ["/usr/local/bin/mcp-language-server", "--lsp", "typescript-language-server", "--http", "--port", "81", "--", "--stdio"]
