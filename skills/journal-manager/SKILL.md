---
name: journal-manager
description: Writes and maintains work journals under WORK/ in the Obsidian vault. Use after an experiment or analysis produces a reading that has no permanent home yet, when the user asks to log work in the vault, and when consolidating or promoting existing journals. Do not use for ordinary implementation work, for progress logs the user did not ask for, or for findings that already have a destination.
allowed-tools: [Read, Write, Edit, Glob, Grep, Bash, Agent, AskUserQuestion]
---

# Journal Manager Skill

**journal は恒久の置き場がまだ無い読みの待機場所。** 昇格しても残し、棚卸しで `archives/` へ移す。

## Journal Location

- **Path**: `WORK/{ORG}_{PROJECT}/journal/YYYY-MM-DD_HHmm_topic.md`（vault root は global CLAUDE.md の「Obsidian」節）
- 日付は JST。topic は短く

## 書く前に昇格先を探す

**先に恒久の置き場を探し、あればそちらへ直接書く。** journal に置くのは行き先が無いものだけ。

| 内容 | 置き場 |
|---|---|
| 会話をまたぐ運用状態・判断待ち | auto memory |
| 方法論・ルール・その根拠になる実測値 | `journal/` の親ディレクトリの知見ページ |
| 数値成績・セグメント分析 | 同上 |
| 毎回必要なプロジェクト固有の操作ルール | プロジェクトの CLAUDE.md |
| 汎用的な解法 | `AI_KNOWLEDGE/`（`knowledge-manager` Skill 経由） |
| コード差分 | 書かない（Git が持つ） |
| 作業ログ・進捗 | 指示されたときだけ `journal/` に書く |

## 書き方

- 1 ファイル 1 トピック。数値は表で
- 否定した命題（自分の誤りの記録）・検討経緯・将来予定は載せない。例外は「判断」の型で、選択肢と判断の理由を書く

### 型

**実験・分析**: 背景 → 条件 → 結果（数値表） → 読み → 次の行動
**判断**: 状況 → 選択肢 → 判断と理由 → 次の行動
**事故対応**: 事象 → 根本原因 → 対処 → 再発防止

## 昇格とアーカイブ

内容が恒久ページ・memory・ルールへ移ったら、journal の冒頭に「昇格済み（日付）→ 昇格先」を
書き足し、**ファイルは残す**。正本は昇格先で、この一行が正本の向きを示す。判断の流れを
1 枚で読み返せる価値は昇格後も残るので、昇格のたびに削除を提案しない。

journal は削除せず、棚卸しで `archives/` へ移す。active が 20 を超えたら棚卸しを提案する。手順は `references/review.md`。

## Directory Structure

```
{project}/journal/
├── *.md              # 昇格先が未定のもの
├── archives/         # 棚卸しで移した journal・統合前の原本
└── deferred/         # 保留トピック
```

`deferred/` は「いつか」ではなく具体的な再開条件を書く。数値表は統合時も落とさない。
