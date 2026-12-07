# 作业 1　基于 TuGraph 的电影图数据库实验

[HTML 预览](./%E4%BD%9C%E4%B8%9A1_%E6%9C%AC%E5%9C%B0%E9%A2%84%E8%A7%88.html)

本实验使用 TuGraph 4.5.0 构建电影图数据库，以人物和电影为节点，以制作关系为有向边。使用 Cypher 完成数据的增删改查，并按电影统计参与制作的人数。[完整 Cypher 代码](./作业1_增删改查与聚合查询.cypher)

## 1. 部署并登录 TuGraph

安装并启动 Docker Desktop，执行 `docker version` 验证客户端与服务端的连接。随后拉取 TuGraph 4.5.0 镜像并创建共享目录。

```bash
docker version
docker pull --platform linux/amd64 tugraph/tugraph-runtime-centos7:4.5.0
mkdir -p "$HOME/tugraph-homework/files"
ls -ld "$HOME/tugraph-homework/files"
```

**图 1–2　镜像下载与共享目录**

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE1_%E4%B8%8B%E8%BD%BDTuGraph%204.5.0%E9%95%9C%E5%83%8F.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE1_%E4%B8%8B%E8%BD%BDTuGraph%204.5.0%E9%95%9C%E5%83%8F.png" width="700" alt="图 1　下载 TuGraph 4.5.0 镜像"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE1_%E4%B8%8B%E8%BD%BDTuGraph%204.5.0%E9%95%9C%E5%83%8F.png?raw=true">图 1　下载 TuGraph 4.5.0 镜像</a></sub>
</p>

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE2_%E5%88%9B%E5%BB%BA%E6%9C%AC%E5%9C%B0%E4%BD%9C%E4%B8%9A%E5%85%B1%E4%BA%AB%E6%96%87%E4%BB%B6%E5%A4%B9.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE2_%E5%88%9B%E5%BB%BA%E6%9C%AC%E5%9C%B0%E4%BD%9C%E4%B8%9A%E5%85%B1%E4%BA%AB%E6%96%87%E4%BB%B6%E5%A4%B9.png" width="620" alt="图 2　创建本地共享目录"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE2_%E5%88%9B%E5%BB%BA%E6%9C%AC%E5%9C%B0%E4%BD%9C%E4%B8%9A%E5%85%B1%E4%BA%AB%E6%96%87%E4%BB%B6%E5%A4%B9.png?raw=true">图 2　创建本地共享目录</a></sub>
</p>

启动容器时，将本地作业目录挂载到 `/mnt`，将数据库保存在 Docker 数据卷 `tugraph-hw1-data` 中。端口 `7070` 用于访问网页，`7687` 用于 Bolt 连接。执行 `docker ps` 后，容器状态显示为 `Up`。

