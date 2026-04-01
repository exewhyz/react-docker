FROM node:22-alpine3.22 AS base

# Stage 1: Build React App
FROM base AS builder

WORKDIR /home/build

COPY package*.json .

RUN npm install

COPY . .

RUN npm run build

# Stage 2: Runner
FROM base AS runner

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /home/app

COPY --from=builder /home/build/package*.json .

RUN npm install

COPY --from=builder /home/build/dist ./dist

RUN chown -R appuser:appgroup /home/app

USER appuser

EXPOSE 4173

CMD [ "npm", "run", "preview","--", "--host", "0.0.0.0" ]