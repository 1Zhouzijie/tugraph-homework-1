// 在作业图项目的「图查询 → 语句查询」中，每次运行一条以分号结尾的语句。

// A. 课件基础查询

// A1　查询所有节点。
MATCH (n) RETURN n;

// A2　只查询 person 节点。
MATCH (p:person) RETURN p;

// A3　按姓名查 Martin Scorsese。下面两条是等价写法。
MATCH (p:person {name: 'Martin Scorsese'}) RETURN p;

MATCH (p:person)
WHERE p.name = 'Martin Scorsese'
RETURN p;

// A4　匹配任意有向关系，返回可视化路径。
MATCH path = (a)-[r]->(b) RETURN path;

// A5　查找与《指环王：王者归来》有制作关系的人物。
MATCH path = (:person)-[:produce]->(:movie {title: 'The Lord of the Rings: The Return of the King'})
RETURN path;

// A6　查询 Peter Jackson 参与制作的电影。
MATCH (p:person {name: 'Peter Jackson'})-[:produce]->(m:movie)
RETURN DISTINCT m.title AS title
ORDER BY title;

// A7　按片名前缀查找“指环王”系列。
MATCH (m:movie)
WHERE m.title STARTS WITH 'The Lord of the Rings'
RETURN m.title AS title
ORDER BY title;

// B. 创建、修改、删除。下面的 CREATE 各执行一次。

// B1　新建人物。
CREATE (p:person {id: 10000, name: 'James Wan', born: 1977})
RETURN p;

// B2　新建电影。tagline 和 duration 为本实验填写的示例值。
CREATE (m:movie {id: 10001, title: 'Fast & Furious 7', tagline: 'Homework demo', duration: 137})
RETURN m;

// B3　建立制作关系。
MATCH (p:person {id: 10000}), (m:movie {id: 10001})
CREATE (p)-[r:produce]->(m)
RETURN p, r, m;

// B4　给人物的图片字段赋值。
MATCH (p:person {id: 10000})
SET p.poster_image = 'this is an image'
RETURN p.name AS name, p.poster_image AS poster_image;

// B5　清除图片字段，显示清除后的值。
MATCH (p:person {id: 10000})
REMOVE p.poster_image
RETURN p.name AS name, p.poster_image AS poster_image;

// B6　删除本次创建的 James Wan 及其关联边。
MATCH (p:person {id: 10000})
WHERE p.name = 'James Wan'
DELETE p;

// B7　验证删除结果，remaining 应为 0。
MATCH (p:person {id: 10000})
RETURN count(p) AS remaining;

// C. 课件复杂查询。本模型保存出生年 born，年龄示例按 2026 减出生年估算。

// C1　从估算年龄超过 30 岁的人物出发，匹配 1 至 2 跳的路径；展示 20 条。
MATCH path = (p:person)-[:produce*1..2]-(n)
WHERE 2026 - p.born > 30
RETURN path
LIMIT 20;

// C2　统计所有节点。
MATCH (n) RETURN count(n) AS total;

// C3　展示出生最早的 10 位人物，出生年相同按人物 ID 排序。
MATCH (p:person)
WHERE p.born IS NOT NULL
RETURN p.name AS name, p.born AS birth_year, p.id AS person_id
ORDER BY birth_year ASC, person_id ASC
LIMIT 10;

// C4　课件聚合示例：参与制作超过两部电影的人物，最多展示 10 位。
MATCH (p:person)-[:produce]->(m:movie)
WITH p.id AS person_id, p.name AS name, count(DISTINCT m.id) AS movieCount
WHERE movieCount > 2
RETURN person_id, name, movieCount
ORDER BY movieCount DESC, person_id ASC
LIMIT 10;

// D. 作业第三步的自拟聚合查询：哪些电影至少有三位不同的制作人？
MATCH (p:person)-[:produce]->(m:movie)
WITH m.id AS movie_id, m.title AS title, count(DISTINCT p.id) AS producer_count
WHERE producer_count >= 3
RETURN movie_id, title, producer_count
ORDER BY producer_count DESC, movie_id ASC;
