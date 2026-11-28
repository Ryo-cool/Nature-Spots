# Spot ドメイン知識（正本）

- **対象コンテキスト**: Spot Catalog & Taxonomy（スポット登録・閲覧・季節検索・認可）
- **ステータス**: Approved (Pilot v1) — 実装・テスト根拠に基づく現行仕様の正本
- **最終確認基準**: `back/app/models/spot.rb`, `back/app/models/season.rb`, `back/app/models/spot_season.rb`, `back/app/policies/spot_policy.rb`, `back/app/controllers/api/v1/spots_controller.rb`

---

## 1. ユビキタス言語と概念定義

| 用語 | 実装シンボル | 定義 | 類似概念との区別 |
|---|---|---|---|
| **Spot（スポット）** | `Spot` (`back/app/models/spot.rb`) | ユーザーが投稿する自然スポット。名称・住所・座標・写真・都道府県・自然カテゴリ・季節を持つ。 | レビュー対象エンティティ。`Review` や `Favorite` の親。 |
| **Location（自然カテゴリ）** | `Location` (`back/app/models/location.rb`, ActiveHash) | 自然スポットの種別マスタ（1:海, 2:山, 3:川, 4:公園, 5:池, 6:湖）。 | **`address` / `latitude` / `longitude`（地理的位置）とは別概念**。ActiveHash であり DB テーブルを持たない。 |
| **Prefecture（都道府県）** | `Prefecture` (`back/app/models/prefecture.rb`, ActiveHash) | 47都道府県マスタ（1:北海道 〜 47:沖縄県）。 | ActiveHash のため `Spot.includes(:prefecture)` は使用不可。 |
| **Season（季節）** | `Season` (`back/app/models/season.rb`, ActiveHash) | おすすめ季節マスタ。`spring`(1: 3-5月), `summer`(2: 6-8月), `autumn`(3: 9-11月), `winter`(4: 12-2月)。 | `SpotSeason` を介した多対多関係。ActiveHash のため `has_many :through` は使わず `Spot#seasons` で解決する。 |
| **SpotSeason** | `SpotSeason` (`back/app/models/spot_season.rb`) | `Spot` と `Season` の中間テーブル。`(spot_id, season_id)` に複合一意制約。 | `Spot#season_ids=` によりバリデーション通過後の `after_save` で差分同期される。 |
| **Owner（所有者）** | `spot.user` (`SpotPolicy#owner?`) | スポットを投稿したユーザー（`spots.user_id`）。 | 更新・削除権限の唯一の基準（現状 `admin` 特例は未定義）。 |

---

## 2. 関係性とライフサイクル

```text
User (1) ──── (0..*) Spot (1) ──── (0..*) Review (counter_cache: reviews_count)
                       │
                       ├── (0..*) Favorite (dependent: :destroy)
                       ├── (0..*) SpotSeason (dependent: :destroy) ──> Season [ActiveHash]
                       ├── (belongs_to_active_hash) Prefecture [ActiveHash]
                       └── (belongs_to_active_hash) Location [ActiveHash]
```

- **削除時のカスケード**: `Spot` を削除すると、紐づく `reviews`, `favorites`, `spot_seasons` はすべて削除される（`dependent: :destroy`）。
- **季節同期の流れ**: `spot.season_ids = [...]` は `@pending_season_ids` に一時保持（空白除去・整数化・重複除去）→ `validate_pending_season_ids` で `Season` ID 検証 → `after_save :sync_spot_seasons` で差分作成/削除。

---

## 3. 業務ルール・不変条件