```bash
docker run -d --name tugraph-hw1 \
  --platform linux/amd64 \
  -p 127.0.0.1:7070:7070 \
  -p 127.0.0.1:7687:7687 \
  -v "$HOME/tugraph-homework/files:/mnt" \
  -v tugraph-hw1-data:/var/lib/lgraph/data \
  tugraph/tugraph-runtime-centos7:4.5.0

docker ps --filter name=tugraph-hw1
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE3_TuGraph%E5%AE%B9%E5%99%A8%E5%90%AF%E5%8A%A8%E4%B8%8E%E8%BF%90%E8%A1%8C%E7%8A%B6%E6%80%81.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE3_TuGraph%E5%AE%B9%E5%99%A8%E5%90%AF%E5%8A%A8%E4%B8%8E%E8%BF%90%E8%A1%8C%E7%8A%B6%E6%80%81.png" width="790" alt="图 3　容器启动命令、运行状态与端口映射"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE3_TuGraph%E5%AE%B9%E5%99%A8%E5%90%AF%E5%8A%A8%E4%B8%8E%E8%BF%90%E8%A1%8C%E7%8A%B6%E6%80%81.png?raw=true">图 3　容器启动命令、运行状态与端口映射</a></sub>
</p>

在浏览器打开 `http://127.0.0.1:7070`，填写数据库连接地址 `bolt://127.0.0.1:7687`，使用 `admin` 账号登录，进入图项目主页。

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE4_TuGraph%E7%B3%BB%E7%BB%9F%E7%99%BB%E5%BD%95%E9%A1%B5%E9%9D%A2.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE4_TuGraph%E7%B3%BB%E7%BB%9F%E7%99%BB%E5%BD%95%E9%A1%B5%E9%9D%A2.png" width="670" alt="图 4　TuGraph 本地登录页面"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE4_TuGraph%E7%B3%BB%E7%BB%9F%E7%99%BB%E5%BD%95%E9%A1%B5%E9%9D%A2.png?raw=true">图 4　TuGraph 本地登录页面</a></sub>
</p>

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE5_%E7%99%BB%E5%BD%95%E6%88%90%E5%8A%9F%E5%90%8E%E7%9A%84%E5%9B%BE%E9%A1%B9%E7%9B%AE%E4%B8%BB%E9%A1%B5.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE5_%E7%99%BB%E5%BD%95%E6%88%90%E5%8A%9F%E5%90%8E%E7%9A%84%E5%9B%BE%E9%A1%B9%E7%9B%AE%E4%B8%BB%E9%A1%B5.png" width="710" alt="图 5　以管理员账号登录后的图项目主页"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE5_%E7%99%BB%E5%BD%95%E6%88%90%E5%8A%9F%E5%90%8E%E7%9A%84%E5%9B%BE%E9%A1%B9%E7%9B%AE%E4%B8%BB%E9%A1%B5.png?raw=true">图 5　以管理员账号登录后的图项目主页</a></sub>
</p>

## 2. 定义模型、导入数据并完成增删改查

### 2.1 图模型与数据导入

在「图构建」中创建两类点 `person`、`movie` 和一类有向边 `produce`。两类点分别以自己的 `id` 为主键，一条 `(person)-[:produce]->(movie)` 边表示该人物参与制作该电影。

| 数据文件 | 导入对象 | 字段与映射 |
| --- | --- | --- |
| `person.csv` | 人物点 `person` | `id`、`born` 为整数，`name`、`poster_image` 为字符串 |
| `movie.csv` | 电影点 `movie` | 本次查询使用 `id`、`duration` 两个整数字段，以及 `title`、`tagline` 两个字符串字段 |
| `produce.csv` | 制作边 `produce` | 第一列 `SRC_ID` 对应 `person.id`，第二列 `DST_ID` 对应 `movie.id` |

先导入人物点和电影点，再导入制作边。两份点文件开头各有两行标签和字段说明，导入时跳过这两行。`produce.csv` 首行即为数据，从第 0 行开始读取。例如，首行 `13,130` 表示人物 13 参与制作电影 130。

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE6_%E4%BA%BA%E7%89%A9%E4%B8%8E%E7%94%B5%E5%BD%B1%E7%9A%84%E6%A8%A1%E5%9E%8B%E5%AE%9A%E4%B9%89.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE6_%E4%BA%BA%E7%89%A9%E4%B8%8E%E7%94%B5%E5%BD%B1%E7%9A%84%E6%A8%A1%E5%9E%8B%E5%AE%9A%E4%B9%89.png" width="300" alt="图 6　人物与电影之间的制作关系模型"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE6_%E4%BA%BA%E7%89%A9%E4%B8%8E%E7%94%B5%E5%BD%B1%E7%9A%84%E6%A8%A1%E5%9E%8B%E5%AE%9A%E4%B9%89.png?raw=true">图 6　人物与电影之间的制作关系模型</a></sub>
</p>

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE7_produce%E8%BE%B9%E6%95%B0%E6%8D%AE%E5%AF%BC%E5%85%A5%E6%98%A0%E5%B0%84.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE7_produce%E8%BE%B9%E6%95%B0%E6%8D%AE%E5%AF%BC%E5%85%A5%E6%98%A0%E5%B0%84.png" width="490" alt="图 7　produce.csv 的起点和终点映射"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE7_produce%E8%BE%B9%E6%95%B0%E6%8D%AE%E5%AF%BC%E5%85%A5%E6%98%A0%E5%B0%84.png?raw=true">图 7　produce.csv 的起点和终点映射</a></sub>
</p>

