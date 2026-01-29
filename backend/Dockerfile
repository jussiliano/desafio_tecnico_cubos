FROM node:20-alpine
WORKDIR /app

COPY package*.json ./
RUN npm install --omit=dev

COPY . .

ENV NODE_ENV=production
EXPOSE 3000

# Ideal: o backend ter retry ao conectar no banco.
CMD ["node", "index.js"]
