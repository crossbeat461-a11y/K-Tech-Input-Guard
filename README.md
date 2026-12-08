# K-Tech Input Guard

メニューバー常駐の macOS アプリです。キーボードとトラックパッドの入力を一時停止し、ノート PC のキーまわりを拭き掃除しやすくします。無償配布（MIT）。

## 機能

- **ロック** — メニューから「キーボードとトラックパッドをロック（掃除用）」
- **解除** — **左 Control + 右 Command** を約0.5秒同時押し、またはメニューから解除
- **ログイン時に起動** — 蓋を開いたあともメニューからすぐロック可能（既定 ON）
- **更新を確認** — GitHub Releases とバージョンを比較して案内
- アイコンは K-Tech Lab の **{K+}** マーク（`k-techlab-child/assets/brand/icon-512.png` と同系）

## 注意

- アクセシビリティの許可が必要です
- すべての入力経路を保証するものではありません（外部キーボードなど）
- ロック中はメニューから終了できません（先に解除）

## ダウンロード

[GitHub Releases](https://github.com/crossbeat461-a11y/K-Tech-Input-Guard/releases/latest)

## ビルド

```bash
git clone https://github.com/crossbeat461-a11y/K-Tech-Input-Guard.git
cd K-Tech-Input-Guard
brew install xcodegen   # 未導入の場合
xcodegen generate
chmod +x scripts/build-dmg.sh
./scripts/build-dmg.sh
```

→ `dist/K-Tech-Input-Guard-1.0.0.dmg`

## リンク

- Homepage: https://k-techlab.com/
- Issues: https://github.com/crossbeat461-a11y/K-Tech-Input-Guard/issues

## ライセンス

MIT — 詳細は [LICENSE](LICENSE)