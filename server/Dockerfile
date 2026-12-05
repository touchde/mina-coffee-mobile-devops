# The server as a container image: Node.js and the production dependencies, nothing else.
FROM node:26-slim

WORKDIR /app
ENV NODE_ENV=production

# Dependencies first: this layer is reused until package.json or package-lock.json changes.
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY src ./src

# Run as the image's unprivileged user, not as root.
USER node
EXPOSE 4000
CMD ["node", "src/main.js"]
