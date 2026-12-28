SELECT
    g.gamename AS "作品名",
    g.sellday AS "展示档期",
    'EGS 发售日（gamelist.sellday）' AS "日期依据",
    '未核查' AS "日期是否匹配",
    'ErogameScape' AS "来源",
    COALESCE(rel.entry_type, '游戏（未标注关联类型）') AS "条目类型",
    b.brandname AS "开发商／品牌",
    staff.producer AS "个人制作人",
    staff.director AS "监督",
    staff.artist AS "画师",
    staff.designer AS "角色设计",
    staff.writer AS "剧本",
    staff.voices AS "角色与CV",
    g.model AS "平台",
    NULLIF(btrim(g.shoukai), '') AS "官方链接页面",
    NULL::date AS "VNDB作品日期",
    NULL::date AS "VNDB发行日期",
    NULL::date AS "2DFan日期",
    NULL::text AS "VNDB原作语言",
    NULL::text AS "VNDB发行标题",
    NULL::text AS "VNDB作品页",
    NULL::text AS "VNDB发行页",
    NULL::text AS "2DFan介绍页",
    NULL::text AS "2DFan月表",
    NULL::text AS "2DFan标题",
    '未核查' AS "跨站匹配",
    'https://erogamescape.org/~ap2/ero/toukei_kaiseki/game.php?game=' || g.id AS "核查依据网址",
    concat_ws(' / ',
        CASE b.kind WHEN 'CORPORATION' THEN '企业' WHEN 'CIRCLE' THEN '同人' ELSE '品牌类型未知' END,
        CASE g.erogame WHEN TRUE THEN '成人向' WHEN FALSE THEN '非成人向' ELSE '属性未知' END
    ) AS "分区",
    CASE
        WHEN g.count2 >= 10 THEN '高'
        WHEN g.count2 >= 3 THEN '中'
        WHEN g.count2 >= 1 THEN '低'
        ELSE '未分级'
    END AS "热度分级",
    CASE WHEN g.count2 IS NULL THEN 'EGS 评分数未提供'
         ELSE 'EGS 评分数 ' || g.count2 || ' 条'
    END AS "分级依据",
    CASE g.okazu
        WHEN TRUE THEN 'okazu = true（疑似）'
        WHEN FALSE THEN 'okazu = false'
        ELSE 'okazu 未标注'
    END AS "疑似拔作依据"
FROM gamelist AS g
LEFT JOIN brandlist AS b ON b.id = g.brandname
LEFT JOIN LATERAL (
    SELECT
        string_agg(DISTINCT c.name, ' / ' ORDER BY c.name)
            FILTER (WHERE s.shubetu = 7 AND s.shubetu_detail_name
                ~ '(^|[、・/])(プロデューサー|プロデュース|エグゼクティブプロデューサー)($|[、・/])') AS producer,
        string_agg(DISTINCT c.name, ' / ' ORDER BY c.name)
            FILTER (WHERE s.shubetu = 7 AND s.shubetu_detail_name
                ~ '(^|[、・/])(監督|総監督|ディレクター|ディレクション)($|[、・/])') AS director,
        string_agg(DISTINCT c.name, ' / ' ORDER BY c.name) FILTER (WHERE s.shubetu = 1) AS artist,
        string_agg(DISTINCT c.name, ' / ' ORDER BY c.name) FILTER (WHERE s.shubetu = 4) AS designer,
        string_agg(DISTINCT c.name, ' / ' ORDER BY c.name) FILTER (WHERE s.shubetu = 2) AS writer,
        string_agg(DISTINCT COALESCE(NULLIF(btrim(s.shubetu_detail_name), ''), '角色未注明') || '：' || c.name,
                   ' / ' ORDER BY COALESCE(NULLIF(btrim(s.shubetu_detail_name), ''), '角色未注明') || '：' || c.name)
            FILTER (WHERE s.shubetu = 5) AS voices
    FROM shokushu AS s
    JOIN createrlist AS c ON c.id = s.creater
    WHERE s.game = g.id
) AS staff ON TRUE
LEFT JOIN LATERAL (
    SELECT string_agg(t.kind_name, ' / ' ORDER BY t.kind_name) AS entry_type
    FROM (
        SELECT DISTINCT CASE k.kind
            WHEN 'fandisk' THEN 'Fan Disc'
            WHEN 'remake' THEN '重制版'
            WHEN 'transplant' THEN '移植版'
            WHEN 'bundling' THEN '同捆版'
            WHEN 'sequel' THEN '续作'
            WHEN 'apend' THEN '追加内容'
            WHEN 'spinoff' THEN '衍生作'
            ELSE k.kind END AS kind_name
        FROM connection_between_lists_of_games AS k
        WHERE k.game_subject = g.id AND k.reservation_del IS NOT TRUE
    ) AS t
) AS rel ON TRUE
WHERE g.sellday BETWEEN DATE '{{START_DATE}}' AND DATE '{{END_DATE}}'
  AND g.okazu IS NOT TRUE
ORDER BY g.sellday, g.id