### 2.2 查询人物与电影的制作关系

沿 `produce` 边查询 Peter Jackson 参与制作的电影，对片名去重后排序。结果包含《指环王》三部曲。对其中的《王者归来》查询完整路径，还可核对人物主键 `664` 与电影主键 `641`。

```cypher
MATCH (p:person {name: 'Peter Jackson'})-[:produce]->(m:movie)
RETURN DISTINCT m.title AS title
ORDER BY title;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE13_PeterJackson%E5%8F%82%E4%B8%8E%E5%88%B6%E4%BD%9C%E7%9A%84%E7%94%B5%E5%BD%B1.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE13_PeterJackson%E5%8F%82%E4%B8%8E%E5%88%B6%E4%BD%9C%E7%9A%84%E7%94%B5%E5%BD%B1.png" width="515" alt="图 13　Peter Jackson 参与制作的三部电影"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE13_PeterJackson%E5%8F%82%E4%B8%8E%E5%88%B6%E4%BD%9C%E7%9A%84%E7%94%B5%E5%BD%B1.png?raw=true">图 13　Peter Jackson 参与制作的三部电影</a></sub>
</p>

**其他基础查询及运行截图（图 8–12、14）**

```cypher
// 图 8　查询所有节点
MATCH (n) RETURN n;

// 图 9　仅查询人物节点
MATCH (p:person) RETURN p;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE8_%E6%9F%A5%E8%AF%A2%E6%89%80%E6%9C%89%E8%8A%82%E7%82%B9.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE8_%E6%9F%A5%E8%AF%A2%E6%89%80%E6%9C%89%E8%8A%82%E7%82%B9.png" width="695" alt="图 8　查询全部节点（部分结果）"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE8_%E6%9F%A5%E8%AF%A2%E6%89%80%E6%9C%89%E8%8A%82%E7%82%B9.png?raw=true">图 8　查询全部节点（部分结果）</a></sub>
</p>

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE9_%E6%9F%A5%E8%AF%A2person%E8%8A%82%E7%82%B9.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE9_%E6%9F%A5%E8%AF%A2person%E8%8A%82%E7%82%B9.png" width="675" alt="图 9　按 person 标签查询（部分结果）"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE9_%E6%9F%A5%E8%AF%A2person%E8%8A%82%E7%82%B9.png?raw=true">图 9　按 person 标签查询（部分结果）</a></sub>
</p>

```cypher
// 图 10　按姓名查询人物
MATCH (p:person {name: 'Martin Scorsese'}) RETURN p;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE10_%E6%8C%89%E5%A7%93%E5%90%8D%E6%9F%A5%E8%AF%A2MartinScorsese.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE10_%E6%8C%89%E5%A7%93%E5%90%8D%E6%9F%A5%E8%AF%A2MartinScorsese.png" width="730" alt="图 10　按姓名查询 Martin Scorsese"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE10_%E6%8C%89%E5%A7%93%E5%90%8D%E6%9F%A5%E8%AF%A2MartinScorsese.png?raw=true">图 10　按姓名查询 Martin Scorsese</a></sub>
</p>

```cypher
// 图 11　匹配有向关系
MATCH path = (a)-[r]->(b) RETURN path;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE11_%E4%BA%BA%E7%89%A9%E4%B8%8E%E7%94%B5%E5%BD%B1%E7%9A%84%E5%85%B3%E7%B3%BB%E8%B7%AF%E5%BE%84.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE11_%E4%BA%BA%E7%89%A9%E4%B8%8E%E7%94%B5%E5%BD%B1%E7%9A%84%E5%85%B3%E7%B3%BB%E8%B7%AF%E5%BE%84.png" width="675" alt="图 11　从人物到电影的有向路径"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE11_%E4%BA%BA%E7%89%A9%E4%B8%8E%E7%94%B5%E5%BD%B1%E7%9A%84%E5%85%B3%E7%B3%BB%E8%B7%AF%E5%BE%84.png?raw=true">图 11　从人物到电影的有向路径</a></sub>
</p>

