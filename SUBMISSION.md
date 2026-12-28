# PythonSta — App Store 申請手順

状態: UI/UX 品質向上と申請メタデータ整備まで完了。**この Linux 環境では Xcode ビルドをしていません。** Mac で最終確認してください。

ブランチ: `cursor/app-store-quality-up-5abf`  
メタデータ: `AppStore_Metadata.md`

## このブランチで入れたこと

- 本番アプリアイコン（1024×1024 RGB、アルファなし）
- デプロイターゲットを iOS 17.0 に変更
- コードブロックのシンタックスハイライトとコントラスト改善
- 今日の目標・連続学習・コース進捗のリング表示
- クイズの触覚フィードバック、セッション進捗バー、正誤アニメーション
- 空状態・全レッスン完了状態の整理
- iPhone / iPad で読みやすい最大幅
- 動かないボタン、仮ログイン、偽ランキング、近日公開 IAP、プレースホルダー画像の削除
- 学習進捗の UserDefaults 保存と iCloud Key-Value 同期
- サポート / プライバシーポリシーを公開中の GiveTex URL へ接続
- 商標表記（Python Software Foundation 非提携）

## Xcode でのビルド手順

1. Mac でリポジトリを取得し、このブランチをチェックアウトする。
   ```bash
   git fetch origin
   git checkout cursor/app-store-quality-up-5abf
   open pythonsta.xcodeproj
   ```
2. Signing & Capabilities で Team を確認する。
3. **iCloud** Capability を追加し、**Key-Value Storage のみ** をオンにする（CloudKit は不要）。
   - Entitlements ファイル `pythonsta.entitlements` はリポジトリに含めてある。
   - シミュレーターでは iCloud KVS は動かない。同期確認は同一 Apple ID の実機で行う。
4. 実機またはシミュレータで起動し、次を確認する。
   - オンボーディング → ホーム → レッスン → 結果 → 次のレッスン
   - Course 0 と Course 1 の両方がホームに出ること
   - 復習・ブックマーク・ジェムでのハート回復
   - 設定の表示名、1日の目標、サポート、プライバシーポリシー
   - 画面に `[Pyro Mascot]` などの仮ラベルが残っていないこと
   - iPad で本文が横に伸びすぎないこと
5. Product > Archive → Distribute App
   - Version 1.0 / Build 1
   - Bundle ID `com.fumiakiMogi777.pythonsta`
   - 暗号化: 標準の非免除暗号化なし（`ITSAppUsesNonExemptEncryption = NO`）

## 本人作業として残っているもの

- Apple Developer で App ID に iCloud Key-Value Storage を有効化
- プライバシーポリシーページへ、iCloud 同期の一文を追記（現行ページは端末内保存のみ記載）
- App Store Connect 登録、スクリーンショット（iPhone / iPad）
- `AppStore_Metadata.md` の文言を Connect に転記
- App のプライバシー: データ収集なし
- 必要なら輸出コンプライアンス質問への回答（非免除暗号化なし）

## 審査メモの要点

- ログイン不要
- 広告なし、リアルマネー課金なし
- ジェムショップは学習で得たジェムによるハート回復のみ
- サポート: https://www.givetex.org/apps/pythonsta/support/
- プライバシー: https://www.givetex.org/apps/pythonsta/privacy/
