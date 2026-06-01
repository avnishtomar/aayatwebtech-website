# =========================
# Base Image
# =========================
FROM node:20-alpine AS base

WORKDIR /app

# Copy only package files first (for caching)
COPY package*.json ./

# =========================
# Install dependencies
# =========================
FROM base AS deps

RUN npm ci

# =========================
# Build stage
# =========================
FROM base AS builder

COPY . .

COPY --from=deps /app/node_modules ./node_modules

# Build Next.js app
RUN npm run build

# =========================
# Production runtime image
# =========================
FROM node:20-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production

# Install only production dependencies
COPY package*.json ./
RUN npm ci --only=production

# Copy built app
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/next.config.* ./

# Optional: if you use env files
# COPY .env .env

EXPOSE 3000

# Start Next.js server
CMD ["npm", "start"]