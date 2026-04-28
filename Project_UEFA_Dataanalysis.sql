--Teams
CREATE TABLE Teams (
    team_name VARCHAR(100) PRIMARY KEY,
    country VARCHAR(100),
    home_stadium VARCHAR(100)
);


--Players

CREATE TABLE Players (
    player_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    nationality VARCHAR(50),
    dob DATE,
    team VARCHAR(100) REFERENCES Teams(team_name),
    jersey_number INT,
    position VARCHAR(50),
    height INT,
    weight INT,
    foot VARCHAR(10)
);

	--Matches
CREATE TABLE Matches (
    match_id VARCHAR(20) PRIMARY KEY,
    season VARCHAR(20),
    date DATE,
    home_team VARCHAR(100) REFERENCES Teams(team_name),
    away_team VARCHAR(100) REFERENCES Teams(team_name),
    stadium VARCHAR(100) REFERENCES Stadiums(name),
    home_team_score INT,
    away_team_score INT,
    penalty_shoot_out BOOLEAN,
    attendance INT
);

--Goals
CREATE TABLE Goals (
    goal_id INT PRIMARY KEY,
    match_id INT REFERENCES Matches(match_id),
    pid INT REFERENCES Players(player_id),
    duration INT,
    assist VARCHAR(100),
    goal_desc TEXT
);

--Stadiums
CREATE TABLE Stadiums (
    name VARCHAR(100),
    city VARCHAR(100),
    country VARCHAR(100),
    capacity INT
);

ALTER TABLE Stadiums ADD COLUMN capacity INT;

ALTER TABLE Players ALTER COLUMN player_id TYPE VARCHAR(20);

ALTER TABLE Matches ALTER COLUMN match_id TYPE VARCHAR(20);

DROP TABLE IF EXISTS Players;



CREATE TABLE Stadiums (
    name VARCHAR(100),
    city VARCHAR(100),
    country VARCHAR(100),
    capacity INT
);

-- Teams
copy Teams(team_name, country, home_stadium)
FROM 'E:\Cuvette Project & Assignments\SQL Project\Teams.csv'
DELIMITER ','
CSV HEADER;

-- Stadiums
copy Stadiums(name, city, country, capacity)
FROM 'E:\Cuvette Project & Assignments\SQL Project\Stadiums.csv'
DELIMITER ','
CSV HEADER;

-- Players
copy Players(player_id, first_name, last_name, nationality, dob, team, jersey_number, position, height, weight, foot)
FROM 'E:\Cuvette Project & Assignments\SQL Project\Players.csv'
DELIMITER ','
CSV HEADER;

-- Matches
copy Matches(match_id, season, date, home_team, away_team, stadium, home_team_score, away_team_score, penalty_shoot_out, attendance)
FROM 'E:\Cuvette Project & Assignments\SQL Project\Matches.csv'
DELIMITER ','
CSV HEADER;

-- Goals
copy Goals(goal_id, match_id, pid, duration, assist, goal_desc)
FROM 'E:\Cuvette Project & Assignments\SQL Project\goals.csv'
DELIMITER ','
CSV HEADER;

SELECT * FROM Teams;
SELECT * FROM Players;
SELECT * FROM Matches;
SELECT * FROM Goals;
SELECT * FROM Stadiums;


1. Player who scored the most goals in each season

SELECT m.season, g.pid, p.first_name, p.last_name, COUNT(*) AS goals_scored
FROM Goals g
JOIN Matches m ON g.match_id = m.match_id
JOIN Players p ON g.pid = p.player_id
GROUP BY m.season, g.pid, p.first_name, p.last_name
ORDER BY m.season, goals_scored DESC;

2. Goals per player in a given season

SELECT m.season, g.pid, p.first_name, p.last_name, COUNT(*) AS goals_scored
FROM Goals g
JOIN Matches m ON g.match_id = m.match_id
JOIN Players p ON g.pid = p.player_id
WHERE m.season = 
GROUP BY m.season, g.pid, p.first_name, p.last_name
ORDER BY goals_scored DESC;

