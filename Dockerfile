FROM node:22-alpine@sha256:0e1754758c2df4cfa3e68d59e2e1b7374bb7fd9ea6328eaaacf15cc934af8202 AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run docs:build

FROM nginx:1.30-alpine@sha256:8eb04fe3b385090e9aa02961f77398ad09b6bf33ab07f6669a5bb7acce22c0d3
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
