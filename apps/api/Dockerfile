# Build from the repository root: docker build -f apps/api/Dockerfile .
FROM node:26-trixie-slim AS base
WORKDIR /app
COPY package.json package-lock.json ./
COPY apps/api/package.json apps/api/
# npm ci checks every workspace of the lock file.
COPY apps/web/package.json apps/web/

FROM base AS build
RUN npm ci --ignore-scripts --workspace @kafalati/api
COPY apps/api apps/api
RUN npm run build --workspace @kafalati/api

FROM base AS runtime
ENV NODE_ENV=production
# argon2 ships prebuilt binaries, so no install scripts are needed.
RUN npm ci --ignore-scripts --omit=dev --workspace @kafalati/api && npm cache clean --force
COPY --from=build /app/apps/api/dist apps/api/dist
USER node
WORKDIR /app/apps/api
EXPOSE 4000
HEALTHCHECK --interval=10s --timeout=3s --start-period=15s \
  CMD ["node", "-e", "fetch(`http://127.0.0.1:${process.env.PORT ?? 4000}/health`).then((r) => process.exit(r.ok ? 0 : 1), () => process.exit(1))"]
CMD ["node", "dist/server.js"]
