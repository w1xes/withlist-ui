# Розгортання UI

Повний опис розгортання обох застосунків (середовища, налаштування Render і GitHub, pipeline, rollback) лежить в
одному місці: [DEPLOY.md у withlist-api](https://github.com/w1xes/withlist-api/blob/main/DEPLOY.md).

Коротко про UI (на реальних сервісах ще не виконано):

- один образ `ghcr.io/w1xes/withlist-ui:sha-<повний sha>` для staging і production;
- змінна сервісу Render: `API_BASE` (URL API того ж середовища); `PORT` і `GIT_SHA` не задавати;
- health check: `/version`;
- GitHub environments `staging` і `production`: secret `RENDER_DEPLOY_HOOK_URL`, variable `APP_URL`; repository
  variable `DEPLOY_ENABLED=true`;
- release: `ci.yml` → `release.yml` (staging, smoke test, approval, production); після успішного production job
  `Mark production release` додає тому самому образу тег `released-<повний sha>`;
- відкат: workflow `UI rollback`, лише на коміт, який уже був випущений у production (є `released-<sha>` з тим самим
  digest, що й `sha-<sha>`); після approval перевіряється ще раз, що `sha-<sha>` має цей digest;
- перший release запускайте новим комітом у `main`: «Re-run» запуску, з образу якого створено сервіс, не доводить, що
  deploy hook працює.

Pull request відкривайте всередині свого форку:
`gh pr create -R w1xes/withlist-ui --base main --head lab-06/deploy`. За замовчуванням pull request із форку
спрямовується в батьківський репозиторій `nromanen/wishlist-ui`, тому у веб-інтерфейсі треба змінити base repository.
Спочатку зливається UI, потім API: compose в API за замовчуванням збирає UI з гілки `main` цього форку.

Налаштування образу й маршрутів nginx описані в [README.md](README.md).
