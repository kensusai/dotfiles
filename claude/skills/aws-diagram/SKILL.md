---
name: aws-diagram
description: IaC とコードを根拠に AWS アーキテクチャ図を draw.io 形式(.drawio.svg)で作成・更新する。構成図・アーキテクチャ図・システム構成の図が欲しいとき、実装の変更を既存の図に反映したいときに使う
---

# AWS アーキテクチャ図の作成(draw.io)

実装(IaC・コード)を根拠に、draw.io で再編集できる AWS アーキテクチャ図を作る手順です。成果物は **`.drawio.svg`**(図データを埋め込んだ SVG)1ファイルで、Markdown にそのまま画像として貼れ、draw.io で開けば編集できる。想像で描かない — 図に載る要素と線は、すべて実装のどこかに根拠がある。

## 手順

1. **既存の図を探す。** `*.drawio.svg` と `*.drawio` を検索する。
   - あれば**更新**する。その図の書き方(色・線・文字サイズ・配置)を踏襲し、下の「描き方のルール」に合わせて描き直さない。編集は「既存の図を更新する」の手順で行う。
   - 無ければ新規作成する。出力先は指定が無ければ `docs/architecture.drawio.svg`。
2. **要素と接続を洗い出す。** IaC(CDK / SAM / CloudFormation / Serverless Framework / Terraform)を正として、次の表を作る。表はファイルに残さず、最後の報告に含める。IaC はサブディレクトリ(`<サブプロジェクト>/infra/` など)も探す。量が多いときは全文を読まず、リソース定義(`Type: AWS::` など)の検索 → Lambda の環境変数とロール → コードの SDK 呼び出し、の順に拾う。
   - 要素: 名前 / AWS サービス / 役割(1語〜1句)/ 根拠ファイル
   - 接続: 元 → 先 / 何が流れるか / 根拠(イベントソース設定・IAM 権限・環境変数・SDK 呼び出し)
   - **接続は、呼び出しやデータが実際に流れる経路だけ**を挙げる。権限の付与や URL の発行だけの関係は接続にしない(例: Lambda が署名付き URL を発行し、ブラウザがその URL で S3 に直接アップロードする → 接続は「ブラウザ → S3」の1本。Lambda → S3 は挙げない)。
   - 環境変数や IAM 権限は、コード(SDK・ライブラリの利用)がその参照先を実際に使っていれば接続の根拠になる。IaC が暗黙に作るもの(実行ロール、ログ出力先など)と、デプロイ時だけ使うもの(デプロイ資材用のバケット、スタック間の値渡し用パラメータ、CI 用ユーザーなど)は要素にも接続にも挙げない。権限や環境変数はあるのにコードが使っていない接続は描かず、報告に挙げる。
   - IaC に現れないもの(利用者・外部システム・別アカウントのリソース)はコードとドキュメントから拾う。根拠が見つからないもの(「導入予定」などの記述だけのものを含む)は描かず、「未確認」として報告に挙げる。根拠がコードコメントや README の記述だけの要素・接続は描いてよいが、「根拠が弱い」として報告に挙げる(利用者とその入口への線は、README などの記述があれば足り、挙げなくてよい)。実装はあるがまだ結線されていない経路(ダミー実装に差し替えられている等)も、描いて「根拠が弱い」に挙げる。別アカウントにデプロイする IaC がリポジトリ内にあれば、根拠として扱い別枠に描く。
3. **載せる範囲を決める。** 接続元と接続先が同じリソースは、数に関わらず1つにまとめる(例: 同じ API Gateway から呼ばれ同じ DynamoDB を使う Lambda 3本 → `Lambda (API)` 1つ)。接続先が違うものは分けたままにする。それで30要素(利用者と横断サービスは数えない)を超えるなら図を分ける(全体図 + 部分図)。
4. **配置を決めて XML を書く。** 作業用の `.drawio` ファイル(下の「XML の書き方」)として書く。配置は「描き方のルール」に従う。作業用ファイルと確認用 PNG は、リポジトリの外の一時ディレクトリ(`mktemp -d` で作る)に置く。リポジトリ内にしか書けない環境では `.tmp/` を作ってそこに置く。
5. **PNG に書き出して目で確認する**(下の「書き出し」)。次をすべて満たすまで直す:
   - 無地の四角(アイコン名の誤り)が無い
   - ラベル同士・ラベルと線が重なっていない、枠から要素がはみ出していない
   - 線がアイコンや他のラベルを貫通していない
   - 線同士の交差が少ない(目安は10か所まで。同じ元から出た幹と枝の分岐は交差に数えない)。超えるなら「線を交差させない配置」に戻って配置を見直し、それでも減らなければ図を分ける
   - 線ラベルが枠の線や他の線にかかっていない
   - 手順2の表の要素と接続が、まとめたものを除きすべて載っている
