# ============================
# Stage 1: Builder
# ============================
FROM node:18-alpine AS builder

WORKDIR /app

# Install system deps for sharp, node-gyp, etc.
RUN apk add --no-cache python3 make g++

# Copy package files
COPY package*.json yarn.lock* ./

# Install dependencies (dev included)
RUN yarn install --frozen-lockfile

# Copy source
COPY . .

# Build Payload + Next.js + TypeScript
RUN yarn build

# ============================
# Stage 2: Runner
# ============================
FROM node:18-alpine AS runner

WORKDIR /app

# Install only production deps
COPY package*.json yarn.lock* ./
RUN yarn install --production --frozen-lockfile

# Copy build artifacts from builder
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/public ./public

# Environment
ENV NODE_ENV=production \
    PAYLOAD_CONFIG_PATH=dist/payload.config.js \
    PORT=3000

EXPOSE 3000
USER 1001

CMD ["node", "dist/server.js"]
