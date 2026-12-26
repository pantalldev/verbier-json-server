FROM node:22-slim
ARG VERSION
WORKDIR /app
COPY versions/$VERSION/ ./
RUN npm ci --ignore-scripts --no-audit --no-fund
COPY verbier.json ./
COPY requests.json ./verbier/recording.json
COPY --chown=node:node db.json /data/db.json
RUN chown node:node /data
USER node
EXPOSE 3000
CMD ["node", "node_modules/json-server/bin/index.js", "/data/db.json", "--host", "0.0.0.0", "--port", "3000", "--quiet"]