6. **`.drawio.svg` に書き出し、一時ディレクトリごと消す**(作業用の `.drawio`、確認用 PNG、生成に使ったスクリプトを含む)。`.drawio.svg` だけを正として残す(2つ残すと食い違う)。削除は、変数を使わず実際のパスを書いた単独のコマンドで行う。拒否されたら回避せず、残ったパスを報告する。
7. **ドキュメントに反映する。** `docs/architecture.md` があれば図を貼り(`![アーキテクチャ図](architecture.drawio.svg)`)、要素ごとの役割と接続の説明を図と一致させる。無ければ作らず、報告で「説明文書も作れる」と提案する。
8. **報告する。** 出力ファイル、手順2の表(要素と接続)、まとめた・省いた要素とその理由、「未確認」として描かなかったもの、「根拠が弱い」まま描いたものを伝える。

## 描き方のルール(新規作成時)

- **流れは左から右。** 呼び出してくる側(利用者・送信元の外部システム)を左、入口(CloudFront / API Gateway)→ 処理(Lambda / ECS)→ データストアの順に右へ並べる。こちらから呼び出す外部システム(決済 API など)は枠の外の右側に置く。
- **枠**: システム全体を AWS Cloud の枠で囲み、枠のラベルをシステム名にする。別アカウント・別システム(認証基盤、共通基盤など)は別の AWS Cloud 枠にする。別枠は、こちらへ送ってくる側なら左、こちらから呼ぶ側なら右に置く(同じシステムが両方の役割を持つなら、同名の枠を左右に分けてよい)。リージョン枠は複数リージョンにまたがるときだけ、VPC・サブネット枠は VPC 内に置くリソースがあるときだけ描く。
- **ラベル**: `サービス名` の下に `(役割)` を付ける(例: `Lambda` / `(API)`、`S3` / `(フロントエンド格納)`)。同じサービスが複数あるなら役割は必須。1行は全角10文字程度まで。まとめた要素は3行まで使ってよい(その下の段は1段あける)。
- **横断サービス**(CloudWatch / IAM / WAF / ACM / Route 53 / KMS / Secrets Manager など、特定の要素ではなく全体に関わるもの)は枠の右端に縦一列に並べ、線を引かない。ただし手順2の表に接続があるもの(例: DLQ → CloudWatch アラーム → SNS)は横断サービスとして扱わず、通常の要素として流れの中に置いて線を引く。ログ・トレース(CloudWatch Logs、X-Ray)は IaC に明示の定義があれば横断サービスとして載せる。枠の右に別枠や外部システムがあって線が右へ抜けるときは、横断サービスを枠の下端に横一列に並べる(線が横断サービスの列を貫かないようにする。最下段の流れのすぐ次の段に、間隔 120 で並べる。最下段の下を通る線があるときだけ、もう1段あける)。別枠の中の横断的な要素(暗号鍵の KMS など)も、線なしでその枠の中に置く。
- **線**: 直角の折れ線。矢印は呼び出す側から呼ばれる側へ向ける(読み取りも Lambda → S3 の向き。バケット間のコピーを Lambda が指示するなら、Lambda から両方のバケットへ1本ずつ)。同じ2要素間の読み書きは1本にまとめ、応答の戻り線は描かない。線のラベルは、向きだけでは伝わらないときに限る(例: `署名付きURL`、`レプリケーション`)。
- **線を交差させない配置**(XML を書く前に決める):
  - 1つの流れ(配信、API、非同期処理、バッチなど)に1行を割り当て、流れの中は左から右へ並べる。同じ入口から呼ばれても接続先が違う処理(認可用の Lambda など)は別の行にしてよい。
  - 利用者が署名付き URL などで直接つなぐ S3 は、データストアでも入口の列(左端)に置く。その S3 へ向かう Lambda の矢印は左向きになってよい。
  - 利用者が2種類いるときは、それぞれ専用の行を上と下に、共用の行を中央に置き、利用者も同じ高さに置く。利用者ごとの幹は 20 以上ずらす。
  - DLQ のように本流から外れる要素は、キューの次の行の1列右に置き、キューの右辺から出した線を上から入れる。DLQ だけの行が2つ以上できて縦に間延びするとき、または DLQ が他の線の通り道を塞ぐときは、キューと1つにまとめてよい(ラベルは `SQS` / `(uplink・DLQ付き)` のようにする)。
  - 複数の流れから使われる要素(共有の DynamoDB や S3)は、それを使う行に隣り合う位置に置く。線の多い要素どうしを離さない。
  - 行の順序は、利用者や別枠との線が他の行をまたがないように決める(利用者が直接つなぐ要素の行を利用者の近くへ、別枠とつながる行を別枠の近くへ)。別枠の中の要素は、つながる相手の行と同じ高さ・同じ順に並べる。枠と別枠の間は、通る線の本数 × 20 に余白を足した幅をあける。
  - 同じ元から同じ種類の先へ行く線(1つの Lambda から複数の DynamoDB、利用者から複数の S3 など)は、同じ出口から出して幹を共有し、先の手前で枝分かれさせる。幹を共有してよいのは同じ元の線だけで、元が違う線は重ねない(20 以上離して並走させる)。元が違う線が同じ先に入るときは、入口を分ける(`entryY=0.25` と `0.75` など)。
  - 行間・列間に線を通すときは、線どうしを 20 以上離す。3本以上通るなら行間を1段ぶん広げる。行間の通路は、上の段のラベルより下(アイコンの上端から 110 以降)を使う。
