# Nature-Spots

## 言語設定
- すべてのコミュニケーションは日本語で行う（技術用語は英語可）。

## プロジェクト概要
自然スポットの口コミ・位置情報共有サービス。Rails API (`back/`) と Nuxt 3 SPA (`front/`) の分離構成。

## 技術スタック（正本: `back/Gemfile`, `front/package.json`）

| レイヤー | 技術 | 根拠 |
|---|---|---|
| Frontend | Nuxt 3.21.11 (`ssr: false`), Vue 3.5.x, Node 22, TypeScript 5.9.3 (`strict: true`), Vuetify 3.13.8, Pinia 3.0.4, Vue I18n 11.4.24 | `front/package.json`, `front/nuxt.config.ts` |
| Frontend ツール | oxlint, oxfmt, Prettier, vue-tsc, tsgo, Vitest | `front/package.json` |
| Backend | Ruby `3.3.14` (`>= 3.2.0, < 4.0`), Rails `8.1.4.1`, ActiveHash, CarrierWave, Rack::Attack, JWT (`2.10.3`) | `back/Gemfile`, `back/.ruby-version` |
| Database | dev/test: `sqlite3` / production: `mysql2`（Docker 開発環境は `mysql:8.0`） | `back/Gemfile`, `back/config/database.yml`, `docker-compose.yml` |
| External API | Google Maps JavaScript API, Geocoding API | `front/nuxt.config.ts` |

## 知識・仕様の索引（Progressive Disclosure）

タスクに関係するドキュメントだけを必要なタイミングで参照すること。

- **ドメイン知識（正本）**:
  - Spot ドメイン（概念・業務ルール・不変条件・認可・CQ）: [`docs/domain/spot.md`](docs/domain/spot.md)
- **仕様・API 契約**:
  - Spot API 契約（`/api/v1/spots`）: [`docs/specs/spot-api-contract.md`](docs/specs/spot-api-contract.md)
  - 機能・変更仕様テンプレート: [`docs/specs/TEMPLATE.md`](docs/specs/TEMPLATE.md)
- **詳細ルール・レビュー支援（Claude 拡張）**:
  - ルール: `.claude/rules/`（`coding-style.md`, `security.md`, `i18n-requirements.md`）
  - スキル: `.claude/skills/`（`rails-helper`, `nuxt-helper`, `coding-standards`, `review-output-format`）
  - レビュー用エージェント / コマンド: `.claude/agents/`, `.claude/commands/`（`/review-pr`, `/review-quick`, `/review-security`, `/check-i18n`）
  - 注意: プロジェクトのコード・設定ファイルとドキュメントに矛盾がある場合は**コード・設定ファイルを正本**とし、未確定仕様は推測せず人間へ確認する。

## 必須コマンドリファレンス

### Frontend (`front/`)
```bash
cd front
yarn dev                # 開発サーバー
yarn lint:ox            # oxlint（CIで使用・高速）
yarn lint:ox:fix        # oxlint 自動修正
yarn type-check         # vue-tsc 型チェック（CIで使用）
yarn type-check:fast    # tsgo 型チェック（高速）
yarn format:check       # Prettier チェック（CIで使用）
yarn format             # Prettier 整形
yarn format:ox          # oxfmt 整形（高速）
yarn test:unit --run    # Vitest ユニットテスト（CIで使用）
yarn check:ox           # oxlint + vue-tsc
yarn check:fast         # oxlint + tsgo
yarn build              # 本番ビルド
```

### Backend (`back/`)
```bash
cd back
bundle exec rails s                                 # Rails サーバー
bundle exec rspec                                   # 全テスト実行（SimpleCov 最低40%）
bundle exec rspec spec/requests/api/v1/spots_request_spec.rb
bundle exec brakeman --no-pager                     # セキュリティ静的解析
bundle exec bundle-audit check --update             # 依存関係脆弱性監査
```

### Docker / Makefile（ルート）
```bash
docker compose up       # 全体起動
make frontend-test      # Vitest 実行
make backend-test-local # ローカル RSpec 実行
make ci-test            # CI 相当のローカル検証
```

## リポジトリ構造（入口）

- `front/`: `components/`, `composables/`, `stores/`, `pages/`, `layouts/`, `middleware/`, `plugins/`, `locales/` (`ja.json`, `en.json`), `types/`, `tests/`
- `back/app/`: `controllers/api/v1/`, `models/`, `serializers/`, `services/`, `policies/`, `validators/`, `uploaders/`
- `back/spec/`: `models/`, `requests/api/v1/`, `services/`, `factories/`, `support/`
- `docs/`: `domain/`（業務知識の正本）, `specs/`（API契約・変更仕様）

## 開発の基本原則（MUST）

1. **セキュリティ・認可**: Strong Parameters 必須。更新・削除 API は Policy（例: `SpotPolicy`）で認可チェックし、未認証（401）・権限不足（403）をテストで検証する。
2. **型安全と契約整合**: TypeScript `strict: true`（`any` 禁止）、Composition API (`<script setup lang="ts">`)。API 変更時は `Serializer`・`front/types/api/`・契約仕様・テストを同時に同期する。
3. **ActiveHash の扱い**: `Prefecture`, `Location`, `Season` は ActiveHash であり `includes` 不可。`Spot.in_season`（`joins` 使用）併用時は `preload` を使う。
4. **多言語対応**: UI のハードコード文字列を避け、`front/locales/ja.json` / `en.json` にキーを追加する。
5. **コミット前検証**:
   - Frontend 変更時: `yarn lint:ox && yarn type-check && yarn format:check && yarn test:unit --run`
   - Backend 変更時: `bundle exec rspec && bundle exec brakeman --no-pager`

## CI/CD 概要
- **Frontend CI** (`.github/workflows/frontend-ci.yml`): `yarn lint:ox`, `yarn type-check`, `yarn format:check`, `yarn build`, `yarn test:unit --run`, バンドルサイズ確認。
- **Backend CI** (`.github/workflows/backend-ci.yml`): RSpec, Brakeman, bundler-audit, カバレッジ出力。

## 環境変数（正本: `back/environments/db.env.example`, `front/nuxt.config.ts`）
- Frontend: `GOOGLE_MAPS_API_KEY`, `GUEST_EMAIL`, `GUEST_PASSWORD`, `APP_NAME`
- Backend: `MYSQL_ROOT_PASSWORD`, `MYSQL_USER`, `MYSQL_PASSWORD`, `DB_USERNAME`, `DB_PASSWORD`, `DB_HOST`
