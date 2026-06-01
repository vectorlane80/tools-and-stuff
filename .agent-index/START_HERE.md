# AI Start Here

Read this file first, then jump to the smallest relevant map. Avoid broad repo scans until these maps fail to answer the routing question.

## Fast Routing

| Task | Read first | Then read |
|---|---|---|
| Backend endpoint/API work | `routes.md` | `feature-map.md`, matching controller/service files |
| Frontend route/page work | `pages.md` | `components.md`, `feature-map.md`, matching page component |
| Frontend service/API mismatch | `api-client-map.md` | Matching backend controller/service from the map |
| Database/entity/migration work | `schema.md` | Entity file, latest matching migrations |
| Localization/UI text work | `i18n-map.md` | RESX files and page/component hot spots |
| Config/deployment work | `env-config.md` | Pipeline, deployment, Docker, package, and env files |
| Test planning | `test-map.md` | Direct or nearby spec/test files |
| Large-file edits | `large-files.md` | Jump to listed landmarks before reading entire file |

## Generated Inventory

- Backend routes: 0
- Frontend routes: 0
- Entities: 0
- Components: 0
- Feature groups: 0
- Frontend HTTP calls: 0
- Large files: 0
- Env/config variables: 0

## Detected Adapters

- angular: not detected
- api-client: detected
- dotnet: not detected
- env: detected
- exports: detected
- large-files: detected
- nestjs: not detected
- resx: not detected
- sql: not detected
- tests: detected
- typeorm: not detected
