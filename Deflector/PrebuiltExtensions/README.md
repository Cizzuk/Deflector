# Prebuilt Extensions

Deflector Widget ExtensionをiOS 26 SDKで事前にビルドするためのスクリプトや手順など

## 背景

iOS 27 SDK以降でビルドされたWidget Extensionでは、Live Activityの`compactLeading`/`compactTrailing`に対する`EmptyView()`によるUIの削除が反映されない。結果、iPhone 18 Pro, Pro Max, DuoではLive Activityが大きく表示されすぎてしまう。

この問題はiOS 27 SDK未満では発生しないため、iOS 26 SDKで事前にビルドしておくようにする。

## 手順

27 SDKと26 SDKで別のmacOS環境を用意する事を推奨。(27)をmacOS 27以降、(26)をmacOS 26.xの環境とする。

1. (26) Deflectorをcloneする
2. (26) `Deflector/PrebuiltExtensions`へ移動
3. (26) `Build.sh`を実行 → `Deflector/PrebuiltExtensions/DerivedData`に実機とSimulator用のApp Extensionが生成される
4. (26) `Deflector/PrebuiltExtensions/DerivedData`を(27)へコピー
5. (27) `Deflector.xcodeproj`を開いてビルド
6. (27) Run Script Phaseで`Inject.sh`が実行され、App Extensionが注入される

Deflector Widget ExtensionやShared、バージョンやビルド番号が更新された場合は毎回行う。念のためArchive前に毎回やる事を推奨。

## 戻す場合

iOS 26 SDKによるビルドをやめてiOS 27 SDK以降でビルドする場合は、以下の手順で設定などを戻す必要がある。

### xcodeproj

- Deflector Widget ExtensionのMinimum DeploymentsをDeflectorに合わせる
- DeflectorのFrameworks, Libraries, and Embedded ContentにDeflector Widget Extension.appexを追加
- Build Phasesから`./PrebuiltExtensions/Inject.sh`のRun Scriptを削除
- Build SettingsのUser Script SandboxingをYesに戻す

### ソースコード

関連commit: [0442c193adb46387cea5bfaf7430a4c9d2d436b6](https://forgejo.cizzuk.net/Cizzuk/Deflector/commit/0442c193adb46387cea5bfaf7430a4c9d2d436b6)

- [DynamicIslandPreview.swift](../Deflector/Views/Supports/DynamicIslandPreview.swift)
  - `DynamicIslandPreview.makeVerticalIsland`
  - `DynamicIslandPreview.body`のswitch`dynamicIslandType`のcase`.vertical`の中
- [DeflectorActivity.swift](../Shared/Models/DeflectorActivity.swift)
  - `DeflectorActivityIslandIcons.deviceDefault.placementForModel`

必要なら[LiveActivityIslandIconSettingsView.swift](../Deflector/Views/ShortcutSettings/LiveActivityIslandIconSettingsView.swift)と[DynamicIslandPreview.swift](../Deflector/Views/Supports/DynamicIslandPreview.swift)の`DynamicIslandPreview`の`minimal`のBindingも消す。