3. Total goals in match	

SELECT COUNT(*) AS total_goals
FROM Goals
WHERE match_id = 'mt403';

4. Player who assisted the most goals in each season

SELECT m.season, g.assist, p.first_name, p.last_name, COUNT(*) AS assists
FROM Goals g
JOIN Matches m ON g.match_id = m.match_id
JOIN Players p ON g.assist = p.player_id
GROUP BY m.season, g.assist, p.first_name, p.last_name
ORDER BY m.season, assists DESC;

5. Players who scored in more than 10 matches

SELECT g.pid, p.first_name, p.last_name, COUNT(DISTINCT g.match_id) AS matches_scored
FROM Goals g
JOIN Players p ON g.pid = p.player_id
GROUP BY g.pid, p.first_name, p.last_name
HAVING COUNT(DISTINCT g.match_id) > 10
ORDER BY matches_scored DESC;

6. Average goals per match in a season

SELECT sub.season, AVG(goals_per_match) AS avg_goals
FROM (
    SELECT m.match_id, m.season, COUNT(g.goal_id) AS goals_per_match
    FROM Matches m
    LEFT JOIN Goals g ON m.match_id = g.match_id
    GROUP BY m.match_id, m.season
) sub
GROUP BY sub.season;

7. Player with most goals in a single match

SELECT g.match_id, g.pid, p.first_name, p.last_name, COUNT(*) AS goals_scored
FROM Goals g
JOIN Players p ON g.pid = p.player_id
GROUP BY g.match_id, g.pid, p.first_name, p.last_name
ORDER BY goals_scored DESC
LIMIT 10;

8. Team with most goals across all seasons

SELECT p.team, COUNT(*) AS total_goals
FROM Goals g
JOIN Players p ON g.pid = p.player_id
GROUP BY p.team
ORDER BY total_goals DESC
LIMIT 10;

9. Stadium with most goals in a single season

SELECT m.season, m.stadium, COUNT(g.goal_id) AS total_goals
FROM Matches m
JOIN Goals g ON m.match_id = g.match_id
GROUP BY m.season, m.stadium
ORDER BY total_goals DESC;

10. Highest‑scoring match in a particular season

SELECT m.match_id, m.season,
       m.home_team, m.away_team,
       (m.home_team_score + m.away_team_score) AS total_goals
FROM Matches m
WHERE m.season = '2021-2022'   
ORDER BY total_goals DESC
LIMIT 1;

11. Matches that ended in a draw in a given season

SELECT COUNT(*) AS draw_matches
FROM Matches
WHERE season = '2021-2022'
  AND home_team_score = away_team_score;

12. Team with highest average score (home + away) in 2021‑2022

SELECT team, AVG(goals) AS avg_goals
FROM (
    SELECT home_team AS team, home_team_score AS goals
    FROM Matches
    WHERE season = '2021-2022'
    UNION ALL
    SELECT away_team AS team, away_team_score AS goals
    FROM Matches
    WHERE season = '2021-2022'
) sub
GROUP BY team
ORDER BY avg_goals DESC
LIMIT 1;

13. Penalty shootouts per season

SELECT season, COUNT(*) AS penalty_shootouts
FROM Matches
WHERE penalty_shoot_out = 1
GROUP BY season
ORDER BY season;

14. Average attendance for home teams in 2021‑2022

SELECT AVG(attendance) AS avg_home_attendance
FROM Matches
WHERE season = '2021-2022';

15. Stadium hosting most matches per season

SELECT season, stadium, COUNT(*) AS matches_hosted
FROM Matches
GROUP BY season, stadium
ORDER BY season, matches_hosted DESC;

16. Distribution of matches played in different countries in a season

SELECT m.season, s.country, COUNT(*) AS matches_played
FROM Matches m
JOIN Stadiums s ON m.stadium = s.name
WHERE m.season = '2021-2022'
GROUP BY m.season, s.country
ORDER BY matches_played DESC;

17. Most common result (home win, away win, draw)

