ARG NODE_VERSION=node:22.23.5-alpine3.25

FROM $NODE_VERSION AS builder
ARG env
WORKDIR /app
COPY . .
RUN npm ci
RUN npx ng build --configuration=${env} --output-hashing all

FROM $NODE_VERSION
RUN apk upgrade --no-cache
WORKDIR /app
COPY --from=builder /app/dist/qworkingo-website/ .
EXPOSE 4000
CMD ["node", "server/server.mjs"]
