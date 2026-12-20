-- Gold fact revenue must equal silver item revenue for items whose orders exist.
with f as (select sum(price) as v from {{ ref('fct_order_items') }}),
     s as (select sum(i.price) as v from {{ ref('slv_order_items') }} i
           join {{ ref('slv_orders') }} using (order_id))
select * from f, s where abs(f.v - s.v) > 0.01
