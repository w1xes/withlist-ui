# WishList UI

Vue 3, TypeScript, Vite. API — у репозиторії [w1xes/withlist-api](https://github.com/w1xes/withlist-api).
Розгортання: [DEPLOY.md](DEPLOY.md).

## Розробка

Node 24.22.1 ([.nvmrc](.nvmrc)).

```bash
npm ci
npm run dev          # http://localhost:5173, адреса API — VITE_API_BASE
npm run lint
npm run typecheck
npm run build
```

## Образ

```bash
docker build -t withlist-ui:local .
docker run --rm -p 8090:8090 -e PORT=8090 -e API_BASE=http://localhost:8000 withlist-ui:local
```

Щоб запити з цієї адреси проходили CORS, у `ALLOWED_ORIGINS` API має бути `http://localhost:8090`.

Один образ для всіх середовищ: під час старту nginx підставляє змінні в
[шаблон](nginx/templates/default.conf.template).

| Змінна | За замовчуванням | Призначення |
|---|---|---|
| `PORT` | `80` | порт nginx |
| `API_BASE` | `http://localhost:8000` | адреса API для браузера; віддається в `/config.js` |

`GET /version` повертає коміт образу; будь-який маршрут застосунку віддає `index.html`.
