SELECT 
      COUNT(*) AS  delivered_orders,
      ROUND(AVG(DATEDIFF(delivered_dt, purchase_dt)), 1) AS avg_total_days,
      ROUND(AVG(DATEDIFF(delivered_dt, estimated_dt)), 1) AS avg_sla_variance_days,
      SUM(CASE WHEN delivered_dt > estimated_dt THEN 1 ELSE 0 END) AS late_deliveries
FROM cleaned_orders
WHERE delivered_dt IS NOT NULL;

CREATE OR REPLACE VIEW vw_delivery_logistics AS 
WITH cleaned_orders AS ( 
	SELECT
		   order_id,
	       customer_id,
           order_status,
           STR_TO_DATE(NULLIF(order_purchase_timestamp, ''), '%Y-%m-%d %H:%i:%s') AS purchase_dt, 
           STR_TO_DATE(NULLIF(order_delivered_carrier_date, ''), '%Y-%m-%d %H:%i:%s') AS carrier_dt,
           STR_TO_DATE(NULLIF(order_delivered_customer_date, ''), '%Y-%m-%d %H:%i:%s') AS delivered_dt,
           STR_TO_DATE(NULLIF(order_estimated_delivery_date, ''), '%Y-%m-%d %H:%i:%s') AS estimated_dt
     FROM orders
     WHERE order_status = 'delivered'
),
order_freight AS (
     SELECT 
           order_id,
           COUNT(*) AS item_count,
           SUM(price) AS total_order_value,
           SUM(price) AS total_freight
	 FROM order_items
	 GROUP BY order_id
)
SELECT
      co.order_id,
      c.customer_unique_id,
      c.customer_state,
      co.purchase_dt,
      co.carrier_dt,
      co.delivered_dt,
      co.estimated_dt,
      ord_f.item_count,
      ord_f.total_order_value,
      ord_f.total_freight,
      DATEDIFF(co.delivered_dt, co.purchase_dt) AS total_delivery_days,
      DATEDIFF(co.delivered_dt, co.estimated_dt) AS sla_variance_days,
      CASE WHEN co.delivered_dt > co.estimated_dt THEN 'Late' ELSE 'On time' END AS delivery_status
FROM cleaned_orders co
JOIN customers c
ON co.customer_id = c.customer_id
JOIN order_freight ord_f
ON co.order_id = ord_f.order_id;