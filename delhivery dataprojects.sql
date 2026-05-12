Create database Delhivery ;
use delhivery;
create table customers(
customer_id int primary key,
name varchar(50),
city varchar(50),
region varchar(50)
);
insert into customers values
(1, 'Amit Sharma', 'Delhi', 'North'),
(2, 'Priya Singh', 'Mumbai', 'West'),
(3, 'Rahul Mehta', 'Bangalore', 'South'),
(4, 'Neha Kapoor', 'Kolkata', 'East'),
(5, 'John Doe', 'Chennai', 'South');

create table orders(
order_id int primary key,
customer_id int,
order_date date,
delivery_date date,
status varchar(30),
weight decimal(5,2),
cost decimal(8,2),
foreign key(customer_id) references customers(customer_id)
);
insert into orders values
(101, 1, '2026-04-01', '2026-04-03', 'Delivered', 12.5, 450.00),
(102, 2, '2026-04-02', '2026-04-05', 'Delayed', 8.0, 300.00),
(103, 3, '2026-04-03', '2026-04-04', 'Delivered', 15.2, 600.00),
(104, 4, '2026-04-04', '2026-04-07', 'In Transit', 5.5, 200.00),
(105, 5, '2026-04-05', '2026-04-06', 'Delivered', 20.0, 800.00);

create table vehicles(
vehicle_id  int primary key ,
type varchar(50),
capacity decimal(5,2),
driver_id int
);
insert into vehicles values
(201,'truck',100.0,	301),
(202, 'Van', 50.0, 302),
(203, 'Bike', 10.0, 303),
(204, 'Truck', 120.0, 304);

create table drivers(
driver_id int primary key,
name varchar(50),
experience_years int
);
insert into drivers values
(301,'Suresh Kumar',10),
(302, 'Anil Verma', 5),
(303, 'Ravi Patel', 2),
(304, 'Deepak Yadav', 8);

CREATE TABLE Routes (
    route_id INT PRIMARY KEY,
    source_city VARCHAR(50),
    destination_city VARCHAR(50),
    distance_km DECIMAL(6,2)
);

INSERT INTO Routes VALUES
(401, 'Delhi', 'Mumbai', 1400.00),
(402, 'Mumbai', 'Bangalore', 980.00),
(403, 'Kolkata', 'Chennai', 1650.00),
(404, 'Delhi', 'Kolkata', 1500.00);

create table shipments(
shipment_id int primary key,
order_id int,
vehicle_id int,
route_id int,
departure_time datetime,
arrival_time datetime,
foreign key (order_id) references orders(order_id),
foreign key (vehicle_id)references vehicles(vehicle_id),
foreign key (route_id) references routes(route_id)
);
INSERT INTO Shipments VALUES
(501, 101, 201, 401, '2026-04-01 08:00:00', '2026-04-03 18:00:00'),
(502, 102, 202, 402, '2026-04-02 09:00:00', '2026-04-05 20:00:00'),
(503, 103, 203, 402, '2026-04-03 07:00:00', '2026-04-04 14:00:00'),
(504, 104, 204, 404, '2026-04-04 06:00:00', NULL),
(505, 105, 201, 403, '2026-04-05 10:00:00', '2026-04-06 22:00:00');

/* count total orders*/
select count(order_id) as Total_orders from orders;
/* COUNT ORDERS PER CITY */
select c.city,count(o.order_id) as total_orders from customers c join orders o on o.customer_id=c.customer_id
group by c.city ;
/* average delivery time per region */
select avg(datediff(o.delivery_date,o.order_date)) as AVG_DEL_TIME,c.region FROM orders o 
join customers c on c.customer_id=o.customer_id group by region;
/* top 5 customers by shipment value */
select c.name ,count(s.shipment_id) as shipment_count from shipments s join orders o on s.order_id=o.order_id join 
customers c on c.customer_id=o.customer_id group by c.name 
order by shipment_count DESC limit 5;

/* INTERMEDIATE SQL QUERIES */

/* AVERAGE DSITANCE PER ORDER */
select s.order_id as order_id , avg(r.distance_km) as avg_distance   from Routes  r join shipments s on s.route_id=r.route_id
group by s.order_id;
SELECT o.order_id, AVG(r.distance_km) AS avg_distance
FROM Orders o
JOIN Shipments s ON o.order_id = s.order_id
JOIN Routes r ON s.route_id = r.route_id
GROUP BY o.order_id;
/* regions with more then 1 delayed delivery */

