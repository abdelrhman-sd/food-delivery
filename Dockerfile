# ==========================================
# 1. Base Stage
# ==========================================
FROM node:22-alpine AS base
WORKDIR /app
COPY package*.json ./
COPY prisma ./prisma/
COPY prisma.config.* ./

# ==========================================
# 2. Development Stage
# ==========================================
FROM base AS dev
RUN npm install
COPY . .
RUN npx prisma generate
CMD ["npm", "run", "start:dev"]

# ==========================================
# 3. Build Stage
# ==========================================
FROM base AS build
RUN npm ci
COPY . .
RUN npx prisma generate
RUN npm run build

# ==========================================
# 4. Production Stage
# ==========================================
FROM node:22-alpine AS prod
WORKDIR /app

COPY package*.json ./
COPY prisma ./prisma/
COPY prisma.config.* ./

# Install only production dependencies
RUN npm ci --omit=dev

# Generate the client directly inside production node_modules
RUN npx prisma generate

# Copy the compiled NestJS code
COPY --from=build /app/dist ./dist

# Safe database migration deployment and application startup
CMD ["sh", "-c", "npx prisma migrate deploy && node dist/src/main.js"]

