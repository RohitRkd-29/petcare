# ---- build the React client ----
FROM node:22-alpine AS client
WORKDIR /app/client
COPY client/package*.json ./
RUN npm install
COPY client/ ./
RUN npm run build

# ---- runtime image ----
FROM node:22-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY server/package*.json ./server/
RUN npm install --omit=dev --prefix server
COPY server/ ./server/
COPY config/ ./config/
COPY --from=client /app/client/dist ./client/dist
RUN mkdir -p /app/uploads
EXPOSE 5000
CMD ["node", "server/src/index.js"]