- **間隔**: アイコンは 60×60。横は 200、縦は 160 の間隔で格子に置く(下にラベル2行ぶんの余白が要る)。枠の内側は上 50・左右下 40 以上あける。座標は 10 の倍数にする。
- **色**: アイコンの色は AWS のカテゴリ色に従う(下の表)。線と枠は `#232F3E`。

## XML の書き方

ファイル全体の骨組み(圧縮しない素の XML で書く):

```xml
<mxfile>
  <diagram id="arch" name="architecture">
    <mxGraphModel grid="0" page="0" background="#FFFFFF">
      <root>
        <mxCell id="0"/>
        <mxCell id="1" parent="0"/>
        <!-- ここに枠・アイコン・線を並べる -->
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

**枠(AWS Cloud)**。リージョン枠は `grIcon=mxgraph.aws4.group_region;strokeColor=#00A4A6;fontColor=#147EBA;dashed=1;`、VPC 枠は `grIcon=mxgraph.aws4.group_vpc2;strokeColor=#8C4FFF;fontColor=#AAB7B8;` に差し替える:

```xml
<mxCell id="cloud" value="注文管理システム" style="points=[[0,0],[0.25,0],[0.5,0],[0.75,0],[1,0],[1,0.25],[1,0.5],[1,0.75],[1,1],[0.75,1],[0.5,1],[0.25,1],[0,1],[0,0.75],[0,0.5],[0,0.25]];outlineConnect=0;gradientColor=none;html=1;whiteSpace=wrap;fontSize=12;fontStyle=0;container=1;pointerEvents=0;collapsible=0;recursiveResize=0;shape=mxgraph.aws4.group;grIcon=mxgraph.aws4.group_aws_cloud_alt;strokeColor=#232F3E;fillColor=none;verticalAlign=top;align=left;spacingLeft=30;fontColor=#232F3E;dashed=0;" vertex="1" parent="1">
  <mxGeometry x="200" y="40" width="900" height="520" as="geometry"/>
</mxCell>
```

**AWS サービスのアイコン**。`fillColor` と `resIcon` だけを下の表に従って差し替える:

```xml
<mxCell id="fn-api" value="Lambda&lt;br&gt;(API)" style="sketch=0;points=[[0,0,0],[0.25,0,0],[0.5,0,0],[0.75,0,0],[1,0,0],[0,1,0],[0.25,1,0],[0.5,1,0],[0.75,1,0],[1,1,0],[0,0.25,0],[0,0.5,0],[0,0.75,0],[1,0.25,0],[1,0.5,0],[1,0.75,0]];outlineConnect=0;fontColor=#232F3E;fillColor=#ED7100;strokeColor=#ffffff;dashed=0;verticalLabelPosition=bottom;verticalAlign=top;align=center;html=1;fontSize=12;fontStyle=0;aspect=fixed;shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.lambda;" vertex="1" parent="cloud">
  <mxGeometry x="260" y="260" width="60" height="60" as="geometry"/>
</mxCell>
```

**利用者・外部のアイコン**(AWS サービスではないもの)。`shape` を差し替える — `mxgraph.aws4.users`(利用者)/ `user` / `client`(PC ブラウザ)/ `mobile_client`(スマホ・タブレット)/ `internet_alt1`(インターネット・外部 SaaS)/ `traditional_server`(オンプレ・外部サーバー)/ `sensor`(IoT デバイス)/ `generic_database`(外部 DB):

