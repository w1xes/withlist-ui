# WishList UI

Vue 3, TypeScript, Vite, Tailwind, Vue Router і Pinia. Інтерфейс звертається до API з репозиторію `withlist-api`. API запускається окремо і має дозволяти адресу цього інтерфейсу у змінній `ALLOWED_ORIGINS` (точний збіг, без `/` у кінці).

## Вимоги

Node 24.22.1 (файл [.nvmrc](.nvmrc)). Ту саму версію використовують `Dockerfile` і `Dockerfile.dev`, а CI має читати її з `.nvmrc`. Версії пакетів зафіксовані в `package-lock.json`.

## Перевірки

```bash
npm ci
npm run lint        # ESLint, flat config у eslint.config.js
npm run typecheck   # vue-tsc -b
npm run build       # перевірка типів і vite build, результат у dist/
```

У ESLint увімкнені правила, що шукають помилки (`flat/essential` для Vue, `recommended` для JavaScript і TypeScript). Правил форматування немає.

## Розробка

```bash
npm ci
npm run dev
```

Або в контейнері:

```bash
cp .env.example .env
docker compose up --build -V
```

Інтерфейс відкривається на [localhost:5173](http://localhost:5173). Адресу API для сервера розробки задає `VITE_API_BASE`, порт на хості для `docker compose` задає `UI_PORT`. Прапорець `-V` оновлює `node_modules` у контейнері після зміни залежностей.

## Образ

```bash
docker build --build-arg GIT_SHA="$(git rev-parse HEAD)" -t withlist-ui:local .
docker run --rm -p 8090:8090 -e PORT=8090 -e API_BASE=http://localhost:8000 withlist-ui:local
```

Відкрийте [localhost:8090](http://localhost:8090). Щоб запити до API проходили, його `ALLOWED_ORIGINS` має містити `http://localhost:8090`.

Етап `build` виконує `npm ci` і `npm run build`. У фінальному образі є лише nginx, каталог `dist/`, шаблон конфігурації та скрипт перевірки змінних. Node, `node_modules` і вихідного коду там немає.

### Налаштування під час запуску

Один образ працює в усіх середовищах. Адреса API не передається під час збирання.

| Змінна | Типове значення | Призначення |
|---|---|---|
| `PORT` | `80` | Порт, на якому слухає nginx (`0.0.0.0`) |
| `API_BASE` | `http://localhost:8000` | Адреса API, яку відкриває браузер користувача |
| `GIT_SHA` | `unknown` | Задається під час збирання (`--build-arg`), не під час запуску |

Під час запуску стандартний entrypoint образу nginx підставляє `PORT`, `API_BASE` і `GIT_SHA` у [nginx/templates/default.conf.template](nginx/templates/default.conf.template). Змінні самого nginx (`$uri`) не змінюються, бо `NGINX_ENVSUBST_FILTER` обмежує підстановку цими трьома іменами.

Перед підстановкою [15-check-runtime-config.sh](nginx/entrypoint.d/15-check-runtime-config.sh) перевіряє значення. Контейнер не запускається, якщо `PORT` не число, `API_BASE` не починається з `http://` чи `https://` або містить інші символи, крім латинських літер, цифр і `. _ ~ : / -`. Тому адреси з параметрами запиту чи IPv6 у квадратних дужках не приймаються.

`API_BASE` треба задати в кожному середовищі. Без нього інтерфейс звертатиметься до `http://localhost:8000` на машині користувача.

Для staging і production це означає два сервіси з того самого образу, які відрізняються лише змінними середовища: у кожного своя `API_BASE`, а `PORT` має збігатися з портом, якого очікує платформа. Адресу кожного інтерфейсу треба додати в `ALLOWED_ORIGINS` API того самого середовища. Для перевірки стану сервісу підходить `/version`.

### Маршрути nginx

| Шлях | Відповідь |
|---|---|
| `/config.js` | `window.APP_CONFIG = {apiBase: "<API_BASE>"};`, без кешування |
| `/version` | `{"sha":"<GIT_SHA>"}`, без кешування |
| `/assets/...` | Файли Vite з хешем в імені, кеш на рік; відсутній файл дає 404 |
| будь-який інший | Файл із `dist/`, а якщо такого немає, то `index.html` (`no-cache`) |

Останнє правило потрібне для history mode: перезавантаження сторінки `/wishlists/5` не дає 404.

`index.html` завантажує `/config.js` до коду застосунку. [src/api.ts](src/api.ts) бере адресу з `window.APP_CONFIG.apiBase`, далі з `VITE_API_BASE`, далі `http://localhost:8000`. Файл [public/config.js](public/config.js) адреси не задає і потрібен лише серверу розробки та `vite preview`.