SELECT result, COUNT(*) AS count
FROM (
    SELECT match_id,
           CASE
             WHEN home_team_score > away_team_score THEN 'Home Win'
             WHEN home_team_score < away_team_score THEN 'Away Win'
             ELSE 'Draw'
           END AS result
    FROM Matches
) sub
GROUP BY result
ORDER BY count DESC;

18. Players with highest total goals scored (including assists)

SELECT p.player_id, p.first_name, p.last_name,
       (COALESCE(goals_scored,0) + COALESCE(assists,0)) AS total_contribution
FROM Players p
LEFT JOIN (
    SELECT pid, COUNT(*) AS goals_scored
    FROM Goals
    GROUP BY pid
) g ON p.player_id = g.pid
LEFT JOIN (
    SELECT assist, COUNT(*) AS assists
    FROM Goals
    GROUP BY assist
) a ON p.player_id = a.assist
ORDER BY total_contribution DESC;

19. Average height and weight per position

SELECT position,
       AVG(height) AS avg_height,
       AVG(weight) AS avg_weight
FROM Players
GROUP BY position
ORDER BY position;

20. Player with most goals scored with left foot

SELECT g.pid, p.first_name, p.last_name, COUNT(*) AS left_foot_goals
FROM Goals g
JOIN Players p ON g.pid = p.player_id
WHERE LOWER(g.goal_desc) LIKE '%left%'
GROUP BY g.pid, p.first_name, p.last_name
ORDER BY left_foot_goals DESC
LIMIT 1;

21. Average age of players per team

SELECT team,
       AVG(EXTRACT(YEAR FROM AGE(dob))) AS avg_age
FROM Players
GROUP BY team
ORDER BY avg_age;

22. Number of players per team in a season

SELECT m.season, p.team, COUNT(DISTINCT p.player_id) AS players_count
FROM Players p
JOIN Goals g ON p.player_id = g.pid
JOIN Matches m ON g.match_id = m.match_id
GROUP BY m.season, p.team
ORDER BY m.season, players_count DESC;

23. Player who played in most matches per season

SELECT m.season, g.pid, p.first_name, p.last_name,
       COUNT(DISTINCT g.match_id) AS matches_played
FROM Goals g
JOIN Matches m ON g.match_id = m.match_id
JOIN Players p ON g.pid = p.player_id
GROUP BY m.season, g.pid, p.first_name, p.last_name
ORDER BY m.season, matches_played DESC;

24. Most common position across all teams

SELECT position, COUNT(*) AS player_count
FROM Players
GROUP BY position
ORDER BY player_count DESC
LIMIT 1;

25. Players who never scored a goal

SELECT p.player_id, p.first_name, p.last_name
FROM Players p
LEFT JOIN Goals g ON p.player_id = g.pid
WHERE g.pid IS NULL;

26. Team with the largest home stadium (capacity)

SELECT t.team_name, s.name AS stadium_name, s.capacity
FROM Teams t
JOIN Stadiums s ON t.home_stadium = s.name
ORDER BY s.capacity DESC
LIMIT 1;

27. Teams from each country that participated in UEFA in a season

SELECT DISTINCT m.season, t.country, t.team_name
FROM Matches m
JOIN Teams t ON m.home_team = t.team_name OR m.away_team = t.team_name
ORDER BY m.season, t.country, t.team_name;

28. Team with most goals across home and away in a season

SELECT season, team, SUM(goals) AS total_goals
FROM (
    SELECT m.season, m.home_team AS team, m.home_team_score AS goals
    FROM Matches m
    WHERE m.season = '2021-2022'
    UNION ALL
    SELECT m.season, m.away_team AS team, m.away_team_score AS goals
    FROM Matches m
    WHERE m.season = '2021-2022'
) sub
GROUP BY season, team
ORDER BY total_goals DESC
LIMIT 1;

29. Number of teams with home stadiums in each city/country

SELECT s.city, s.country, COUNT(DISTINCT t.team_name) AS teams_count
FROM Teams t
JOIN Stadiums s ON t.home_stadium = s.name
GROUP BY s.city, s.country
ORDER BY teams_count DESC;

