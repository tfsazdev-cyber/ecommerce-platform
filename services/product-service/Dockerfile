
# Stage 1: Install production dependencies
FROM node:22-trixie-slim AS dependencies

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci --omit=dev


# Stage 2: Production runtime
FROM node:22-trixie-slim AS runtime

ENV NODE_ENV=production
ENV PORT=3000

WORKDIR /app

# Apply verified Debian security update
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      libzstd1=1.5.7+dfsg-1+deb13u1 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=dependencies --chown=node:node /app/node_modules ./node_modules

COPY --chown=node:node src ./src

# Remove npm and corepack from runtime
RUN rm -rf /usr/local/lib/node_modules/npm \
    /usr/local/lib/node_modules/corepack \
    /usr/local/bin/npm \
    /usr/local/bin/npx \
    /usr/local/bin/corepack

USER node

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:3000/health').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"

CMD ["node", "src/server.js"]