```cypher
// 图 12　查询与《王者归来》有关的制作路径
MATCH path = (:person)-[:produce]->(:movie {title: 'The Lord of the Rings: The Return of the King'})
RETURN path;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE12_%E7%8E%8B%E8%80%85%E5%BD%92%E6%9D%A5%E7%9A%84%E5%88%B6%E4%BD%9C%E5%85%B3%E7%B3%BB.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE12_%E7%8E%8B%E8%80%85%E5%BD%92%E6%9D%A5%E7%9A%84%E5%88%B6%E4%BD%9C%E5%85%B3%E7%B3%BB.png" width="690" alt="图 12　Peter Jackson 与《指环王：王者归来》的制作关系"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE12_%E7%8E%8B%E8%80%85%E5%BD%92%E6%9D%A5%E7%9A%84%E5%88%B6%E4%BD%9C%E5%85%B3%E7%B3%BB.png?raw=true">图 12　Peter Jackson 与《指环王：王者归来》的制作关系</a></sub>
</p>

```cypher
// 图 14　按片名前缀查询电影
MATCH (m:movie)
WHERE m.title STARTS WITH 'The Lord of the Rings'
RETURN m.title AS title
ORDER BY title;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE14_%E6%8C%89%E7%89%87%E5%90%8D%E5%89%8D%E7%BC%80%E6%9F%A5%E8%AF%A2%E6%8C%87%E7%8E%AF%E7%8E%8B%E7%B3%BB%E5%88%97.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE14_%E6%8C%89%E7%89%87%E5%90%8D%E5%89%8D%E7%BC%80%E6%9F%A5%E8%AF%A2%E6%8C%87%E7%8E%AF%E7%8E%8B%E7%B3%BB%E5%88%97.png" width="515" alt="图 14　按片名前缀查询《指环王》系列"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE14_%E6%8C%89%E7%89%87%E5%90%8D%E5%89%8D%E7%BC%80%E6%9F%A5%E8%AF%A2%E6%8C%87%E7%8E%AF%E7%8E%8B%E7%B3%BB%E5%88%97.png?raw=true">图 14　按片名前缀查询《指环王》系列</a></sub>
</p>

### 2.3 新增人物、电影和制作关系

创建人物 James Wan（主键 `10000`）及电影《速度与激情 7》（主键 `10001`），再按两个主键建立制作关系。电影的宣传语和片长使用实验示例值。以下语句依次执行。

```cypher
CREATE (p:person {id: 10000, name: 'James Wan', born: 1977})
RETURN p;

CREATE (m:movie {id: 10001, title: 'Fast & Furious 7', tagline: 'Homework demo', duration: 137})
RETURN m;

MATCH (p:person {id: 10000}), (m:movie {id: 10001})
CREATE (p)-[r:produce]->(m)
RETURN p, r, m;
```