30. Teams with most home wins in 2021‑2022

SELECT m.home_team, COUNT(*) AS home_wins
FROM Matches m
WHERE m.season = '2021-2022'
  AND m.home_team_score > m.away_team_score
GROUP BY m.home_team
ORDER BY home_wins DESC;

31. Stadium with the highest capacity

SELECT Name, Capacity
FROM stadiums
ORDER BY Capacity DESC
LIMIT 1;

32. Stadiums in Russia or London

SELECT COUNT(*) AS stadium_count
FROM stadiums
WHERE Country = 'Russia' OR City = 'London';

33. Stadium hosting the most matches in a season

SELECT s.Name, m.SEASON, COUNT(m.MATCH_ID) AS match_count
FROM matches m
JOIN stadiums s ON m.STADIUM = s.Name
GROUP BY s.Name, m.SEASON
ORDER BY match_count DESC
LIMIT 1;

34. Average stadium capacity for teams per season

SELECT m.SEASON, AVG(s.Capacity) AS avg_capacity
FROM matches m
JOIN stadiums s ON m.STADIUM = s.Name
GROUP BY m.SEASON
ORDER BY m.SEASON;

35. Teams playing in stadiums with capacity > 50,000

SELECT COUNT(DISTINCT t.TEAM_NAME) AS team_count
FROM teams t
JOIN stadiums s ON t.HOME_STADIUM = s.Name
WHERE s.Capacity > 50000;

36. Stadium with highest average attendance in a season

SELECT s.Name, m.SEASON, AVG(m.ATTENDANCE) AS avg_attendance
FROM matches m
JOIN stadiums s ON m.STADIUM = s.Name
GROUP BY s.Name, m.SEASON
ORDER BY avg_attendance DESC
LIMIT 1;

37.Distribution of stadium capacities by country

SELECT Country,
       AVG(Capacity) AS avg_capacity,
       MIN(Capacity) AS min_capacity,
       MAX(Capacity) AS max_capacity,
       COUNT(*) AS stadium_count
FROM stadiums
GROUP BY Country
ORDER BY avg_capacity DESC;

38. Players who scored the most goals in matches held at a specific stadium

SELECT m.stadium, g.pid, p.first_name, p.last_name, COUNT(*) AS goals_scored
FROM Goals g
JOIN Matches m ON g.match_id = m.match_id
JOIN Players p ON g.pid = p.player_id
WHERE m.stadium = 'Giuseppe Meazza'   -- replace with desired stadium
GROUP BY m.stadium, g.pid, p.first_name, p.last_name
ORDER BY goals_scored DESC;

39. Team with most home wins in 2021‑2022

SELECT m.home_team, COUNT(*) AS home_wins
FROM Matches m
WHERE m.season = '2021-2022'
  AND m.home_team_score > m.away_team_score
GROUP BY m.home_team
ORDER BY home_wins DESC
LIMIT 1;

40. Players who played for the team that scored the most goals in 2021‑2022

WITH team_goals AS (
    SELECT team, SUM(goals) AS total_goals
    FROM (
        SELECT home_team AS team, home_team_score AS goals
        FROM Matches WHERE season = '2021-2022'
        UNION ALL
        SELECT away_team AS team, away_team_score AS goals
        FROM Matches WHERE season = '2021-2022'
    ) sub
    GROUP BY team
    ORDER BY total_goals DESC
    LIMIT 1
)
SELECT p.player_id, p.first_name, p.last_name, p.team
FROM Players p
JOIN team_goals tg ON p.team = tg.team;

41. Goals scored by home teams in matches with attendance > 50,000

SELECT SUM(home_team_score) AS total_home_goals
FROM Matches
WHERE attendance > 50000;

42.Players 	in matches with highest score difference	

