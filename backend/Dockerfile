# Stage 1: Build
FROM node:20-alpine AS builder

WORKDIR /app

# Copy dependency definitions
COPY package*.json ./
# Install all dependencies (including devDependencies like typescript)
RUN npm ci

# Copy source code and config
COPY tsconfig.json ./
COPY src ./src

# Build the application (runs "tsc")
RUN npm run build

# Stage 2: Production Runtime
FROM node:20-alpine

WORKDIR /app

# Install only production dependencies
COPY package*.json ./
RUN npm ci --only=production

# Copy built artifacts from builder stage
COPY --from=builder /app/dist ./dist

# Create a non-root user for security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

# Expose internal port
EXPOSE 3847

# Start the application
CMD ["node", "dist/index.js"]