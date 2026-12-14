# builder
FROM node:26.13.1-slim as builder
WORKDIR /app
COPY . .
RUN npm ci
RUN npm run build

# server
FROM nginx:1.31.11-alpine-slim as runner
RUN rm -rf /usr/share/nginx/html/*
COPY nginx.conf /etc/nginx/nginx.conf
COPY --from=builder /app/build /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
