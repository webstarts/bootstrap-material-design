FROM node:22-bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    ca-certificates \
    openjdk-17-jre-headless \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work

RUN npm install -g bower grunt-cli

COPY package.json package-lock.json* ./
# Skip lifecycle scripts and browser downloads for containerized development builds.
RUN npm install --ignore-scripts

COPY . .

EXPOSE 9001
CMD ["sh", "-lc", "bower install --allow-root && grunt serve"]
