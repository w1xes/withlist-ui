# Node version: the same as in .nvmrc (CI reads that file) and Dockerfile.dev.
FROM node:24.22.1-alpine3.24 AS build

WORKDIR /app

# Dependencies first: this layer is rebuilt only when package.json or the lockfile changes.
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
# No API address is passed to the build: the container gets it at start (API_BASE).
RUN npm run build


FROM nginx:1.30.8-alpine3.24

# Runtime configuration, so one image serves every environment. The entrypoint of the base image
# runs /docker-entrypoint.d/, fills /etc/nginx/templates/*.template from the environment and then
# execs CMD (nginx in the foreground as PID 1).
ENV PORT=80 \
    API_BASE=http://localhost:8000 \
    NGINX_ENVSUBST_FILTER='^(PORT|API_BASE|GIT_SHA)$'

COPY --chmod=755 nginx/entrypoint.d/15-check-runtime-config.sh /docker-entrypoint.d/
COPY nginx/templates/ /etc/nginx/templates/
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]

# Last, because it changes with every commit and must not invalidate the layers above.
ARG GIT_SHA=unknown
ENV GIT_SHA=$GIT_SHA
