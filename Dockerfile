ARG NODE_VERSION=node:24.23.0-alpine3.23

FROM $NODE_VERSION AS builder

ENV CI="true"
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"

RUN corepack enable

WORKDIR /app
COPY ./package.json ./pnpm-lock.yaml ./pnpm-workspace.yaml ./tsconfig.json /app/
COPY ./lib /app/lib

RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile && \
    pnpm build

# runner
FROM $NODE_VERSION
WORKDIR /app
COPY --from=builder /app/build/ /app/
COPY --from=builder /app/node_modules/ /app/node_modules/
EXPOSE 3000
CMD ["node", "./lib/app.js"]
