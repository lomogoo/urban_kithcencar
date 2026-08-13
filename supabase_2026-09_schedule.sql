-- ============================================================
-- アーバンネット キッチンカー スケジュール
-- 出店者3件の追加 ＋ 2026年9月（前後含む）の出店予定の投入
--
-- Supabase ダッシュボード → SQL Editor に貼り付けて実行してください。
-- 何度実行しても重複は発生しません（on conflict do nothing）。
-- ============================================================

-- ------------------------------------------------------------
-- 1) 出店者の追加
-- ------------------------------------------------------------
insert into public.vendors (name) values
  ('ウェルカム！カフェ'),
  ('石窯Pizza Na_na_iro'),
  ('さもりばキッチン')
on conflict (name) do nothing;


-- ------------------------------------------------------------
-- 2) 出店予定の投入
--
--    既存の出店者名は表記揺れがあるため（例：'HOT MEAL  3*SUN*' は
--    スペース2個、ポテタロは 'チキンとポテトのお店ポテタロさん'）、
--    「空白・記号を除去して小文字化した名前」に対する部分一致で
--    vendors.id を解決します。
--    ※ vendor_key は必ず小文字・空白なしで書くこと。
-- ------------------------------------------------------------

-- ▼ まず解決結果を確認したい場合はこの SELECT だけを実行してください
-- with vendor_norm as (
--   select id, name,
--          lower(regexp_replace(name, '[[:space:]　`''’"]', '', 'g')) as norm
--     from public.vendors
-- ), keys(vendor_key) as (
--   values ('hotmeal3*sun*'), ('ポテタロ'), ('ウェルカム！カフェ'),
--          ('novelcafé'), ('あんだんち＋'), ('石窯pizzana_na_iro'),
--          ('さもりばキッチン'), ('プヨ')
-- )
-- select k.vendor_key, v.id, v.name
--   from keys k left join vendor_norm v on strpos(v.norm, k.vendor_key) > 0
--  order by k.vendor_key;

with vendor_norm as (
  select id,
         name,
         lower(regexp_replace(name, '[[:space:]　`''’"]', '', 'g')) as norm
    from public.vendors
),
sched (vendor_key, opening_date) as (
  values
    -- HOT MEAL  3*SUN*
    ('hotmeal3*sun*', date '2026-09-04'),   -- 金
    ('hotmeal3*sun*', date '2026-09-11'),   -- 金
    ('hotmeal3*sun*', date '2026-09-25'),   -- 金

    -- ポテタロ（チキンとポテトのお店ポテタロさん）
    ('ポテタロ',       date '2026-09-28'),   -- 月

    -- ウェルカム！カフェ（毎週木曜）
    ('ウェルカム！カフェ', date '2026-08-27'),
    ('ウェルカム！カフェ', date '2026-09-03'),
    ('ウェルカム！カフェ', date '2026-09-10'),
    ('ウェルカム！カフェ', date '2026-09-17'),
    ('ウェルカム！カフェ', date '2026-09-24'),
    ('ウェルカム！カフェ', date '2026-10-01'),
    ('ウェルカム！カフェ', date '2026-10-08'),
    ('ウェルカム！カフェ', date '2026-10-15'),
    ('ウェルカム！カフェ', date '2026-10-22'),
    ('ウェルカム！カフェ', date '2026-10-29'),

    -- Novel café
    ('novelcafé',     date '2026-09-02'),   -- 水
    ('novelcafé',     date '2026-09-09'),   -- 水
    ('novelcafé',     date '2026-09-16'),   -- 水
    ('novelcafé',     date '2026-09-25'),   -- 金

    -- あんだんち＋（火・金）
    ('あんだんち＋',   date '2026-09-01'),
    ('あんだんち＋',   date '2026-09-04'),
    ('あんだんち＋',   date '2026-09-08'),
    ('あんだんち＋',   date '2026-09-11'),
    ('あんだんち＋',   date '2026-09-15'),
    ('あんだんち＋',   date '2026-09-18'),
    ('あんだんち＋',   date '2026-09-25'),
    ('あんだんち＋',   date '2026-09-29'),

    -- 石窯Pizza Na_na_iro
    ('石窯pizzana_na_iro', date '2026-08-31'),
    ('石窯pizzana_na_iro', date '2026-09-08'),
    ('石窯pizzana_na_iro', date '2026-09-16'),
    ('石窯pizzana_na_iro', date '2026-09-28'),
    ('石窯pizzana_na_iro', date '2026-10-26'),

    -- さもりばキッチン
    ('さもりばキッチン', date '2026-09-15'),
    ('さもりばキッチン', date '2026-09-16'),
    ('さもりばキッチン', date '2026-09-17'),
    ('さもりばキッチン', date '2026-09-29'),
    ('さもりばキッチン', date '2026-09-30'),

    -- プヨ（毎週木曜）
    ('プヨ',           date '2026-09-03'),
    ('プヨ',           date '2026-09-10'),
    ('プヨ',           date '2026-09-17'),
    ('プヨ',           date '2026-09-24')
),
resolved as (
  select distinct on (s.vendor_key, s.opening_date)
         s.opening_date,
         v.id as vendor_id
    from sched s
    join vendor_norm v
      on strpos(v.norm, s.vendor_key) > 0
   order by s.vendor_key, s.opening_date, length(v.name), v.id
)
insert into public.openings (opening_date, vendor_id)
select opening_date, vendor_id from resolved
on conflict (opening_date, vendor_id) do nothing;


-- ------------------------------------------------------------
-- 3) 投入結果の確認
-- ------------------------------------------------------------
select o.opening_date,
       count(*)                       as 出店者数,
       string_agg(v.name, ' / ' order by v.name) as 出店者
  from public.openings o
  join public.vendors  v on v.id = o.vendor_id
 where o.opening_date between date '2026-08-27' and date '2026-10-31'
 group by o.opening_date
 order by o.opening_date;