WITH max_diff AS (
    SELECT match_id, ABS(home_team_score - away_team_score) AS diff
    FROM Matches
    ORDER BY diff DESC
    LIMIT 1
)
SELECT DISTINCT g.pid, p.first_name, p.last_name, g.match_id
FROM Goals g
JOIN Players p ON g.pid = p.player_id
JOIN max_diff md ON g.match_id = md.match_id;

43. Goals scored in matches that ended in penalty shootouts

SELECT COUNT(*) AS total_goals
FROM Goals g
JOIN Matches m ON g.match_id = m.match_id
WHERE m.penalty_shoot_out = 1;

44. Distribution of home vs away wins by country (all seasons)

SELECT s.country,
       SUM(CASE WHEN m.home_team_score > m.away_team_score THEN 1 ELSE 0 END) AS home_wins,
       SUM(CASE WHEN m.home_team_score < m.away_team_score THEN 1 ELSE 0 END) AS away_wins
FROM Matches m
JOIN Stadiums s ON m.stadium = s.name
GROUP BY s.country
ORDER BY s.country;

45. Team that scored the most goals in the highest‑attended matches

WITH top_matches AS (
    SELECT match_id, home_team, away_team, home_team_score, away_team_score
    FROM Matches
    WHERE attendance = (SELECT MAX(attendance) FROM Matches)
)
SELECT team, SUM(goals) AS total_goals
FROM (
    SELECT home_team AS team, home_team_score AS goals FROM top_matches
    UNION ALL
    SELECT away_team AS team, away_team_score AS goals FROM top_matches
) sub
GROUP BY team
ORDER BY total_goals DESC
LIMIT 10;

46.Players who assisted the most goals in matches where their team lost (Top 3)

SELECT p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, COUNT(g.GOAL_ID) AS assist_count
FROM goals g
JOIN players p ON g.ASSIST = p.PLAYER_ID
JOIN matches m ON g.MATCH_ID = m.MATCH_ID
WHERE (m.HOME_TEAM_SCORE < m.AWAY_TEAM_SCORE AND g.ASSIST IN (
           SELECT PID FROM goals WHERE MATCH_ID = m.MATCH_ID AND PID IS NOT NULL
      ))
   OR (m.AWAY_TEAM_SCORE < m.HOME_TEAM_SCORE AND g.ASSIST IN (
           SELECT PID FROM goals WHERE MATCH_ID = m.MATCH_ID AND PID IS NOT NULL
      ))
GROUP BY p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME
ORDER BY assist_count DESC
LIMIT 3;

47.The total number of goals scored by players who are positioned as defenders

SELECT COUNT(g.GOAL_ID) AS defender_goals
FROM goals g
JOIN players p ON g.PID = p.PLAYER_ID
WHERE p.POSITION = 'Defender';


48.players scored goals in matches that were held in stadiums with a capacity over 60,000

SELECT DISTINCT p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME
FROM goals g
JOIN players p ON g.PID = p.PLAYER_ID
JOIN matches m ON g.MATCH_ID = m.MATCH_ID
JOIN stadiums s ON m.STADIUM = s.Name
WHERE s.Capacity > 60000;

49.How many goals were scored in matches played in cities with specific stadiums in a season

SELECT m.SEASON, s.City, COUNT(g.GOAL_ID) AS total_goals
FROM goals g
JOIN matches m ON g.MATCH_ID = m.MATCH_ID
JOIN stadiums s ON m.STADIUM = s.Name
WHERE m.SEASON = '2021-2022'   -- replace with desired season
  AND s.City IN ('London', 'Moscow')   -- replace with desired cities
GROUP BY m.SEASON, s.City;

50.players scored goals in matches with the highest attendance (over 100,000)

SELECT DISTINCT p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME
FROM goals g
JOIN players p ON g.PID = p.PLAYER_ID
JOIN matches m ON g.MATCH_ID = m.MATCH_ID
WHERE m.ATTENDANCE > 100000;
SELECT team_name,
       AVG(goals_in_first30) AS avg_goals_first30
