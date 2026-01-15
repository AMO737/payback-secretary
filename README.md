# 貸しメモ君 (Payback Secretary)

個人間貸し借り管理アプリ「貸しメモ君」のFlutter実装です。

## 概要

「気まずいお金の貸し借り」を「事務的な秘書対応」に変えるアプリです。
UIは Notion (Clean) x Duolingo (Friendly) x iOS Native (Smooth) を目指しています。

## 技術スタック

- **Framework**: Flutter
- **State Management**: flutter_riverpod + riverpod_annotation
- **Routing**: go_router
- **Backend**: Supabase (PostgreSQL)
- **UI Utils**: google_fonts, flutter_animate, intl, gap
- **Icons**: lucide_icons

## セットアップ

### 1. 依存関係のインストール

```bash
flutter pub get
```

### 2. Supabase設定

`lib/core/constants/supabase_constants.dart` に実際のSupabase URLとAnon Keyを設定してください。

```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

### 3. コード生成

RiverpodとJSONシリアライゼーションのコードを生成します。

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. アセットの準備（オプション）

アプリアイコンとスプラッシュスクリーンの画像を準備します。

#### アプリアイコン
1. `assets/icon/app_icon.png` (1024x1024px) を作成
2. `assets/icon/app_icon_foreground.png` (白い「¥」または「秘」のアイコン、1024x1024px) を作成
3. 以下のコマンドを実行:
```bash
flutter pub run flutter_launcher_icons
```

#### スプラッシュスクリーン
1. `assets/splash/splash_logo.png` (中央に配置するロゴ、推奨: 512x512px) を作成
2. 以下のコマンドを実行:
```bash
flutter pub run flutter_native_splash:create
```

### 5. 実行

```bash
flutter run
```

## プロジェクト構造

```
lib/
├── main.dart
├── core/
│   ├── theme/          # AppTheme, Colors
│   ├── constants/      # Supabase Config
│   └── utils/          # DateUtils, CurrencyUtils
├── features/
│   ├── auth/           # 認証機能
│   ├── dashboard/      # ホーム画面
│   ├── transactions/   # 取引管理
│   └── friends/        # 友達管理
└── models/             # データクラス
```

## 機能

### MVP機能

- ✅ 認証（Email/Password）
- ✅ ダッシュボード（貸し総額・借り総額の表示、最近の取引）
- ✅ 取引管理（追加・一覧表示）
- ✅ 友達管理（追加・一覧表示）

## データベーススキーマ

以下のテーブルがSupabaseに作成されている必要があります：

- `profiles` - ユーザープロフィール
- `friends` - 友達情報
- `transactions` - 取引情報

## ライセンス

このプロジェクトは個人利用を目的としています。