**图 15–16　两个节点的创建结果**

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE15_%E5%88%9B%E5%BB%BAJamesWan%E4%BA%BA%E7%89%A9%E8%8A%82%E7%82%B9.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE15_%E5%88%9B%E5%BB%BAJamesWan%E4%BA%BA%E7%89%A9%E8%8A%82%E7%82%B9.png" width="305" alt="图 15　新建 James Wan 人物节点"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE15_%E5%88%9B%E5%BB%BAJamesWan%E4%BA%BA%E7%89%A9%E8%8A%82%E7%82%B9.png?raw=true">图 15　新建 James Wan 人物节点</a></sub>
</p>

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE16_%E5%88%9B%E5%BB%BA%E9%80%9F%E5%BA%A6%E4%B8%8E%E6%BF%80%E6%83%857%E7%94%B5%E5%BD%B1%E8%8A%82%E7%82%B9.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE16_%E5%88%9B%E5%BB%BA%E9%80%9F%E5%BA%A6%E4%B8%8E%E6%BF%80%E6%83%857%E7%94%B5%E5%BD%B1%E8%8A%82%E7%82%B9.png" width="330" alt="图 16　新建《速度与激情 7》电影节点"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE16_%E5%88%9B%E5%BB%BA%E9%80%9F%E5%BA%A6%E4%B8%8E%E6%BF%80%E6%83%857%E7%94%B5%E5%BD%B1%E8%8A%82%E7%82%B9.png?raw=true">图 16　新建《速度与激情 7》电影节点</a></sub>
</p>

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE17_%E5%BB%BA%E7%AB%8Bproduce%E5%88%B6%E4%BD%9C%E5%85%B3%E7%B3%BB.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE17_%E5%BB%BA%E7%AB%8Bproduce%E5%88%B6%E4%BD%9C%E5%85%B3%E7%B3%BB.png" width="730" alt="图 17　James Wan 与《速度与激情 7》之间的 produce 边"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE17_%E5%BB%BA%E7%AB%8Bproduce%E5%88%B6%E4%BD%9C%E5%85%B3%E7%B3%BB.png?raw=true">图 17　James Wan 与《速度与激情 7》之间的 produce 边</a></sub>
</p>

### 2.4 修改属性与删除节点

先用 `SET` 将人物的 `poster_image` 设为实验文本，再用 `REMOVE` 清除该属性值。两次查询都返回 James Wan，图片字段的值由 `this is an image` 变为 `null`。

```cypher
MATCH (p:person {id: 10000})
SET p.poster_image = 'this is an image'
RETURN p.name AS name, p.poster_image AS poster_image;

MATCH (p:person {id: 10000})
REMOVE p.poster_image
RETURN p.name AS name, p.poster_image AS poster_image;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE18_%E8%AE%BE%E7%BD%AE%E4%BA%BA%E7%89%A9%E5%9B%BE%E7%89%87%E5%B1%9E%E6%80%A7.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE18_%E8%AE%BE%E7%BD%AE%E4%BA%BA%E7%89%A9%E5%9B%BE%E7%89%87%E5%B1%9E%E6%80%A7.png" width="585" alt="图 18　设置人物图片字段后的值"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE18_%E8%AE%BE%E7%BD%AE%E4%BA%BA%E7%89%A9%E5%9B%BE%E7%89%87%E5%B1%9E%E6%80%A7.png?raw=true">图 18　设置人物图片字段后的值</a></sub>
</p>

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE19_%E6%B8%85%E9%99%A4%E4%BA%BA%E7%89%A9%E5%9B%BE%E7%89%87%E5%B1%9E%E6%80%A7.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE19_%E6%B8%85%E9%99%A4%E4%BA%BA%E7%89%A9%E5%9B%BE%E7%89%87%E5%B1%9E%E6%80%A7.png" width="585" alt="图 19　清除图片字段后返回空值"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE19_%E6%B8%85%E9%99%A4%E4%BA%BA%E7%89%A9%E5%9B%BE%E7%89%87%E5%B1%9E%E6%80%A7.png?raw=true">图 19　清除图片字段后返回空值</a></sub>
</p>

按主键和姓名定位实验创建的人物，执行删除，再按主键统计剩余节点数。系统报告删除 1 个节点和 1 条边，复查结果为 0。

```cypher
MATCH (p:person {id: 10000})
WHERE p.name = 'James Wan'
DELETE p;

