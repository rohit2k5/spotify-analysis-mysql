--- Advance Mysql project
-- create table
DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);

-- eda
select count(*) from spotify;
select distinct album_type from spotify;
select min( duration_min) from spotify;
select max( duration_min) from spotify;
delete from spotify where duration_min = 0;

      --- Easy Level---
	  
-- Retrieve the names of all tracks that have more than 1 billion streams.
-- List all albums along with their respective artists.
-- Get the total number of comments for tracks where licensed = TRUE.
-- Find all tracks that belong to the album type single.
-- Count the total number of tracks by each artist.

--Q1
SELECT DISTINCT TRACK FROM SPOTIFY WHERE stream> 1000000000;
--Q2 
SELECT DISTINCT(album),artist FROM SPOTIFY ;
--Q3
SELECT SUM(COMMENTS) FROM SPOTIFY WHERE licensed = 'TRUE';
--Q4 
select distinct(track) from spotify where album_type='single';
--Q5
select distinct(artist),count(track )from spotify group by distinct(artist) ORDER BY 2;

   		--- Medium Level ---- 
-- Calculate the average danceability of tracks in each album.
-- Find the top 5 tracks with the highest energy values.
-- List all tracks along with their views and likes where official_video = TRUE.
-- For each album, calculate the total views of all associated tracks.
-- Retrieve the track names that have been streamed on Spotify more than YouTube.

--Q1
SELECT DISTINCT(album),AVG(danceability) as avrage_dancebility FROM SPOTIFY group by album ORDER BY 1;
--Q2
SELECT TRACK as top_5_tracks,MAX(ENERGY) as energy_value FROM SPOTIFY GROUP BY 1 ORDER BY 2 DESC LIMIT 5;
--Q3
SELECT TRACK,sum(VIEWS) total_views,sum(LIKES) total_likes FROM SPOTIFY WHERE OFFICIAL_VIDEO ='true' group by 1 order by 2 desc;
--Q4
SELECT album,track,SUM(VIEWS) total_views FROM SPOTIFY GROUP BY 1,2 order by 3 desc;
--Q5
SELECT * 
FROM (
    SELECT  
        track,
        SUM(CASE WHEN most_played_on = 'YouTube' THEN stream ELSE 0 END) AS stream_on_youtube,
        SUM(CASE WHEN most_played_on = 'Spotify' THEN stream ELSE 0 END) AS stream_on_spotify  
    FROM spotify
    GROUP BY track
) AS t1
WHERE stream_on_spotify > stream_on_youtube;

--- Advance Analysis ----

-- Find the top 3 most-viewed tracks for each artist using window functions.
-- Write a query to find tracks where the liveness score is above the average.
-- Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.
-- Find tracks where the energy-to-liveness ratio is greater than 1.2.
-- Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.


--Q1
WITH ranking_artist AS 
(SELECT
	artist,
	track,
	SUM(views) AS total_view,
	DENSE_RANK() OVER(PARTITION BY artist ORDER BY SUM(views) DESC) AS rank
from spotify
GROUP BY 1,2 
ORDER BY 1,3 DESC
)
select * from ranking_artist 
WHERE rank <= 3

--Q2
select artist,track,liveness from spotify where liveness > (select avg(	liveness) from spotify);

--Q3
WITH cte
AS
(
SELECT 
	album,
	MAX(energy) as highest,
	MIN(energy) as lowest
FROM spotify
GROUP BY 1
)
SELECT
	album,
	highest - lowest AS energy_diff
FROM cte
ORDER BY 2 DESC

--Q4
SELECT 
    artist,
    track,
    album,
    energy_liveness
FROM spotify
WHERE energy_liveness > 1.2
ORDER BY energy_liveness DESC;
--Q5
SELECT 
    artist,
    track,
    views,
    likes,
    SUM(likes) OVER (ORDER BY views) AS cumulative_likes
FROM spotify
ORDER BY views;