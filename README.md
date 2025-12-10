# Japanese Municipality Commuting Flow Data 2020
## 2020年 日本全国市区町村間通勤フローデータ

### データ概要
令和2年国勢調査の従業地・通学地データを加工し、全国の市区町村間の
通勤フロー（Origin-Destination Matrix）を作成したデータセットです。

**各市区町村に対して、どの市区町村へ通勤・通学しているかの人数が集計されています。**

政令指定都市については、区レベルを市レベルに統一しています。

### データ出典
- [「令和2年国勢調査 従業地・通学地による人口・就業状態等集計」（総務省統計局）](https://www.e-stat.go.jp/stat-search/files?page=1&layout=datalist&toukei=00200521&tstat=000001136464&cycle=0&tclass1=000001136469&tclass2val=0)

- [政府統計の総合窓口(e-Stat)](https://www.e-stat.go.jp/)

### ライセンス
このデータセットは、元データ（国勢調査）が政府標準利用規約（第2.0版）
および CC BY 4.0 に準拠しているため、同様のライセンスで公開します。

**License**: CC BY 4.0 (Creative Commons Attribution 4.0 International)

### 利用条件
- 商用利用可能
- 改変可能
- 再配布可能
- 出典を明記（下記参照）

### 処理方法
詳細な処理スクリプトは `code/all_prefs_od.R` ファイルを参照してください。

### データ
- `all_prefs_od.csv`: 全国の市区町村間の通勤フロー（Origin-Destination）
- データは[Google Drive](https://drive.google.com/drive/folders/1VU-0hllt9WRFVjE9kzTGYCgfvf724QGx?usp=sharing)よりダウンロードできます。

### お問い合わせ
ご質問やフィードバックは、[GitHub Issues](https://github.com/yo5uke/commuting_flow/issues)までお願いいたします。
