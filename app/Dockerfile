# ============================================================
# Multi-stage Docker build
# Stage 1: Install dependencies
# Stage 2: Copy only what's needed (smaller final image)
# ============================================================

# --- Stage 1: Build ---
FROM node:20-alpine AS builder

WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production

# --- Stage 2: Production ---
FROM node:20-alpine

# Security: run as non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

# Copy dependencies from builder stage
COPY --from=builder /app/node_modules ./node_modules
COPY server.js ./

# Switch to non-root user
USER appuser

# Expose the port the app runs on
EXPOSE 3000

# Health check (Docker-level, K8s has its own)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:3000/health || exit 1

# Start the application
CMD ["node", "server.js"]
