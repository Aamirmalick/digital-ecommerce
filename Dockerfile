FROM node:18-alpine AS runner

WORKDIR /app

# Install only production deps
COPY package*.json yarn.lock* ./
RUN yarn install --production --frozen-lockfile

# Copy build artifacts
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/public ./public

ENV NODE_ENV=production \
    PAYLOAD_CONFIG_PATH=dist/payload.config.js \
    PORT=3000

EXPOSE 3000
USER 1001

CMD ["node", "dist/server.js"]