```xml
<mxCell id="user" value="利用者&lt;br&gt;(ブラウザ)" style="sketch=0;outlineConnect=0;fontColor=#232F3E;gradientColor=none;fillColor=#232F3E;strokeColor=none;dashed=0;verticalLabelPosition=bottom;verticalAlign=top;align=center;html=1;fontSize=12;fontStyle=0;aspect=fixed;pointerEvents=1;shape=mxgraph.aws4.client;" vertex="1" parent="1">
  <mxGeometry x="40" y="200" width="60" height="60" as="geometry"/>
</mxCell>
```

**線**。ラベルが要るときだけ `value` を付ける:

```xml
<mxCell id="e-api-fn" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeColor=#232F3E;endArrow=classic;fontSize=10;labelBackgroundColor=default;" edge="1" parent="1" source="apigw" target="fn-api">
  <mxGeometry relative="1" as="geometry"/>
</mxCell>
```

押さえどころ:

- `id` は図の中で一意にする。意味の分かる名前にする(`fn-api`、`s3-web`)と線の `source` / `target` を書き間違えにくい。
- 枠の中に置く要素は `parent` を枠の `id` にする。その座標は**枠の左上からの相対値**になる。
- 線は枠をまたぐ場合も含めてすべて `parent="1"` で書く。
- `value` の改行は `&lt;br&gt;`。`&` `<` `>` `"` は `&amp;` `&lt;` `&gt;` `&quot;` に置き換える。
- 1つの要素から複数の線が出入りして重なるときは、線の style に出口・入口を足して分ける(`exitX=1;exitY=0.25;` / `entryX=0;entryY=0.75;` — 0〜1 の相対位置)。
- ラベルはアイコンの下に付くので、線はアイコンの左右か上から出入りさせる(下から出すと自分のラベルを貫通する)。下の段へ行く線は、左右から出して経由点で回す。
- 線が他の要素を貫通するときは、経由点を指定して迂回させる。`<mxGeometry relative="1" as="geometry"/>` を次の形にする(座標は図全体の絶対値):

  ```xml
  <mxGeometry relative="1" as="geometry">
    <Array as="points"><mxPoint x="160" y="700"/><mxPoint x="160" y="240"/></Array>
  </mxGeometry>
  ```
- 線ラベルは線の中点に付く。縦の区間や他の線の近くに乗るときは、`<mxGeometry x="-0.6" relative="1" as="geometry">` のように `x`(-1 = 線の始点側 〜 1 = 終点側)で水平な区間へ動かす。経由点の多い線は、最後の水平区間に乗る 0.7〜0.9 を目安に置き、PNG で位置を確かめる。枠の線にかかる位置は避ける。
- 利用者・外部のアイコンは正方形でないものがあり(`internet_alt1` など)、60×60 の枠より小さく描かれる。出口・入口を指定した線に段差が出たら、指定を外して自動に任せる。

## アイコン名と色

`resIcon=mxgraph.aws4.<名前>`。**名前を間違えると無地の四角になる**(エラーにはならない)ので、表に無いサービスは推測した名前で書き出して確認する(draw.io の名前は旧称のままのことがある)。

| カテゴリ | `fillColor` | `<名前>` |
| --- | --- | --- |
| コンピュート | `#ED7100` | `lambda` `ec2` `ecs` `fargate` `ecr` `batch` `app_runner` |
| ストレージ | `#7AA116` | `s3` `elastic_file_system` `backup` |
| データベース | `#C925D1` | `dynamodb` `aurora` `rds` `elasticache` |
| ネットワーク・配信 | `#8C4FFF` | `cloudfront` `route_53` `api_gateway` `elastic_load_balancing` `vpc` |
| アプリケーション統合 | `#E7157B` | `sqs` `sns` `eventbridge` `step_functions` `appsync` |
| 管理・監視 | `#E7157B` | `cloudwatch` `cloudformation` `systems_manager` `cloudtrail` `xray` |
| セキュリティ・認証 | `#DD344C` | `cognito` `waf` `identity_and_access_management` `certificate_manager` `shield` `secrets_manager` `key_management_service` |
| IoT | `#7AA116` | `iot_core` |
| 分析 | `#8C4FFF` | `kinesis` `kinesis_data_firehose` `athena` `glue` `elasticsearch_service`(OpenSearch) |
| その他 | — | `simple_email_service`(`#DD344C`)`bedrock` `sagemaker`(`#01A88D`)`amplify`(`#DD344C`)`codepipeline`(`#C925D1`) |

## 書き出し(draw.io デスクトップ版の CLI)

実行ファイルは `drawio`(PATH にある場合)、macOS では `/Applications/draw.io.app/Contents/MacOS/draw.io`。以下 `drawio` と書く。

