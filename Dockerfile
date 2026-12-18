# Node 26.15.1 (LTS "Lithium") includes the December 2026 security fixes.
# Digest pins the exact multi-arch image: node:26.15.1-bookworm-slim
FROM node:26.15.1-bookworm-slim@sha256:7aca44a7e957ff8170d0ea1fcfdc4c5828cd31927abd829007d4e5b668ad207e

# Corepack was removed from Node 25+, so install the exact pnpm version directly.
RUN npm install -g pnpm@12.30.1

WORKDIR /code
RUN install -d -o node -g node /code

COPY --chown=node:node package.json pnpm-lock.yaml pnpm-workspace.yaml ./

USER node
RUN pnpm install --frozen-lockfile

COPY --chown=node:node . .
RUN pnpm run build