select c.region , count(*) as delayed_count from customers c join orders o on c.customer_id=o.customer_id where status ='Delayed' group by region 
having count(*) >1;
/* rank drivers by on time delivery percentage */
SELECT d.name,
       SUM(CASE WHEN o.status = 'Delivered' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS on_time_pct,
       RANK() OVER (ORDER BY SUM(CASE WHEN o.status = 'Delivered' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) DESC) AS rank_driver
FROM Drivers d
JOIN Vehicles v ON d.driver_id = v.driver_id
JOIN Shipments s ON v.vehicle_id = s.vehicle_id
JOIN Orders o ON s.order_id = o.order_id
GROUP BY d.name;

/* example of row number */
select order_id,cost ,
row_number () over (order by cost desc) as row_numbers from orders;

/* if we have two same cost then we get different numbers like 1 and 2 */
/*example of rank */
select order_id, weight ,
rank() over(order by weight desc) as rank_num from orders;

/* If two orders both weigh 20 kg, they both get rank 1, and the next order gets rank 3 (rank 2 is skipped).*/
/* example of dense rank()*/
select order_id,weight ,
dense_rank() over(order by weight desc) as dens_rank from orders;

/* examples of row num rank and dense rank*/
/* give each order a unique number based on cost (highest first) */
select  order_id,cost,
row_number() over (order by cost DESC) as row_num from orders;
/* Rank orders by weight, skipping ranks if there’s a tie.*/
select order_id,weight,
rank() over (order by weight DESC) as rankss from orders;

/*  Rank orders by weight, but don’t skip ranks.*/
select order_id,weight ,
dense_rank() over (order by weight desc) as dens_rnk from orders;
/* example of CTE  Create a temporary table to calculate average cost per region.*/
with region_cost as(
select c.region ,avg(o.cost)as avg_cost from customers c join orders o  on c.customer_id=o.customer_id group by c.region
)
select * from region_cost;

/* example of case statement Categorize orders by weight.*/
select order_id ,weight ,
case
when weight <10 then 'Light'
when weight between 10 and 20 then 'Medium'
else 'Heavy' end as categories 
from orders;
/* Stored Procedure  Save a query to quickly check delayed orders. */
delimiter //
create procedure showdelayedvehicless()
begin
select * from orders where status ='Delayed';
end //
delimiter ;
call showdelayedvehicless();

/* create storedprocedure with the use of perameters see how to pass */
delimiter //
create procedure showdelayedordersbyregion(in regionname varchar(50))
begin
select o.order_id,o.status,o.order_date,c.region from orders  o join customers c on 
o.customer_id=c.customer_id 
where o.status='Delayed' and c.region=regionname;
end //
delimiter ;
call showdelayedordersbyregion('West');

/* Write a query to list all orders with their cost, and assign a unique row number based on highest cost first */
select order_id,cost,
row_number() over(order by cost desc) as row_num
from orders ;

/* Rank all customers by the number of orders they placed. If two customers placed the same number of orders,
 they should share the same rank, and the next rank should be skipped.*/
 select c.name,count(o.order_id) as order_counts,
 rank() over(order by count(o.order_id)) as rnk
 from customers c join orders o  on c.customer_id =o.customer_id
 group by c.name;
 
 /* dense rank Rank all routes by distance_km. 
 If two routes have the same distance, they should share the same rank, but the next rank should not be skipped.*/
 select route_id,distance_km,
 dense_rank() over	(order by distance_km desc)as dns_rnk 
 from Routes;
 
/*Average delivery time per region.*/
with region_delivery as
(  select c.region, avg(datediff(o.delivery_date,o.order_date)) as avg_del_time 
    from orders o join customers c on o.customer_id=c.customer_id
    group by c.region
)
select * from region_delivery;
/*Classify orders by delivery time. example of case */
select order_id,order_date,delivery_date ,
case 
when datediff(delivery_date,order_date) <=2 then 'Short_Delivery'
when datediff(delivery_date,order_date) between 3 and 4 then 'Medium Delivery'
else 'Long Delivery' End as delivery_category
from orders;
/* Show orders by city.*/
DELIMITER //

CREATE PROCEDURE ShowOrdersByCity(IN cityName VARCHAR(50))
BEGIN
    SELECT o.order_id, o.status, o.order_date, c.city
    FROM Orders o
    JOIN Customers c ON o.customer_id = c.customer_id
    WHERE c.city = cityName;
END //

DELIMITER ;

CALL ShowOrdersByCity('Delhi');