```sh
# 確認用 PNG(作業用の一時ディレクトリに出す)
drawio -x -f png -b 10 -o <一時ディレクトリ>/preview.png <作業用>.drawio

# 成果物: 図データを埋め込んだ SVG(-e が埋め込みの指定。忘れると draw.io で再編集できない)
drawio -x -f svg -e -b 10 --theme light -o docs/architecture.drawio.svg <作業用>.drawio

# 白背景で書き出せたことを確かめる(1 が出れば良い)
grep -c '<svg [^>]*background-color: #FFFFFF;' docs/architecture.drawio.svg
```

**背景は白で書き出す。** 白くなる条件は2つで、どちらが欠けても、ダークモードの画面(エディタのプレビュー、GitHub、draw.io)で背景が黒く見える図になる:

- 作業用ファイルの `<mxGraphModel>` に `background="#FFFFFF"` がある(無いと透明で書き出される)。
- 書き出しに `--theme light` を付ける(無いと、見る側の画面設定に合わせて色が反転する SVG になる)。`--theme` を知らない古い draw.io では `--svg-theme light` と書く。

確認の `grep` が 0 のときは、まず `<mxGraphModel>` の `background` を確かめて書き出し直す。それでも 0 なら(古い draw.io は `background` があっても透明で書き出す)、次の置き換えで白にする。書き出した SVG に手を入れてよいのは、この置き換えだけ:

```sh
sed -i.bak 's/background: transparent; background-color: transparent;/background: #FFFFFF; background-color: #FFFFFF;/' docs/architecture.drawio.svg && rm docs/architecture.drawio.svg.bak
```

**CLI が無い場合**: 無断でインストールしない。`.drawio` ファイルを成果物として残し、(1) 目視確認ができていないこと、(2) draw.io で開いて「ファイル → 形式を指定してエクスポート → SVG」で「ダイアグラムのコピーを含める」を有効にして書き出せば `.drawio.svg` になること、(3) デスクトップ版を入れれば自動化できること(macOS: `brew install --cask drawio`)を報告する。

## 既存の図を更新する

`.drawio.svg` をテキストとして直接編集しない(埋め込まれた図データと SVG の見た目が食い違う)。

```sh
# 1. 図データを作業用ファイルに取り出す
drawio -x -f xml -u -o <一時ディレクトリ>/work.drawio docs/architecture.drawio.svg
# 2. work.drawio を編集する(既存要素の style をコピーして増やす。既存の id・座標・色は必要な箇所以外変えない)
# 3. PNG で確認してから、「書き出し」の成果物のコマンド(SVG 書き出し → 白背景の確認)で同じパスへ上書きする
```

- 取り出した `<mxGraphModel>` に `background` 属性が無ければ `background="#FFFFFF"` を足す(既存の書き方を踏襲する決まりの例外。無いままだと透明で書き出され、ダークモードの画面で背景が黒くなる)。既に `background` があれば、その色のままにする。

- 変更は実装との差分に限る。手順2の表と既存の図を突き合わせ、**追加・削除・接続変更**の一覧を先に作ってから編集する(一覧は報告に含める)。
- 図にあって実装に根拠が見つからない要素は、勝手に消さず報告に挙げる(別リポジトリ・別アカウントのリソースかもしれない)。説明文書の該当記述(要素・接続とも)も消さず、「実装に根拠が見つからない(要確認)」と注記する。説明文書は既存の構成を保ち、記述の追加・修正にとどめる。
- **追加する要素は既存の書き方に合わせる**: アイコンの大きさ・間隔・ラベルの表記(括弧の全角・半角など)・線の style・`id` の付け方(連番なら続きの番号)。「描き方のルール」と食い違うときは既存の図を優先する。既存の線の style で描けない線(経由点が要る線など)に限り、「XML の書き方」の線の style を既存の色・太さに合わせて使う。
- 表記が既存の図の中で不統一なら、同じサービスの既存要素に合わせる。同じサービスが無ければ多数派に合わせる。
- まとめ方の粒度も既存を保つ(既存が `Lambda (API)` 1つなら、手順3に従って分け直さない)。
- 置き場所が無いときは枠を右か下に広げて置く。既存要素は動かさない。線なしで置かれていた既存要素に接続が生じたときは、その要素をそのまま使って線を足す。
- 手順5の確認は今回追加・変更した部分に適用する。元からあった崩れ(ラベルの重なりなど)は直さず、報告に挙げる。
- 取り出した XML が大きいとき(画像を埋め込んだ図は数百 KB になる)は、全文を読まずに `id=` や `value=` で検索して必要な要素だけを見る。

対象・要望(あれば): $ARGUMENTS
