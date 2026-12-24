# Pythonsta（Python 学習） — 申請前チェック

状態: 申請直前の準備まで（2026-12-24, Claude）。**このブランチはまだXcodeでビルドしていません。**

## このブランチで直したこと
- 設定画面の、押しても何も起きない仮の項目（通知・効果音・触覚フィードバックのスイッチ、「購入を復元」）を削除（審査2.1対策）
- 利用規約・プライバシーポリシーのボタンが空だったので、GiveTeX の /apps/pythonsta/support/ と /privacy/ を開くように（ページは確認後に公開）
- 仮アプリアイコン（1024px）と PrivacyInfo.xcprivacy（UserDefaults 利用の申告つき）を追加
- 表示名 Pythonsta・カテゴリ教育・暗号化申告 NO を追加
- 広告は中身が空のスタブなので 1.0 では広告なし

## Xcodeでのビルド手順
1. `git clone https://github.com/Ben-Kei-create/pythonsta.git && cd pythonsta && git checkout claude/submission-prep`（既にあるなら `git fetch && git checkout claude/submission-prep`）
2. Xcodeで直接開けます（XcodeGen不要）
3. `open pythonsta.xcodeproj` → 実機かシミュレータで起動確認
4. 確認点：
- レッスン・問題・ハート・ジェムのショップ
- 設定画面に残った項目（表示名・1日の目標・利用規約・プライバシー）
- レッスンが「準備中です」の表示にならないか
- iPadでの表示（iPad対応ONのため、iPadのスクリーンショットも必要）
5. Product > Archive → Distribute（バージョン 1.0 / ビルド 1、Bundle ID `com.fumiakiMogi777.pythonsta`）

## 本人の作業として残っているもの
- GiveTeX の /apps/pythonsta/ ページの公開（案は別ブランチ。公開しないと設定の2つのリンクが開けない）
- App Store Connect 登録・スクリーンショット（iPhone/iPad）
- アイコンは仮
- Appのプライバシー：データ収集なし
