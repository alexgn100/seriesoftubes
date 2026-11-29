# Builds the game the same way the release does (scripts/build.js) and serves
# _site/ with nginx as an unprivileged user on port 8080.
#   docker build -t seriesoftubes .
#   docker run --rm -p 8080:8080 seriesoftubes
FROM node:24-alpine AS build
WORKDIR /src
# Since 5.9 the build minifies the page with esbuild, a dev dependency: installed exactly as locked, no install
# scripts (esbuild's own binary package needs none), in a layer that a change to the code reuses.
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund --ignore-scripts
COPY . .
RUN node scripts/build.js

FROM nginxinc/nginx-unprivileged:stable-alpine
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/_site /usr/share/nginx/html
EXPOSE 8080