MATCH (p:person {id: 10000})
RETURN count(p) AS remaining;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE20_%E5%88%A0%E9%99%A4%E4%BA%BA%E7%89%A9%E8%8A%82%E7%82%B9%E5%8F%8A%E5%85%B3%E8%81%94%E8%BE%B9.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE20_%E5%88%A0%E9%99%A4%E4%BA%BA%E7%89%A9%E8%8A%82%E7%82%B9%E5%8F%8A%E5%85%B3%E8%81%94%E8%BE%B9.png" width="520" alt="图 20　删除一个人物节点及其一条关联边"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE20_%E5%88%A0%E9%99%A4%E4%BA%BA%E7%89%A9%E8%8A%82%E7%82%B9%E5%8F%8A%E5%85%B3%E8%81%94%E8%BE%B9.png?raw=true">图 20　删除一个人物节点及其一条关联边</a></sub>
</p>

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE21_%E9%AA%8C%E8%AF%81%E4%BA%BA%E7%89%A9%E8%8A%82%E7%82%B9%E5%B7%B2%E5%88%A0%E9%99%A4.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE21_%E9%AA%8C%E8%AF%81%E4%BA%BA%E7%89%A9%E8%8A%82%E7%82%B9%E5%B7%B2%E5%88%A0%E9%99%A4.png" width="280" alt="图 21　按人物主键复查，剩余记录数为 0"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE21_%E9%AA%8C%E8%AF%81%E4%BA%BA%E7%89%A9%E8%8A%82%E7%82%B9%E5%B7%B2%E5%88%A0%E9%99%A4.png?raw=true">图 21　按人物主键复查，剩余记录数为 0</a></sub>
</p>

**课件中的路径、排序与统计查询（图 22–25）**

```cypher
// 图 22　从按出生年估算超过 30 岁的人物出发，匹配一至两跳的路径
MATCH path = (p:person)-[:produce*1..2]-(n)
WHERE 2026 - p.born > 30
RETURN path
LIMIT 20;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE22_%E4%BA%BA%E7%89%A9%E4%B8%8E%E7%94%B5%E5%BD%B1%E7%9A%84%E5%8F%98%E9%95%BF%E8%B7%AF%E5%BE%84%E6%9F%A5%E8%AF%A2.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE22_%E4%BA%BA%E7%89%A9%E4%B8%8E%E7%94%B5%E5%BD%B1%E7%9A%84%E5%8F%98%E9%95%BF%E8%B7%AF%E5%BE%84%E6%9F%A5%E8%AF%A2.png" width="690" alt="图 22　匹配一至两跳的制作关系路径（部分结果）"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE22_%E4%BA%BA%E7%89%A9%E4%B8%8E%E7%94%B5%E5%BD%B1%E7%9A%84%E5%8F%98%E9%95%BF%E8%B7%AF%E5%BE%84%E6%9F%A5%E8%AF%A2.png?raw=true">图 22　匹配一至两跳的制作关系路径（部分结果）</a></sub>
</p>

```cypher
// 图 23　统计操作后的节点总数
MATCH (n) RETURN count(n) AS total;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE23_%E7%BB%9F%E8%AE%A1%E5%9B%BE%E4%B8%AD%E8%8A%82%E7%82%B9%E6%80%BB%E6%95%B0.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE23_%E7%BB%9F%E8%AE%A1%E5%9B%BE%E4%B8%AD%E8%8A%82%E7%82%B9%E6%80%BB%E6%95%B0.png" width="280" alt="图 23　增删操作后的节点总数"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE23_%E7%BB%9F%E8%AE%A1%E5%9B%BE%E4%B8%AD%E8%8A%82%E7%82%B9%E6%80%BB%E6%95%B0.png?raw=true">图 23　增删操作后的节点总数</a></sub>
</p>

