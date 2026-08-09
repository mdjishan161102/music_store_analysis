create database music_store

use music_store

select * from employee
select * from invoice
select * from customer
select * from genre
select * from media_type
select * from playlist
select * from playlist_track
select * from artist
select * from album
select * from invoice_line
select * from track

--1. Who is the senior most employee based on job title?--

select employee_id ,first_name ,last_name ,title ,hire_date from employee
where hire_date=(select min(hire_date) from employee)

--2. Which countries have the most Invoices?--

select top 1 billing_country ,count(*) as totalInvoiceByCountry from invoice 
group by billing_country order by totalInvoiceBYCountry desc


--3. What are top 3 values of total invoice?--

select top 3 invoice_id ,total from invoice order by total desc

/*4. Which city has the best customers? We would like to throw a promotional Music
Festival in the city we made the most money. Write a query that returns one city that
has the highest sum of invoice totals. Return both the city name & sum of all invoice
totals*/

select top 1 c.city,sum(i.total) as highstInvoiceTotalByCity from customer c 
inner join invoice i on c.customer_id=i.customer_id 
group by c.city order by highstInvoiceTotalByCity desc
 
/*5. Who is the best customer? The customer who has spent the most money will be
declared the best customer. Write a query that returns the person who has spent the
most money*/


select top 1 c.customer_id ,c.first_name,c.last_name ,sum(i.total) as highstMoneySpendByCustomer from customer c 
join invoice i on c.customer_id=i.customer_id 
group by c.first_name,c.customer_id,c.last_name order by highstMoneySpendByCustomer desc


/*1. Write query to return the email, first name, last name, & Genre of all Rock Music
listeners. Return your list ordered alphabetically by email starting with A*/


select distinct c.email,c.first_name,c.last_name  from customer c 
inner join invoice i on c.customer_id=i.customer_id
inner join invoice_line il on i.invoice_id=il.invoice_id 
inner join track t on t.track_id=il.track_id
inner join genre g on g.genre_id=t.genre_id where g.name='rock' and c.email like 'a%' 
order by c.email 


/*2. Let's invite the artists who have written the most rock music in our dataset. Write a
query that returns the Artist name and total track count of the top 10 rock bands*/


select top 10 ar.name,count(*) as totalTrackCount from artist ar 
inner join album al on ar.artist_id=al.artist_id 
inner join track t on al.album_id=t.album_id
inner join genre g on g.genre_id=t.genre_id
where g.name='rock' group by ar.name order by totalTrackCount desc




/*3. Return all the track names that have a song length longer than the average song length.
Return the Name and Milliseconds for each track. Order by the song length with the
longest songs listed first*/

select name ,milliseconds from track where milliseconds>(select avg(milliseconds) from track) 
group by name ,milliseconds order by milliseconds desc



/*1. Find how much amount spent by each customer on artists? Write a query to return
customer name, artist name and total spent*/


SELECT  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  ar.name AS artist_name,SUM(il.unit_price * il.quantity) AS total_spent FROM customer c
JOIN invoice i ON c.customer_id = i.customer_id
JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN track t ON il.track_id = t.track_id
JOIN album al ON t.album_id = al.album_id
JOIN artist ar ON al.artist_id = ar.artist_id
GROUP BY 
    c.customer_id,
    c.first_name,
    c.last_name,
    ar.artist_id,
    ar.name
ORDER BY 
    customer_name, 
    total_spent DESC;

/*2. We want to find out the most popular music Genre for each country. We determine the
most popular genre as the genre with the highest amount of purchases. Write a query
that returns each country along with the top Genre. For countries where the maximum
number of purchases is shared return all Genres*/



WITH GenrePurchasesByCountry AS (
    SELECT 
        i.billing_country AS country,
        g.name AS genre_name,
        SUM(il.quantity) AS total_purchases,
        DENSE_RANK() OVER (
            PARTITION BY i.billing_country 
            ORDER BY SUM(il.quantity) DESC
        ) AS rank_num
    FROM invoice i
    JOIN 
        invoice_line il ON i.invoice_id = il.invoice_id
    JOIN 
        track t ON il.track_id = t.track_id
    JOIN 
        genre g ON t.genre_id = g.genre_id
    GROUP BY i.billing_country,g.genre_id,g.name
)
SELECT country,genre_name,total_purchases
FROM GenrePurchasesByCountry
WHERE rank_num = 1
ORDER BY total_purchases desc

/*3. Write a query that determines the customer that has spent the most on music for each
country. Write a query that returns the country along with the top customer and how
much they spent. For countries where the top amount spent is shared, provide all
customers who spent this amount */


WITH CustomerSpendByCountry AS (
    SELECT c.country,c.customer_id,CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(i.total) AS total_spent, DENSE_RANK() OVER (PARTITION BY c.country 
    ORDER BY SUM(i.total) DESC) AS rnk FROM  customer c
    JOIN invoice i ON c.customer_id = i.customer_id
    GROUP BY 
        c.country,
        c.customer_id,
        c.first_name,
        c.last_name
)
SELECT  country,customer_name,total_spent
FROM  CustomerSpendByCountry
WHERE  rnk = 1
ORDER BY country;
