# K-Tech Input Guard

メニューバー常駐の macOS アプリです。キーボードとトラックパッドの入力を一時停止し、ノート PC のキーまわりを拭き掃除しやすくします。無償配布（MIT）。

## 機能

- **ロック** — メニューからキーボードとトラックパッドを止める。ロック中は、各ディスプレイに解除のしかたが出る
- **解除** — **左 Control + 右 Command** を約0.5秒同時押し、またはメニューから解除。解除したあとは「解除されました」と OK
- **日本語と英語** — メニューで切り替え。最初の起動は Mac の言語に従う
- **ログイン時に起動** — 蓋を開いたあともメニューからすぐロック可能（既定 ON）
- **更新を確認** — GitHub Releases とバージョンを比較して案内
- メニューバーはキーボードのアイコン。About は K-Tech Lab の **{K+}** マーク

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

→ `dist/K-Tech-Input-Guard-1.0.2.dmg`

## リンク

- 紹介: https://k-techlab.com/k-tech-input-guard/
- Homepage: https://k-techlab.com/
- Issues: https://github.com/crossbeat461-a11y/K-Tech-Input-Guard/issues

## ライセンス

MIT — 詳細は [LICENSE](LICENSE)