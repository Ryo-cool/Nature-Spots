# 機能・変更仕様テンプレート

> 新機能追加・仕様変更・API変更を行う前に、曖昧さや矛盾を洗い出すための軽量テンプレートです。
> 根拠のない推測は書かず、未確定事項は `Unknowns` に明示してください。

## 1. Goal（目的）
- 何を解決するか / ユーザー価値は何か

## 2. Actors（対象アクター）
- 未認証ユーザー / 認証済みユーザー / リソース所有者 / 管理者 など

## 3. Preconditions / Postconditions（事前条件・事後条件）
- **Preconditions**: 実行前に満たすべき状態・認証・データ条件
- **Postconditions**: 実行後に成立すべきDB状態・レスポンス・UI状態

## 4. Business Rules & Invariants（業務ルール・不変条件）
- 関連するドメインルールID（例: `SPOT-R01`, `SPOT-R06`）
- 新規または変更となるルール（理由・適用範囲を含む）

## 5. Interface / API Contract（契約変更がある場合）
- エンドポイント / リクエストパラメータ / レスポンスJSON / HTTPステータス / エラー形式
- Frontend 型定義（`front/types/api/*`）との対応

## 6. Acceptance Criteria（受入条件）
- [ ] 正常系条件
- [ ] 異常系・境界条件（401 / 403 / 404 / 422 等）
- [ ] 多言語対応（`ja.json` / `en.json`）

## 7. Edge Cases & Error Handling（エッジケース・エラー処理）
- 競合状態、空データ、不正入力、上限超過、ネットワーク失敗時の振る舞い

## 8. Non-goals（今回やらないこと）
- スコープ外を明示

## 9. Impact Scope（影響範囲）
- Backend: Model / Policy / Controller / Serializer / Service / Migration / Spec
- Frontend: Types / Store / Composable / Component / Page / Locales / Test
- Docs: `docs/domain/*`, `docs/specs/*`

## 10. Verification Plan（検証計画）
- 実行するテスト・静的解析コマンド（例: `bundle exec rspec ...`, `yarn check:ox`, `yarn test:unit --run`）

## 11. Unknowns / Open Questions（未確定事項・人間確認待ち）
- 仕様上の曖昧点・既存コードとの矛盾点（AI単独で確定しない）
