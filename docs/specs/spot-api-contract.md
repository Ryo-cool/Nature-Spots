# Spot API 契約仕様（`/api/v1/spots`）

- **正本コード**:
  - Backend: `back/config/routes.rb`, `back/app/controllers/api/v1/spots_controller.rb`, `back/app/serializers/spot_serializer.rb`
  - Frontend 型定義: `front/types/api/spot.ts`
  - 契約テスト: `back/spec/requests/api/v1/spots_request_spec.rb`

---

## 1. 共通データモデル（JSON）

### `SpotResource` (`SpotSerializer#as_json`)
```json
{
  "id": 1,
  "name": "高尾山",
  "introduction": "自然豊かな山です",
  "photo": { "url": "/uploads/spot/photo/1/test.jpg" },
  "address": "東京都八王子市高尾町",
  "longitude": 139.2437,
  "latitude": 35.6251,
  "prefecture": "東京都",
  "prefecture_id": 13,
  "location": "山",
  "location_id": 2,
  "seasons": [
    { "id": 1, "key": "spring", "name_ja": "春" }
  ],
  "created_at": "2026-01-01T00:00:00.000Z",
  "updated_at": "2026-01-01T00:00:00.000Z"
}
```

### `SpotDetailResource` (`SpotSerializer#with_details`)
`SpotResource` に以下を追加:
- `user`: `UserResource | null`
- `reviews`: `ReviewWithUserResource[]`
- `favorite_users`: `UserResource[]`
- `favorite_user_ids`: `number[]`
- `review_count`: `number`
- `reviews_count`: `number`
- `average_rating`: `number`
- `prefecture_resource`: `ActiveHashResource | null` (`{ id, type: "prefecture", attributes: { name } }`)
- `location_resource`: `ActiveHashResource | null` (`{ id, type: "location", attributes: { name } }`)

### `SpotRankingResource` (`SpotSerializer#with_ranking_data`)
`SpotResource` に以下を追加:
- `review_count`: `number`
- `average_rating`: `number`（レビュー0件時は `0`、それ以外は小数第1位丸め）

---

## 2. エンドポイント一覧

| Method & Path | 認証 / 認可 | クエリ / リクエスト | 成功レスポンス | 主なエラーレスポンス |
|---|---|---|---|---|
| `GET /api/v1/spots` | 不要 | `page` (default `1`), `per_page` (default `20`) | `200`: `{ spots: SpotResource[], prefectures, locations, pagination: { current_page, total_pages, total_count, per_page }, status: "ok" }` | `500` |
| `GET /api/v1/spots/:id` | 不要（認証時は `favuser` を算出） | path `:id` | `200`: `{ spot: SpotDetailResource, review: ReviewWithUserResource[], reviews_count, average_rating, prefecture, location, favuser: number \| null, status: "ok" }` | `404`: `{ error: "Spot not found" }` |
| `GET /api/v1/spots/seasonal` | 不要 | `season` (`spring`\|`summer`\|`autumn`\|`winter`, 省略時は現在月) | `200`: `{ spots: SpotResource[], season: SeasonResource, status: "ok" }`（最大20件、レビュー数降順） | `422`: `{ errors: ["無効な季節が指定されました"], status: "unprocessable_entity" }` |
| `GET /api/v1/spots/ranking` | 不要 | なし | `200`: `{ spots: SpotRankingResource[], status: "ok" }`（上位5件） | `422`: `{ errors: string[], status: "unprocessable_entity" }` |
| `POST /api/v1/spots` | 認証必須 (`SpotPolicy#create?`) | `name`, `introduction`, `location_id`, `photo`, `longitude`, `latitude`, `address`, `prefecture_id`, `season_ids[]` | `201`: `{ spot: SpotResource, status: "created" }` | `401` (header only), `422`: `{ errors: string[], status: "unprocessable_entity" }` |
| `PATCH/PUT /api/v1/spots/:id` | 認証必須 + 所有者のみ (`SpotPolicy#update?`) | 同上（更新項目のみ） | `200`: `{ spot: SpotResource, status: "ok" }` | `401`, `403`: `{ error: string, status: "forbidden" }`, `404`, `422`: `{ errors: string[], status: "unprocessable_entity" }` |
| `DELETE /api/v1/spots/:id` | 認証必須 + 所有者のみ (`SpotPolicy#destroy?`) | path `:id` | `204` (`status: :no_content`) | `401`, `403`: `{ error: string, status: "forbidden" }`, `404` |

---

## 3. 既知の契約上の注意点（意図的互換・未統一事項）

1. **エラーキーの不統一**:
   - バリデーション失敗（422）: `{ errors: string[], status: "unprocessable_entity" }`
   - 404 / 403: `{ error: string }`（403 には `status: "forbidden"` 付与）
   - 401（未認証）: ボディなし（`head :unauthorized`）
2. **`show` レスポンスの重複キー**: 後方互換のため `spot.reviews` とトップレベル `review`、`spot.reviews_count` と `spot.review_count` およびトップレベル `reviews_count` が併存している。
3. **フロントエンド既存ストアとの乖離**: `front/stores/spot.ts` はラップなし `Spot[]` / `Spot` を想定した旧実装のまま残っている（実際の各ページ/コンポーネントは `useApi()` で直接ラップ形式を参照している箇所がある）。ストア改修時は本契約に合わせること。
