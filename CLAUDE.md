# ツモロン

役と符を選んで点数を出す、麻雀の点数計算アプリ。

## 構成
- 設計は MVI（`App/State`・`App/Intent`・`App/Reducer`）。役を選べるか、符、翻数などの判定は `AppState` に置く
- 役・牌・牌姿例・点数計算は `Packages/TsumoRonCore` にあり、UI に依存させない
- 牌は画像を使わず、`TileView` で描画する

## テスト
- 点数計算と牌姿例: `Packages/TsumoRonCore` で `swift test`
- Reducer: `TsumoRon` スキームを iOS 26 以降のシミュレータで `xcodebuild test`
- 牌姿例を変えたら、`ExampleHandTests` で役の条件を満たすことを確認する
