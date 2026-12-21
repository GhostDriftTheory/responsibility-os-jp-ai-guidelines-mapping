# Responsibility OS × AI事業者ガイドライン

[![Lean verification (default branch)](https://github.com/GhostDriftTheory/responsibility-os-jp-ai-guidelines-mapping/actions/workflows/lean.yml/badge.svg)](https://github.com/GhostDriftTheory/responsibility-os-jp-ai-guidelines-mapping/actions/workflows/lean.yml)

バッジはデフォルトブランチのCI状態です。特定の版はコミットSHAと対応する実行結果で確認してください。

**評価のための証拠を、組織をまたぐ実行判断と、実行後の再確認へつなぐ。**

株式会社AIアシュアランスによる独立した公開参照仕様。AI事業者ガイドライン第1.2版、およびJapan AISIの公表資料における論証構造、CCAS構想、AIエージェントの観測と制御との技術的接点を扱います。

現行のResponsibility OS KernelとJPマッピングを変更せず、既に公開したGray-Zone Assuranceの数理を**実際の定義・定理に対するLeanの接続証明**で利用します。Beacon × 有限閉包、実行結果閉包、意味保存、保証資産再利用等の関連研究は、直接接続した証明と参照する独立成果を区別します。

### 本プロファイルの数理的な貢献

単に記録の有無を点検するのではなく、評価目的に対して証拠が十分か、十分性が維持されているか、その証拠を実行判断に使ってよいかを、同じ保証の連鎖として扱います。

- **目標に相対的な証拠の十分性と保持条件**：Beacon × 有限閉包の公開研究 [R2] を基礎とし、Gray-Zoneの支持意味論と必要な区別の保持条件 [R7] を直接利用。証拠不足・反証・矛盾を区別し、候補が空の場合を正常とみなさず、不要な証拠と保持すべき区別を目標に相対化します。
- **証拠の十分性と組織間の実行判断の接続**：四値を表示するだけではなく、PASS資格を既存の採用検査と合成し、全経路の拘束・利用範囲・先行再検証に関するResponsibility OSの有限履歴定理を引き継ぎます。
- **再許可と結果の処置の分離**：既に依拠された対象が非PASSとなった場合のレビュー義務を、実際の強化ゲートと接続。結果根拠を必要とする局所条件の下で、許可の回復だけで未解消義務が消えないことを形式化します。実行結果閉包の独立研究 [R1] に対応する設計上の境界です。

これらの貢献は、公開済みの数理を用いて評価・採用・履歴・結果処置の関係を一つの参照仕様に接続する点にあります。個々の論理・四値分類そのものの発明、他方式に対する一律の優位性、特許上の新規性を主張するものではありません。

**これは当局公式仕様・認証、ガイドライン全体への準拠、法的責任の確定、実環境の安全性を保証するものではありません。** 規範の選択的な技術的解釈とその形式的帰結です。

## 1. 保証の構造

```text
評価目的・適用条件・観測義務（外部で妥当性を評価）
       ↓
許容される世界と必要な証拠 → 4値判定（PASS / FAIL / HOLD / INCONSISTENT）
       ↓ PASSのみが追加の採用資格
既存の採用検査・現在性・権限・必要経路・利用範囲
       ↓ 非停止かつ明示的なallow要求
公開参照ゲートの許可記録 → 組織間の証拠拘束・過去の再検証
       ↓
運用時の条件変更・証拠撤回 → 既に依拠された対象が非PASSなら再確認義務
       ↓
結果・対応の根拠を伴う、その義務への正当な処置
```

- 現行の `no_silent_responsibility_gap` は `AdapterLaws`、`HandoffLaws` 等の局所条件を起点に、任意の有限履歴について先行再検証、全経路の拘束・利用範囲、当時のPolicyによる証拠の区別、保持と継続評価を結び付けます。
- `Decision.executed` は**公開論理ゲートの許可・記録**を意味します。現物の操作完了や結果の保証ではありません。
- 必要経路は外部入力であり、有限線形経路を扱います。分岐・合流を含むCCAS一般、全責任主体の発見、完全なイベント収集を証明するものではありません。
- プロファイルの回帰A→B→Aだけでは古い承認を復活させません。実際の検査器の健全性・選定された証拠の適用可能性・正当な権限は別途立証が必要です。

## 2. AI事業者ガイドラインとの対応

対象は2026年3月31日公表の第1.2版 [S1]。本文の下記選択箇所を2026年12月22日の研究で再照合しました。自主的な取組を促すリスクベースのガイドラインに対する技術的対応づけであり、全文・全付属資料の準拠監査ではありません。「技術的寄与」は特定の要件への部分的な手段・根拠であり、その条項を満たしたとの認定ではありません。ページは本文表記です。D/P/Uは開発者／提供者／利用者。本版の主張ID C0–C10と、ガイドライン本文の共通指針C6等は別物です。

| 対応箇所 | 関連する技術的論点 | 参照仕様・主張 | 外部で必要な確認 |
|---|---|---|---|
| D-6(i)、D-7(ii) pp.30–31 | 開発の事後検証・文書化 | 証拠拘束、当時の識別性（C0/C1/C2） | 開発記録、内容・真正性 |
| P-6(i)、P-7(ii) pp.38–39 | 構成・処理過程、規約等の文書化 | 文書参照と現在性（C5） | 文書の内容・説明・法的妥当性 |
| D-7(i)、P-7(i)、U-7(ii) pp.31,39,41 | 情報提供と提供文書の利用 | 必要経路と先行再検証（C1/C2） | 実際の受領・理解、契約、主体同定 |
| D-6(ii)、P-6(ii)、U-2(i) pp.31,38–40 | 利用範囲・適正利用 | 範囲非拡大・現在の採用条件（C1/C3/C7） | 用途の適否、現物の操作対応 |
| D-2(ii),(iii) p.30 | 開発側のガードレール・適切な利用 | 非PASS時の非許可、停止要求の別扱い（C3/C7） | 実際のガードレールと有効性 |
| P-2(i),(ii) pp.37–38 | 提供側の制御、利用条件、環境・目的に応じた評価 | 現在性・条件変更・四値採用（C3/C4/C7/C8） | 精度・性能・危険検知・実装適用 |
| C6①・③ pp.19–20、C7①・⑥ pp.21–22 | 記録、検証、説明資料、追跡 | 証拠の区別・保持・過去の採用根拠（C0/C2/C5/C8） | 適切な収集・保存・開示 |
| C6④ p.20 | 必要な説明・情報を明確にする | 目標から必要な証拠を定める考え方（補助、C7/C8） | 説明の十分性と理解、目標選択 |
| C7③・④ pp.21–22 | 責任者・責任所在 | 必要主体列・根拠と作用範囲（C1/C2） | 本人確認、権限、契約、法的責任配分 |
| C1・C2、特にC2① p.16、E①–③ pp.27–28 | リスクを踏まえた設計・運用・制御 | 局所契約、条件変更と再検証（C3/C4/C7） | リスク評価、人の介入、完全仲介 |
| C7⑤ p.22、E④・⑤ pp.27–28 | 継続評価、環境変化・改善 | 撤回と再確認、未解消義務（C5/C8/C9/C10） | 実際の評価・是正・結果処置 |

## 3. Japan AISI（J-AISI）との技術接続

ビジョンペーパー2.0のCCAS（Compositional Conformity Assessment Schemata）は将来の構想・論証の枠組みであり、評価観点ガイドの観点・評価例とは区別します。本仕様は、それぞれに対する独立した技術的対応づけです。

| 公表資料の論点 | 本版の技術的寄与・対応主張 | 実証・評価が別途必要な事項 |
|---|---|---|
| ビジョンペーパー2.0 §4.2.1 pp.35–36：評価目標に応じた証拠、変化と評価負担 [S2] | 支持意味論による十分性・保持（C7/C8）、既依拠対象の再確認（C9/C10）。保証資産再利用の経済性は独立研究 [R5] | 評価目標の妥当性、必要証拠の抽出、実費・評価精度 |
| §4.2.2 pp.36–37：柔軟な論証構造 [S2] | 主張・前提・定理・外部評価を分離し、判定と義務の根拠を明示（C0–C10） | 具体的な論証の妥当性、当局・第三者の承認 |
| §4.2.3 p.38 / 図4-5：CCAS、組織・階層・価値連鎖 [S2] | 有限経路における証拠拘束、利用範囲の非拡大、全段の採用条件と先行再検証（C0–C2） | 経路・主体の網羅性、分岐・合流、組織間契約、CCAS一般や国際相互承認 |
| 評価観点ガイド1.20 §3.4 pp.22–23：高リスク・目的外の利用 [S3] | 明示した用務・利用範囲と現在性を拘束し、非PASSを許可しない（C1/C3/C4/C7） | 高リスク用途の特定、利用目的の妥当性、実際の予防・緩和 |
| §3.11.1 pp.35–36：AIエージェントの内部観測・制御 [S3] | 観測された履歴の証拠拘束、先行再検証、現在の採用資格、論理停止（C0/C2/C3/C7/C8） | 内部状態・履歴の観測精度、適切な記録項目、異常検知、介入と停止の実効性 |
| §3.11.2 pp.37–38：外部ツール等の観測・制御 [S3] | 必要経路の採用・範囲拘束と非許可、依拠後の再確認・根拠を伴う結果処置（C1/C3/C7/C9/C10） | 実際のツール権限、完全仲介、外部操作・結果の観測、実機の安全停止 |
| §4.1–4.2 pp.39–42：評価主体、範囲・時期、継続的評価 [S3] | 局所契約と有限履歴、条件変更・先行再検証・未解消レビュー（C0/C2/C4/C5/C8–C10） | 評価主体の独立性・能力、評価計画、実際の監視・履歴同期 |
| §5.1.4 pp.44–45：Verification / Validation [S3] | モデル内の性質をLeanでVerificationし、適用・証拠・権限・実環境との対応を別の立証事項にする（C0–C10） | 現実の要求に対するValidation、評価の十分性、実運用安全 |
| データ品質マネジメントガイドブック（補助参照）[S4] | 限定された意味保存の独立研究 [R4] | 実データ全体の品質・偏りを保証しない |

特に§3.11の観測・制御について、本版は観測すべき対象の網羅性や内部思考の収集を要求・証明するものではありません。非PASSは参照ゲートで許可されないことを意味し、それ自体が停止命令の発行や実機の停止を意味するわけでもありません。記録、権限、許可、実行結果は異なる対象として評価します。

## 4. 主張・前提・形式証明

### 4.1 既存のC0–C6（定義と定理を維持）

旧JPの `JPAIGuidelinesMapping.lean` は一切変更せず、`AISICompositionalAssuranceCase.lean` の既存の11定理も維持しています。以下の定理名は `AISICompositionalAssuranceCase.` 内。JP本体の定理も引き続き使用します。

| 主張 | 主要定理 | 必要な主な前提・限界 |
|---|---|---|
| C0 有限履歴の合成保証 | `compositional_assurance_case` | AdapterLaws、HandoffLaws、初期未承認、保持基準、当時のPolicyを保存する出力 |
| C1 全経路での根拠拘束と範囲 | `composed_paths_preserve_bound_support`、`execution_requires_every_stage` | 正しい経路と局所的な引渡し条件 |
| C2 実行記録の前に再検証 | `executed_record_has_prior_validation` | 実履歴がモデルに与えられ、受理とPolicyが正しく対応 |
| C3 不成立時に許可しない | `unsupported_stage_cannot_execute`、`inadmissible_attempt_cannot_execute`、`withhold_cannot_execute`、`stop_persists_through_history` | 検査器健全性、モデルを迂回しない実装。停止は論理的 |
| C4 条件変更・再検証失敗 | `profile_round_trip_cannot_reauthorize`、`failed_revalidation_cannot_execute` | 条件変更の観測、再検証の来歴の妥当性 |
| C5 保持・監視・再確認 | `compositional_assurance_case` のHistoryAssurance | 削除基準、監視計画の現在性・内容。保持＝収集完全性ではない |
| C6 条件付き正常許可 | `successful_check_permits_execution` | 非停止、allow、実際の検査がtrue。検査の完全性は仮定しない |

### 4.2 追加C7–C10：4値・証拠保持・再確認の直接形式接続

追加宣言は `AISICompositionalAssuranceCase.Lifecycle.`。実際の [GrayZone.Core](https://github.com/GhostDriftTheory/beacon-gray-zone-assurance/blob/d42fc3034bf409eab84012c73bc8de2a8235f2fc/GrayZone/Core.lean) を固定し、ソース無変更でLean 4.26.0の環境にて検証します。

| 主張 | Lean宣言 | 何を導くか・前提 |
|---|---|---|
| C7 4値から採用へ | `pass_gray_iff`、`fail_gray_iff`、`hold_gray_iff`、`inconsistent_gray_iff`、`guarded_execution_assured`、`guarded_capture_iff` | 同じ状態・対象の正確な支持射影（ExactProjection）と旧採用検査の健全性から、許可時の非空なGray-Zone保証と旧Admissionを同時に導く |
| C8 必要な証拠区別と歴史上の保証 | `same_summary_preserves_verdict`、`retained_projection_preserves_verdict`、`withdrawal_counterexample_blocks_pass`、`historical_pass_and_validation`、`guarded_history_assurance` | 実際のGray-Zone保持条件で4値を保存。過去の許可・先行再検証・当時の射影のPASSを同じ履歴の接頭列から導き、強化局所契約の下で旧有限履歴定理を適用。当時の世界に対する意味論的保証には、その時点のExactProjectionが必要 |
| C9 許可を失った場合のレビュー | `nonpass_opens_review` | 既に依拠された対象の判定が非PASSなら、実際の強化参照ゲートの非許可を介して実際のGray-Zoneレビュー義務が発生 |
| C10 再許可と結果処置を区別 | `no_result_no_authorized_close`、`recovered_gate_without_result_preserves_review`、`unsupported_result_trace_preserves_review`、`supported_disposition_closes_review` | 正当な処置が結果根拠を必要とする局所条件（ResultCloseLaw）を明示し、結果根拠がなければ再許可でも過去の未解消義務を消さない。必要な根拠と正当性があり、新規義務がなければ処置できる |

**四つの判定は区別する。** 互換世界の支持射影に対して、PASSは非空かつ全候補が条件成立、FAILは非空かつ全候補が不成立、HOLDは成立・不成立が混在、INCONSISTENTは許容候補なし。空集合の全称命題をPASSと扱いません。

`guarded` は公開論理ゲートの旧checkとPASS資格を論理積で結ぶだけの参照定義です。旧 `AdapterLaws.check_sound` の実際の条件から強化後の局所契約を証明し直しています。PASS単独では採用せず、既存の現在性・利用範囲・必要経路・権限等を引き続き要求します。旧定理が保証する抽象ゲートの許可記録は二値的で、**旧Recordに四値が別フィールドとして永続保存されるわけではありません**。監査に必要な四値・根拠の保持や検証可能な射影の実装は外部条件です。旧監視計画の current/check が現在の四値PASSと対応することも、実装側で別途立証する必要があります。

`ExactProjection` は肯定・否定の両方について候補世界との対応を求めます。世界モデルの適切性や実データの完全性はその定理の外にあります。保持定理は明示した目標・証拠条件に相対的で、任意の将来条件への保存とは異なります。過去のPASS判定を導く定理も、その時点の世界モデルや射影の正確さまで立証するわけではありません。

`reviewEvent` はキー（scope・generation）に割り当てられた対象の実際の強化ゲートを許可述語に利用します。過去の依拠、キーと操作の対応、結果根拠、処置権限、履歴同期は外部から与える条件。結果があったことを許可から推定しません。`ResultCloseLaw` は正当な処置に結果・対応根拠が必要という条件であり、その根拠の収集器・真正性・法的効果を定義しません。JP command履歴とGray review履歴の完全同期は証明していません。

### 4.3 他の公開数理との関係（独立成果の参照）

| 公開成果 | 本版に対する意義 | 接続状態 |
|---|---|---|
| [R1] Responsibility OS Foundations / CrossAssurance | 記録された閉包の根拠、実行結果保証、閉包なしの義務消滅防止 | 独立した形式結果。本版のResultCloseLawのモデル上の境界と実装上の結果閉包は区別 |
| [R2] Beacon × Finite Closure Foundations | 保証目標に必要な区別、有限実現可能性、支持意味論、証拠撤回 | 独立した形式結果。有限化の必要十分条件や核は本版に重複実装しない |
| [R7] Gray-Zone Assurance | 四値支持意味論、目標に対する保持、依拠後のレビュー義務 | 固定コミットのCoreを無変更で直接importし、C7–C10を証明 |
| [R3] CoffeeBench × Gray-Zone | 整数閾値モデルにおける二値採用と四値の数学的接続 | 本版は共通のGrayZone.Coreを直接使用。CoffeeBench実装そのものとの同値性は未証明 |
| [R4] Ontology Assurance | 限定されたOWL断片での入力意味保存、型付きゲート | 独立した形式結果。自然言語・全データの真実性は対象外 |
| [R5] Finite Closure Economics | 認定済み保証資産の利用時適用条件と再利用負担の研究 | 独立した形式結果。費用・性能改善の一般保証ではない |
| [R6] HAAC Verifiable AI Assurance Framework | 個別主体の許可を共同許可と同一視しない | 独立した成果。JP版の有限経路との同値性や全CCASグラフの保証は主張しない |

最近の基礎研究はLean 4.19.0系で、旧JPの4.26.0のKernelと同名モジュールの衝突があるため一括importしません。独立したGrayZone.Coreだけを4.26.0ではじめから型検査し、上記の直接接続に利用しました。公開数理の重複・フォーク・非公開実施方法の展開は避けています。

## 5. 検証・再現

### 公開前の検証記録（2026年12月22日）

公開前レビューではREADMEのみを改訂し、Leanソース・CI定義は下記SHA-256で検証済み候補とバイト単位で一致することを確認しました。以下は公開前に得られたローカル検証の記録であり、GitHub Actions上の検証結果とは区別します。

- 10月版の公開検証：[commit 8aa2063](https://github.com/GhostDriftTheory/responsibility-os-jp-ai-guidelines-mapping/tree/8aa2063b55920e05ffc9efe7ad5767a49a957d7e) / [CI run 38111386786](https://github.com/GhostDriftTheory/responsibility-os-jp-ai-guidelines-mapping/actions/runs/38111386786) は成功記録。この記録は10月版固有のものであり、12月版の検証結果とは区別します。
- 公開前のローカル実行結果：Lean 4.26.0（d8204c9fd894f91bbb2cdfec5912ec8196fd8562）、固定Kernelとmathlibの下で、既存JPのビルド・厳格ソース検査、無変更GrayZone.Coreの厳格検査、更新AISIソースの厳格検査に成功。ソース警告をエラーとして扱います。依存Kernelの通常ビルドには既存lint警告があり、依存まで警告ゼロとは主張しません。
- 追加：26件の命名定理（回帰定理3件を含む）と17件の個別例。旧11定理を維持。公理監査52宣言は合格（許容標準公理のみ、sorryAx・独自公理なし）。
- Leanのカーネル内の有限回帰：長さ0–4のBoolean列31件の4値判定を独立なallベースの判定と照合。既存の単一主体toyを使用した採用ゲート744件（31×旧採用状態2×停止2×経路適合2×要求3）。正常な許可が保持される証人、ABA回帰、空候補・混在の拒否、義務の再発優先・世代違いの処置拒否・正当な処置・再許可後の義務存続も確認。有限回帰と任意型・任意有限履歴の一般定理は別の検証です。
- 上記の更新CIの実行スクリプト8ステップ（依存解決・SHA確認から検証サマリー生成まで）を、取得済みの正式Leanツールチェーンでローカル再実行し、すべて終了コード0を確認。公開前のローカル実行ではGitHub Actions上のcheckout/elanインストールと公開コミットの検証は対象外。
- 補助診断（独立Python抽象モデル、CIやLean証明の代替ではない）：3候補・2証拠IDの全基底世界集合・証拠述語・live/kept集合・目標集合の組合せ65,536件で、保持前後の4値一致と必要な反例排除条件の同値を照合。レビュー・処置に関する6つの二値条件64通り中、ResultCloseLawに合致する56通りを照合。すべて成立。
- 公開コミットについては[GitHub Actionsの検証履歴](https://github.com/GhostDriftTheory/responsibility-os-jp-ai-guidelines-mapping/actions/workflows/lean.yml)で、対象コミットの成功結果と実行サマリーを確認してください。

| 固定対象 | 値 |
|---|---|
| Lean | leanprover/lean4:v4.26.0 |
| Responsibility OS Kernel | 9b4e7d25572f3a1e114508bdf1a2d62349e83993 |
| mathlib | 2df2f0150c275ad53cb3c90f7c98ec15a56a1a67 |
| Gray-Zone Core | d42fc3034bf409eab84012c73bc8de2a8235f2fc |
| 旧JPソース SHA-256 | db1bc2c9de89cf8f7581c6e148d48d12a17ea17e60f82a6918385a0eaf043dcc |
| GrayZone/Core.lean SHA-256 | b64d35ef8c28a4fbfae449ab2736698cfce32610eb80b840bf8c923893b2c708 |
| AISIソース SHA-256 | c04317c34ae7aebe649e4ea42a997f9fd934cbd20642c555bc74745140b0c786 |
| CI定義 SHA-256 | f5fdb41e6e9d248fe08ebc29d506618d28a591b2b03f6ba51d21a0b726cb01d4 |

更新CIは `lake update` の解決済み全依存SHAを検査し、必要なmathlibキャッシュを取得、旧JPをビルドして厳格にソース検査します。GrayZone.Coreの固定コミット・ソースSHA-256を照合して一時ディレクトリから無変更で型検査し、AISIソースを厳格に検査。最後に `#print axioms` によって52宣言の公理を監査し、標準公理 `propext`、`Classical.choice`、`Quot.sound` 以外を拒否します。ソースハッシュ・解決済み依存を実行サマリーに記録します。

10月版からの変更は `README.md`、`AISICompositionalAssuranceCase.lean`、`.github/workflows/lean.yml` の3ファイルのみ。基準コミット8aa2063b55920e05ffc9efe7ad5767a49a957d7eからファイルのパスを維持し、他のファイルは変更していません。ローカルでの再現は対象コミットを取得し、`.github/workflows/lean.yml` のステップ順に実行してください。GrayZone.Coreの取得は公開GitHubへの読み取りのみであり、同リポジトリや元カーネルを更新しません。CIでのbundleやバイナリはリポジトリに含めません。

## 6. 公開範囲・知財

この公開物は抽象的な型、関係、判定の意味、局所契約と公開済み数理を再利用する接続定理・参照定義に限定します。接続定理と参照定義には本版で加えた内容があり、全差分が従前公知であるという意味ではありません。業務パケット、証拠の収集や受領形式、商用検査器、承認更新・失効の具体手順、認証・制御実装、実世界の秘密情報は公開しません。主体の同定・実世界の認証・法的有効性・保全・時刻・完全仲介・実機の安全停止・非公開実装との対応は外部検証です。

ガイドラインC6③・D-7(ii)の考え方も踏まえ、説明・文書化と営業秘密等に配慮した公開範囲を区別します。本仕様は法令等に基づき個別に必要な説明・情報提供・開示を免除するものではありません。

既存のライセンス・権利留保を変更しません。特許出願中の技術に関する権利を留保し、本公開によって特許ライセンスを付与するものではありません。未公開の出願内容・出願番号を新たに開示しません。

## 7. 参照資料（固定版）

- [S1] [総務省・経済産業省 AI事業者ガイドライン第1.2版・2026年3月31日](https://www.meti.go.jp/shingikai/mono_info_service/ai_shakai_jisso/20260331_report.html)（[本文PDF](https://www.meti.go.jp/shingikai/mono_info_service/ai_shakai_jisso/pdf/20260331_1.pdf)）
- [S2] [Japan AISI ビジョンペーパー第2.0版・2026年10月6日](https://aisi.go.jp/output/output_information/261006/)（[本文PDF](https://aisi.go.jp/assets/pdf/VisionPaper_v2.0_jp.pdf)）
- [S3] [Japan AISI AIセーフティ評価観点ガイド第1.20版・2026年7月7日](https://aisi.go.jp/output/output_information/260707/)（[本文PDF](https://aisi.go.jp/assets/pdf/ai_safety_eval_v1.20_ja.pdf)）
- [S4] [Japan AISI データ品質マネジメントガイドブック](https://aisi.go.jp/output/output_framework/data_quality_management_guidebook/)（第1.03版、2026年11月18日更新。補助資料）
- [R1] [Responsibility OS Foundations](https://github.com/GhostDriftTheory/responsibility-os-foundations/tree/337a4dc686ba7be76bb34b6afe66e178e2a6cb0d)
- [R2] [Beacon × Finite Closure Foundations](https://github.com/GhostDriftTheory/beacon-finite-closure-foundations/tree/61a87eba4c0c059c944474bbfd4c0d06c44b4a0f)
- [R3] [CoffeeBench Assurance / Gray-Zone bridge](https://github.com/GhostDriftTheory/coffeebench-assurance/tree/668b62a42add470ae84f5495f2199ed4a5a3be2b/formal/gray_zone)
- [R4] [Ontology Assurance](https://github.com/GhostDriftTheory/beacon-ontology-assurance/tree/173f39d4caa436e142a4fa5a87ef4791e6056d6f)
- [R5] [Assurance Economics](https://github.com/GhostDriftTheory/beacon-finite-closure-economics/tree/a3010621baacf614f2ea6ffc1115c526f9167f40)
- [R6] [HAAC Verifiable AI Assurance Framework](https://github.com/GhostDriftTheory/verifiable-ai-assurance-framework/tree/a20c9dc3764133f2e662f7e6fbfd2d277ade779b)
- [R7] [Gray-Zone Assurance / GrayZone.Core](https://github.com/GhostDriftTheory/beacon-gray-zone-assurance/tree/d42fc3034bf409eab84012c73bc8de2a8235f2fc)

## English summary

This independent reference profile relates selected Japanese AI Guidelines and Japan AISI evaluation/argumentation topics to formalized assurance conditions. The existing Responsibility OS kernel and finite-history mapping remain unchanged. The pinned, unmodified GrayZone.Core is checked under the same Lean 4.26.0 environment and directly connected to four-way evidence judgments, logical admission, historical assurance, and scoped review obligations. Retention, projection adequacy, authority, result-supported disposition, and real-world implementation correspondence are explicit proof obligations. A logical execution record is not proof of a completed action. The mathematical contribution is the connection between goal-relative evidence sufficiency, logical admission across a finite path, and review obligations that cannot be discharged by renewed permission alone under the stated local result-disposition law. A historical PASS is a verdict on the historical projection; its semantic assurance requires adequacy of that projection at the time. This is not an official AISI specification, certification, a claim of patent novelty, or a claim of operational safety. Other published mathematical foundations are referenced independently, not claimed as direct imports.

## License

© 2026 AI Assurance, Inc. All rights reserved.

No license is granted to use, copy, modify, distribute, sublicense, or create
derivative works from the source code in this repository except with prior
written permission from the copyright holder.

This reservation does not restrict rights arising under applicable law or
[GitHub's Terms of Service](https://docs.github.com/en/site-policy/github-terms/github-terms-of-service),
including their provisions for public repositories. Third-party dependencies
remain governed by their respective licenses; this notice does not relicense them.
No patent license is granted by this notice.
