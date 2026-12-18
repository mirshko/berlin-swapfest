# disco.json shapes

Sits at the root of the repo next to the Dockerfile. Full reference: https://disco.cloud/docs/disco-json/

## A backend (anything with a Dockerfile that listens on a port)

```json
{ "version": "1.0", "services": { "web": { "port": 8000 } } }
```

`web` is the reserved name: the only service that receives public HTTP traffic. `port` is what the app listens on inside the container, bind to 0.0.0.0.

## With a volume (SQLite, uploads)

```json
{
  "version": "1.0",
  "services": {
    "web": {
      "port": 8000,
      "volumes": [{ "name": "data", "destinationPath": "/data" }]
    }
  }
}
```

Containers are ephemeral, anything not in a volume is gone at the next deploy.

## A worker sharing the image and the volume

```json
{
  "version": "1.0",
  "services": {
    "web": {
      "port": 8000,
      "volumes": [{ "name": "data", "destinationPath": "/data" }]
    },
    "worker": {
      "command": "python worker.py",
      "volumes": [{ "name": "data", "destinationPath": "/data" }]
    }
  }
}
```

## A cron job

```json
{
  "version": "1.0",
  "services": {
    "web": { "port": 8000 },
    "cleanup": {
      "type": "cron",
      "schedule": "0 4 * * *",
      "command": "python cleanup.py"
    }
  }
}
```

## Migrations before the new version goes live

```json
{
  "version": "1.0",
  "services": {
    "web": {
      "port": 8000,
      "volumes": [{ "name": "db", "destinationPath": "/data" }]
    },
    "hook:deploy:start:before": {
      "type": "command",
      "command": "python manage.py migrate",
      "volumes": [{ "name": "db", "destinationPath": "/data" }]
    }
  }
}
```

A failing hook aborts the deploy, the old version keeps running.

## A static site, no build step (files in `public/`)

```json
{
  "version": "1.0",
  "services": { "web": { "type": "static", "publicPath": "public" } }
}
```

No Dockerfile needed.

## A static site generator (Astro, Vite, Next export, Jekyll...)

```json
{
  "version": "1.0",
  "services": { "web": { "type": "generator", "publicPath": "dist" } }
}
```

The Dockerfile builds the site, Disco runs it, serves `publicPath` from inside the container.

## A prebuilt image, no Dockerfile

```json
{
  "version": "1.0",
  "services": {
    "web": {
      "image": "getmeili/meilisearch:v1.13",
      "port": 7700,
      "volumes": [{ "name": "meili_data", "destinationPath": "/meili_data" }]
    }
  }
}
```

## Health check for zero-downtime deploys

```json
{
  "version": "1.0",
  "services": {
    "web": {
      "port": 8080,
      "health": { "command": "curl -f http://localhost:8080/health || exit 1" }
    }
  }
}
```

Without it Disco waits for the port to accept connections.

## Monorepo, several Dockerfiles

```json
{
  "version": "1.0",
  "services": {
    "web": { "port": 8000, "image": "backend" },
    "worker": { "command": "node worker.js", "image": "worker" }
  },
  "images": {
    "backend": { "dockerfile": "api/Dockerfile", "context": "api" },
    "worker": { "dockerfile": "worker/Dockerfile", "context": "worker" }
  }
}
```

## A raw TCP/UDP port (game server, websocket)

```json
{
  "version": "1.0",
  "services": {
    "web": { "port": 3000 },
    "ws": {
      "command": "npx y-websocket",
      "publishedPorts": [
        { "publishedAs": 1234, "fromContainerPort": 1234, "protocol": "tcp" }
      ]
    }
  }
}
```

## Service fields

| field            | meaning                                                                     |
| ---------------- | --------------------------------------------------------------------------- |
| `type`           | `container` (default), `static`, `generator`, `cron`, `command`             |
| `port`           | Port the container listens on, required for `web`                           |
| `image`          | A registry image, or a key of `images`; omitted = build the root Dockerfile |
| `command`        | Overrides the image's CMD                                                   |
| `volumes`        | `[{name, destinationPath}]`, same name = same data across services          |
| `schedule`       | Cron expression, `type: cron` only                                          |
| `health`         | `{command}`                                                                 |
| `publicPath`     | Folder to serve, `static` and `generator` only                              |
| `publishedPorts` | `[{publishedAs, fromContainerPort, protocol}]`                              |