| ID | 種別 | ルール / 不変条件 | 根拠（コード） | 承認状態 | 検証テスト |
|---|---|---|---|---|---|
| **SPOT-R01** | バリデーション | `name` は必須、2〜100文字、日本語（ひらがな・カタカナ・漢字）・英数字・空白のみ許可（`japanese_text`）。 | `back/app/models/spot.rb:12-14`, `back/app/validators/custom_validators.rb:25-34` | Confirmed | `back/spec/models/spot_spec.rb` |
| **SPOT-R02** | バリデーション | `photo` は必須、5MB以下（`>` で超過拒否）、MIMEタイプは `image/jpeg`, `image/png`, `image/gif` のみ許可。 | `back/app/models/spot.rb:16-18`, `back/app/validators/custom_validators.rb:1-23` | Confirmed | `back/spec/models/spot_spec.rb` |
| **SPOT-R03** | バリデーション | `prefecture_id`, `location_id`, `address`（最大255文字）は必須。`introduction` は任意（最大1000文字）。 | `back/app/models/spot.rb:20-26` | Confirmed | `back/spec/models/spot_spec.rb` |
| **SPOT-R04** | 不変条件 | `season_ids` に `Season` マスタ外の ID が含まれる場合は保存を拒否する（422）。同一 `(spot_id, season_id)` の重複登録は不可。 | `back/app/models/spot.rb:63-71`, `back/app/models/spot_season.rb:6-8` | Confirmed | `back/spec/models/spot_spec.rb`, `back/spec/requests/api/v1/spots_request_spec.rb` |
| **SPOT-R05** | 業務ルール | 季節判定は北半球の気象区分に基づく: 春=3-5月, 夏=6-8月, 秋=9-11月, 冬=12-2月。`GET /api/v1/spots/seasonal` で `season` 未指定時は現在月（`Date.current`）から自動決定する（Spot 作成・更新時に `season_ids` を省略した場合は現在季節を自動登録しない）。 | `back/app/models/season.rb:2-20`, `front/composables/useCurrentSeason.ts` | Confirmed | `back/spec/requests/api/v1/spots_request_spec.rb`, `front/tests/seasonalSpots.spec.ts` |
| **SPOT-R06** | 認可 | 閲覧（`index`, `show`, `ranking`, `seasonal`）は認証不要。作成（`create`）は認証済みユーザーのみ。更新（`update`）・削除（`destroy`）は認証済みかつ所有者（`record.user == user`）のみ。 | `back/app/controllers/api/v1/spots_controller.rb:4,113,131,149`, `back/app/policies/spot_policy.rb:2-18` | Confirmed | `back/spec/requests/api/v1/spots_request_spec.rb` |
| **SPOT-R07** | パフォーマンス制約 | `prefecture` / `location` は ActiveHash のため `includes` 対象にしてはならない。`Spot.in_season`（`joins` 使用）併用時は `includes` ではなく `preload` を使用する。 | `back/app/controllers/api/v1/spots_controller.rb:13,78-80` | Confirmed | `back/spec/requests/api/v1/spots_request_spec.rb` |
| **SPOT-R08** | 集計ルール | ランキング（`/api/v1/spots/ranking`）はレビューが1件以上あるスポットをレビュー件数降順で上位5件返し、1時間キャッシュする。`average_rating` はレビュー0件時に `0`、それ以外は小数第1位丸め。 | `back/app/services/spot_ranking_service.rb:2-29`, `back/app/models/spot.rb:45-48`, `back/app/serializers/spot_serializer.rb:65-68` | Confirmed | `back/spec/services/spot_ranking_service_spec.rb`, `back/spec/requests/api/v1/spots_request_spec.rb` |

---

## 4. Competency Questions（この知識で回答できるべき問い）

1. **CQ-1**: `Spot` の `location_id` と `address` / `latitude` / `longitude` の違いは何か？ ActiveRecord の `includes` に `:location` を含めてよいか？
2. **CQ-2**: 認証済みユーザーが他人の投稿した `Spot` を更新・削除しようとした場合、どのポリシーが評価され何の HTTP ステータスが返るか？
3. **CQ-3**: `season_ids` に存在しない季節 ID（例: `[99]`）を指定して `Spot` を作成・更新した場合、何が起きるか？
4. **CQ-4**: `GET /api/v1/spots/seasonal` で `season` パラメータを省略した場合、および無効な文字列を渡した場合の挙動は何か？
5. **CQ-5**: `Spot` を削除した場合に関連データ（`reviews`, `favorites`, `spot_seasons`）はどうなるか？

---

## 5. 未確定事項・既知の注意点（Unknowns / Caveats）

- **Admin 権限**: `users.admin` カラムは存在するが、`SpotPolicy` は `admin` による他者スポットの編集・削除を許可していない（仕様として維持するか未確定）。
- **Front/Back 季節ロジックの二重管理**: 月→季節の対応表は `back/app/models/season.rb` と `front/composables/useCurrentSeason.ts` の両方に定義されている。変更時は両方同期すること。
