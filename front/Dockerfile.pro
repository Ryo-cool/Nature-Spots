FROM node:22-alpine AS builder

ENV HOME="/app" \
    LANG=C.UTF-8 \
    TZ=Asia/Tokyo \
    NITRO_PRESET=node-server

WORKDIR ${HOME}

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

COPY . .
RUN yarn build

FROM node:22-alpine

ENV HOME="/app" \
    LANG=C.UTF-8 \
    TZ=Asia/Tokyo \
    HOST="0.0.0.0" \
    PORT="3000" \
    NODE_ENV="production"

WORKDIR ${HOME}

COPY --from=builder --chown=node:node ${HOME}/.output ${HOME}/.output

USER node

EXPOSE 3000

CMD ["node", ".output/server/index.mjs"]