FROM (
    SELECT m.HOME_TEAM AS team_name,
           COUNT(g.GOAL_ID) AS goals_in_first30
    FROM goals g
    JOIN matches m ON g.MATCH_ID = m.MATCH_ID
    WHERE g.DURATION <= 30 AND g.PID IS NOT NULL
    GROUP BY m.MATCH_ID, m.HOME_TEAM

    UNION ALL

    SELECT m.AWAY_TEAM AS team_name,
           COUNT(g.GOAL_ID) AS goals_in_first30
    FROM goals g
    JOIN matches m ON g.MATCH_ID = m.MATCH_ID
    WHERE g.DURATION <= 30 AND g.PID IS NOT NULL
    GROUP BY m.MATCH_ID, m.AWAY_TEAM
) sub
GROUP BY team_name;

51. The average number of goals scored by each team in the first 30 minutes of a match

SELECT team_name,
       AVG(goals_in_first30) AS avg_goals_first30
FROM (
    -- Goals scored by home team in first 30 minutes
    SELECT m.HOME_TEAM AS team_name,
           COUNT(g.GOAL_ID) AS goals_in_first30
    FROM goals g
    JOIN matches m ON g.MATCH_ID = m.MATCH_ID
    WHERE g.DURATION <= 30
      AND g.PID IS NOT NULL
      AND g.PID IN (
          SELECT PLAYER_ID FROM players
          -- optional: filter by team if you have player-team mapping
      )
    GROUP BY m.MATCH_ID, m.HOME_TEAM

    UNION ALL

    -- Goals scored by away team in first 30 minutes
    SELECT m.AWAY_TEAM AS team_name,
           COUNT(g.GOAL_ID) AS goals_in_first30
    FROM goals g
    JOIN matches m ON g.MATCH_ID = m.MATCH_ID
    WHERE g.DURATION <= 30
      AND g.PID IS NOT NULL
    GROUP BY m.MATCH_ID, m.AWAY_TEAM
) sub
GROUP BY team_name
ORDER BY avg_goals_first30 DESC;

52. Which stadium had the highest average score difference between home and away teams

SELECT m.STADIUM, AVG(ABS(m.HOME_TEAM_SCORE - m.AWAY_TEAM_SCORE)) AS avg_score_diff
FROM matches m
GROUP BY m.STADIUM
ORDER BY avg_score_diff DESC
LIMIT 1;

53. Players who scored in every match they played in a season

SELECT p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, m.SEASON
FROM players p
JOIN goals g ON p.PLAYER_ID = g.PID
JOIN matches m ON g.MATCH_ID = m.MATCH_ID
GROUP BY p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, m.SEASON
HAVING COUNT(DISTINCT m.MATCH_ID) = 
       COUNT(DISTINCT CASE WHEN g.GOAL_ID IS NOT NULL THEN m.MATCH_ID END);

54. Teams winning most matches with goal difference ≥ 3 in 2021–2022

SELECT winner AS team_name, COUNT(*) AS big_wins
FROM (
    SELECT CASE 
             WHEN HOME_TEAM_SCORE - AWAY_TEAM_SCORE >= 3 THEN HOME_TEAM
             WHEN AWAY_TEAM_SCORE - HOME_TEAM_SCORE >= 3 THEN AWAY_TEAM
           END AS winner
    FROM matches
    WHERE SEASON = '2021-2022'
) sub
WHERE winner IS NOT NULL
GROUP BY winner
ORDER BY big_wins DESC
LIMIT 1;

55. Player from a specific country with highest goals per match ratio

SELECT p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, t.COUNTRY,
       COUNT(g.GOAL_ID) * 1.0 / COUNT(DISTINCT m.MATCH_ID) AS goals_per_match
FROM players p
JOIN goals g ON p.PLAYER_ID = g.PID
JOIN matches m ON g.MATCH_ID = m.MATCH_ID
JOIN teams t ON m.HOME_TEAM = t.TEAM_NAME OR m.AWAY_TEAM = t.TEAM_NAME
WHERE t.COUNTRY = 'Argentina'   -- replace with desired country
GROUP BY p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, t.COUNTRY
ORDER BY goals_per_match DESC
LIMIT 1;