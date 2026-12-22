FROM node:26-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run docs:build

FROM nginx:1.31-alpine@sha256:25a0ee122bb000ec1286aa01f6dd34c8e01fb1a2c730e723398c513093cdc2c8
# The base image lags Alpine's security fixes; the image scan fails on a
# fixable critical, so take the fixes that exist at build time.
#
# This does not move nginx itself: `apk upgrade` leaves the `nginx` package at
# the version the base image ships. A fix in nginx needs a newer digest of the
# tag above (1.30.6 to 1.30.8 on 2026-12-09, for five criticals fixed in
# 1.30.7).
RUN apk upgrade --no-cache
COPY --from=build /app/docs/.vitepress/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
