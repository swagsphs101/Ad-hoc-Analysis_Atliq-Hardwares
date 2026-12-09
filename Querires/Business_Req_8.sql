CREATE DEFINER=`root`@`localhost` PROCEDURE `get_top_n_markets_per_region_by_gross_sales`(
		in_fiscal_year int,
        in_top_n int
)
BEGIN
with cte1 as (select 
	c.market,
    c.region,
    round(sum(total_gross_price)/1000000,2) as gross_sales_mln
	from gross_sales g
	join dim_customer c
	on g.customer_code = c.customer_code
    where fiscal_year = in_fiscal_year
	group by c.market,c.region
	order by gross_sales_mln),

cte2 as (select 
	*,
    dense_rank() over(partition by region order by gross_sales_mln desc) as drnk
from cte1)

select *  from cte2  where drnk<= in_top_n ;
END