ARG NODE_VERSION=latest

FROM node:${NODE_VERSION}-alpine

RUN apk update && apk add --no-cache \
    openjdk25-jdk \
    bash \
    tzdata \
    nano

RUN npm install -g firebase-tools

RUN apk update && apk add --no-cache \
    python3 make build-base

RUN npm install -g node-gyp

WORKDIR /firebase

RUN mkdir -p /home/node/.config && chown node:node /home/node/.config
RUN mkdir -p /home/node/.cache && chown node:node /home/node/.cache

USER node

ENV PS1='\u@\h:\w\$\040'