```cypher
// 图 24　按出生年份升序排列
MATCH (p:person)
WHERE p.born IS NOT NULL
RETURN p.name AS name, p.born AS birth_year, p.id AS person_id
ORDER BY birth_year ASC, person_id ASC
LIMIT 10;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE24_%E6%8C%89%E5%87%BA%E7%94%9F%E5%B9%B4%E4%BB%BD%E6%8E%92%E5%BA%8F.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE24_%E6%8C%89%E5%87%BA%E7%94%9F%E5%B9%B4%E4%BB%BD%E6%8E%92%E5%BA%8F.png" width="690" alt="图 24　按源数据中的出生年份升序排列（部分结果）"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE24_%E6%8C%89%E5%87%BA%E7%94%9F%E5%B9%B4%E4%BB%BD%E6%8E%92%E5%BA%8F.png?raw=true">图 24　按源数据中的出生年份升序排列（部分结果）</a></sub>
</p>

图 24 中多条记录的出生年为 `1000`，与源文件一致。这些异常值会影响年龄估算和出生年份排名。

```cypher
// 图 25　查询参与制作超过两部电影的人物
MATCH (p:person)-[:produce]->(m:movie)
WITH p.id AS person_id, p.name AS name, count(DISTINCT m.id) AS movieCount
WHERE movieCount > 2
RETURN person_id, name, movieCount
ORDER BY movieCount DESC, person_id ASC
LIMIT 10;
```

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE25_%E5%8F%82%E4%B8%8E%E5%88%B6%E4%BD%9C%E8%B6%85%E8%BF%87%E4%B8%A4%E9%83%A8%E7%94%B5%E5%BD%B1%E7%9A%84%E4%BA%BA%E7%89%A9.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE25_%E5%8F%82%E4%B8%8E%E5%88%B6%E4%BD%9C%E8%B6%85%E8%BF%87%E4%B8%A4%E9%83%A8%E7%94%B5%E5%BD%B1%E7%9A%84%E4%BA%BA%E7%89%A9.png" width="690" alt="图 25　按人物统计参与制作的电影数"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE25_%E5%8F%82%E4%B8%8E%E5%88%B6%E4%BD%9C%E8%B6%85%E8%BF%87%E4%B8%A4%E9%83%A8%E7%94%B5%E5%BD%B1%E7%9A%84%E4%BA%BA%E7%89%A9.png?raw=true">图 25　按人物统计参与制作的电影数</a></sub>
</p>

## 3. 自拟聚合查询：哪些电影至少有三位不同的制作人？

从人物沿 `produce` 边匹配电影，按电影主键和片名分组。每组对人物主键去重计数，同一人物在同一部电影中只计一次。筛选制作人数至少为 3 的电影，按人数降序排列，人数相同时按电影主键升序排列。

```cypher
MATCH (p:person)-[:produce]->(m:movie)
WITH m.id AS movie_id, m.title AS title, count(DISTINCT p.id) AS producer_count
WHERE producer_count >= 3
RETURN movie_id, title, producer_count
ORDER BY producer_count DESC, movie_id ASC;
```

本次数据中共有 **7 部电影**满足条件，每部均关联 **3 位不同的制作人**。其中包括《云图》、《指环王》三部曲和《复仇者联盟》。

<p align="center">
  <a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE26_%E8%87%B3%E5%B0%91%E6%9C%89%E4%B8%89%E4%BD%8D%E5%88%B6%E4%BD%9C%E4%BA%BA%E7%9A%84%E7%94%B5%E5%BD%B1.png?raw=true"><img src="./%E6%88%AA%E5%9B%BE/%E5%9B%BE26_%E8%87%B3%E5%B0%91%E6%9C%89%E4%B8%89%E4%BD%8D%E5%88%B6%E4%BD%9C%E4%BA%BA%E7%9A%84%E7%94%B5%E5%BD%B1.png" width="690" alt="图 26　至少有三位不同制作人的电影及人数"></a><br>
  <sub><a href="./%E6%88%AA%E5%9B%BE/%E5%9B%BE26_%E8%87%B3%E5%B0%91%E6%9C%89%E4%B8%89%E4%BD%8D%E5%88%B6%E4%BD%9C%E4%BA%BA%E7%9A%84%E7%94%B5%E5%BD%B1.png?raw=true">图 26　至少有三位不同制作人的电影及人数</a></sub>
</p>
