ARG NODE_VERSION=node:22.23.5-slim

FROM $NODE_VERSION AS builder

ENV CI="true"
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"

RUN corepack enable && \
  apt update && \
  apt install -y make openssl

WORKDIR /app
COPY . .
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm build

FROM $NODE_VERSION

WORKDIR /app
COPY --from=builder /app/package.json /app/
COPY --from=builder /app/build/ /app/lib
COPY --from=builder /app/node_modules /app/node_modules

EXPOSE 4000
CMD  [ "node", "./lib/app.js" ]
