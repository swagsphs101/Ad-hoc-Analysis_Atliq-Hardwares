CREATE DEFINER=`root`@`localhost` PROCEDURE `get_forecast_accuracy`(
		in_fiscal_year INT
)
BEGIN
	with cte1 as(SELECT 
	s.customer_code,
    c.customer, c.market,
    sum(s.sold_quantity) as sold_quantity,
    sum(s.forecast_quantity) as forecast_quantity,
    sum((forecast_quantity - sold_quantity)) as net_err,
	round(sum((forecast_quantity - sold_quantity))*100/sum(forecast_quantity),2) as net_err_pct,
	sum(abs(forecast_quantity - sold_quantity)) as abs_err,
    sum(abs(forecast_quantity - sold_quantity))*100/sum(forecast_quantity) as abs_err_pct
FROM gdb0041.fact_act_est s
join dim_customer c on c.customer_code = s.customer_code
where s.fiscal_year = in_fiscal_year
group by s.customer_code)

select 
	*,
    if(abs_err_pct>100,0,(100-abs_err_pct)) as forecast_accuracy
from cte1
order by forecast_accuracy desc;
END