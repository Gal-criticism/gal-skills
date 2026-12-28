# ErogameScape SQL recipes

These recipes are starting points. Confirm table names and columns against the live table list when a query uses a less common table.

## Monthly releases with staff and relationships

Use `queries/monthly-releases.sql`. Replace `{{START_DATE}}` and `{{END_DATE}}` with inclusive ISO dates. The template keeps `okazu = false` and NULL by using `g.okazu IS NOT TRUE`.

## Strictly explicit non-nukige rows

```sql
SELECT g.id, g.gamename, g.sellday, b.brandname, g.okazu
FROM gamelist AS g
LEFT JOIN brandlist AS b ON b.id = g.brandname
WHERE g.sellday BETWEEN DATE '2026-08-01' AND DATE '2026-08-31'
  AND g.okazu IS FALSE
ORDER BY g.sellday, g.id
```

## Count classifications before filtering

```sql
SELECT g.okazu, g.erogame, COUNT(*) AS rows, COUNT(DISTINCT g.gamename) AS titles
FROM gamelist AS g
WHERE g.sellday BETWEEN DATE '2026-08-01' AND DATE '2026-08-31'
GROUP BY g.okazu, g.erogame
ORDER BY g.okazu, g.erogame
```

## Upcoming releases

```sql
SELECT g.id, g.gamename, g.sellday, b.brandname, g.model, g.erogame, g.okazu
FROM gamelist AS g
LEFT JOIN brandlist AS b ON b.id = g.brandname
WHERE g.sellday >= CURRENT_DATE
  AND g.sellday < CURRENT_DATE + INTERVAL '90 days'
ORDER BY g.sellday, g.id
```

## Top-rated games with a minimum score count

```sql
SELECT g.id, g.gamename, g.sellday, b.brandname,
       g.median, g.stdev, g.count2
FROM gamelist AS g
LEFT JOIN brandlist AS b ON b.id = g.brandname
WHERE g.count2 >= 10
  AND g.median IS NOT NULL
ORDER BY g.median DESC, g.count2 DESC, g.id
```

## Games by brand

```sql
SELECT b.brandname, g.id, g.gamename, g.sellday, g.erogame, g.okazu,
       g.median, g.count2
FROM gamelist AS g
JOIN brandlist AS b ON b.id = g.brandname
WHERE b.brandname ILIKE '%品牌关键词%'
ORDER BY g.sellday, g.id
```

## Staff by role

```sql
SELECT g.id, g.gamename, c.name, s.shubetu, s.shubetu_detail_name
FROM gamelist AS g
JOIN shokushu AS s ON s.game = g.id
JOIN createrlist AS c ON c.id = s.creater
WHERE g.id = 12345
ORDER BY s.shubetu, s.shubetu_detail, s.sort_num, c.name
```

## Review score summary

```sql
SELECT g.id, g.gamename,
       COUNT(ur.tokuten) AS score_count,
       AVG(ur.tokuten) AS score_average,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY ur.tokuten) AS score_median
FROM gamelist AS g
LEFT JOIN userreview AS ur ON ur.game = g.id
WHERE g.sellday BETWEEN DATE '2026-08-01' AND DATE '2026-08-31'
GROUP BY g.id, g.gamename
ORDER BY g.sellday, g.id
```

## Attributes attached to a game

```sql
SELECT g.id, g.gamename, a.id AS attribute_id, a.title
FROM gamelist AS g
JOIN attributegroupsboolean AS ag ON ag.game = g.id
JOIN attributelist AS a ON a.id = ag.attribute
WHERE g.id = 12345
ORDER BY a.title
```

## Games in a group

```sql
SELECT gg.id AS group_id, gg.name AS group_name,
       g.id AS game_id, g.gamename, g.sellday
FROM gamegrouplist AS gg
JOIN belong_to_gamegroup_list AS bg ON bg.gamegroup = gg.id
JOIN gamelist AS g ON g.id = bg.game
WHERE bg.reservation_del IS NOT TRUE
  AND gg.id = 123
ORDER BY g.sellday, g.id
```

## Platform compatibility

```sql
SELECT g.id, g.gamename, p.name AS platform, sp.operation, sp.memo
FROM gamelist AS g
JOIN support_platform AS sp ON sp.game = g.id
JOIN platformlist AS p ON p.id = sp.platform
WHERE sp.operation IN (1, 2)
ORDER BY g.sellday, g.id, p.sort
```

## Useful analysis choices

- Use `g.count2` for the cached number of EGS score records, not as a current live count.
- Use `toukei_temp_table` when a precomputed ranking table is enough and you need a compact query.
- Use `userreview` when you need play status, review text, registration time, or `okazu_tokuten`.
- Treat fan discs, remakes, ports, sequels, append content, and spinoffs as relationship metadata. Do not remove them unless the user asks for original works only.
