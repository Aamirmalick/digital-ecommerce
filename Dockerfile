# syntax=docker/dockerfile:1.4

# ============================
# Stage 1: Builder
# ============================
FROM node:18-alpine AS builder

WORKDIR /app

# Install build tools once (sharp, node-gyp)
RUN apk add --no-cache python3 make g++

# Copy only package files first (better cache)
COPY package.json yarn.lock* ./

# Use Docker cache mount for Yarn (faster repeated builds)
RUN --mount=type=cache,target=/root/.yarn \
    yarn install --frozen-lockfile

# Copy source after deps are cached
COPY . .

# Build Next.js + Payload
RUN yarn build

# ============================
# Stage 2: Runner
# ============================
FROM node:18-alpine AS runner

WORKDIR /app

# Copy only needed artifacts
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/public ./public
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./ 

ENV NODE_ENV=production \
    PAYLOAD_CONFIG_PATH=dist/payload.config.js \
    PORT=3000

EXPOSE 3000
USER 1001

CMD ["node", "dist/server.js"]
