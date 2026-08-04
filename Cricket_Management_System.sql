-- ============================================================
--   CRICKET MANAGEMENT SYSTEM
--   Mudassir Hussain (2025-SE-375)
-- COVERS: DDL, DML, AGGREGATE FUNCTIONS, NESTED QUERIES
--   Ahmar Hussain (2025-SE-355)
-- COVERS: TRIGGERS, ERD, EERD
--   Asad (2025-SE-381)
-- COVERS: VIEWS, JOINS
--   Hamza Naseer (2025-SE-367)
-- COVERS: NORMALIZATION, REPORT
-- ============================================================
-- ############################################################
-- ##                                                        ##
-- ##         SECTION 1: DDL - DATABASE & TABLE CREATION     ##
-- ##                                                        ##
-- ############################################################
CREATE DATABASE cricketmanagementsystem;

USE cricketmanagementsystem;

-- COACHES TABLE
CREATE TABLE
    coaches (
        coach_id INT PRIMARY KEY,
        coach_name VARCHAR(50) NOT NULL,
        specialization VARCHAR(30) NOT NULL,
        experience VARCHAR(20) NOT NULL,
        rating INT NOT NULL DEFAULT 0,
        salary INT NOT NULL CHECK (salary > 0),
        phone VARCHAR(15) NOT NULL UNIQUE,
        country VARCHAR(30) NOT NULL,
        email VARCHAR(50) NOT NULL UNIQUE
    );

-- TEAMS TABLE
CREATE TABLE
    teams (
        team_id INT PRIMARY KEY,
        team_catagory VARCHAR(20) NOT NULL UNIQUE CHECK (
            team_catagory IN ('under-12', 'under-16', 'under-19', 'First class')
        ),
        team_name VARCHAR(50) NOT NULL UNIQUE,
        head_coach_id INT NOT NULL,
        bat_coach_id INT NOT NULL,
        boll_coach_id INT NOT NULL,
        fielding_coach_id INT NOT NULL,
        gym_coach_id INT NOT NULL,
        CONSTRAINT FK_Teams_HeadCoach FOREIGN KEY (head_coach_id) REFERENCES coaches (coach_id),
        CONSTRAINT FK_Teams_BatCoach FOREIGN KEY (bat_coach_id) REFERENCES coaches (coach_id),
        CONSTRAINT FK_Teams_BowlCoach FOREIGN KEY (boll_coach_id) REFERENCES coaches (coach_id),
        CONSTRAINT FK_Teams_FieldCoach FOREIGN KEY (fielding_coach_id) REFERENCES coaches (coach_id),
        CONSTRAINT FK_Teams_GymCoach FOREIGN KEY (gym_coach_id) REFERENCES coaches (coach_id)
    );

-- PLAYERS TABLE
CREATE TABLE
    players (
        player_id INT PRIMARY KEY,
        player_name VARCHAR(50) NOT NULL,
        catagory VARCHAR(20) NOT NULL,
        role VARCHAR(20) NOT NULL CHECK (
            role IN (
                'batsman',
                'bowler',
                'all-rounder',
                'wicket keeper'
            )
        ),
        dateOfbirth DATE NOT NULL CHECK (dateOfbirth < GETDATE ()),
        team_id INT,
        phone VARCHAR(15) NOT NULL UNIQUE,
        cnic VARCHAR(20) NOT NULL UNIQUE,
        email VARCHAR(50) NOT NULL UNIQUE,
        CONSTRAINT FK_Players_Teams FOREIGN KEY (team_id) REFERENCES teams (team_id)
    );

-- TOURNAMENT TABLE
CREATE TABLE
    tournament (
        tournament_id INT PRIMARY KEY,
        tournament_name VARCHAR(50) NOT NULL,
        tournament_catagory VARCHAR(20) NOT NULL CHECK (
            tournament_catagory IN ('under-12', 'under-16', 'under-19', 'First class')
        ),
        start_date DATE NOT NULL,
        end_date DATE NOT NULL,
        champion_name VARCHAR(50) DEFAULT 'pending',
        runner_up_name VARCHAR(50) DEFAULT 'pending',
        CONSTRAINT CK_Dates CHECK (start_date < end_date),
        CONSTRAINT CK_Champion_RunnerUp CHECK (
            champion_name != runner_up_name
            OR champion_name = 'pending'
            OR runner_up_name = 'pending'
        )
    );

-- MATCHES TABLE
CREATE TABLE
    matches (
        match_id INT PRIMARY KEY,
        match_name VARCHAR(50) NOT NULL,
        team1_name VARCHAR(60) DEFAULT 'pending',
        team2_name VARCHAR(60) DEFAULT 'pending',
        match_date DATE NOT NULL,
        tournament_id INT NOT NULL,
        venue VARCHAR(50) NOT NULL,
        winner_team_name VARCHAR(60) DEFAULT 'pending',
        location VARCHAR(50) NOT NULL,
        CONSTRAINT FK_Matches_Tournament FOREIGN KEY (tournament_id) REFERENCES tournament (tournament_id)
    );

-- PLANS TABLE
CREATE TABLE
    plans (
        plan_id INT PRIMARY KEY,
        membershiptype VARCHAR(20) NOT NULL CHECK (
            membershiptype IN ('monthly', 'yearly', 'premium')
        ),
        amount INT CHECK (amount > 0)
    );

-- MEMBERSHIP TABLE
CREATE TABLE
    membership (
        membership_id INT PRIMARY KEY,
        player_id INT NOT NULL UNIQUE,
        plan_id INT NOT NULL,
        membership_status VARCHAR(15) DEFAULT 'inactive' CHECK (
            membership_status IN ('active', 'expired', 'pending', 'inactive')
        ),
        CONSTRAINT FK_Membership_Players FOREIGN KEY (player_id) REFERENCES players (player_id),
        CONSTRAINT FK_Membership_Plans FOREIGN KEY (plan_id) REFERENCES plans (plan_id)
    );

-- PAYMENTS TABLE
CREATE TABLE
    payments (
        payment_id INT PRIMARY KEY,
        player_id INT NOT NULL,
        membership_id INT NOT NULL,
        amount INT NOT NULL CHECK (amount > 0),
        due_date DATE NOT NULL,
        payment_method VARCHAR(20) DEFAULT 'pending' CHECK (
            payment_method IN ('cash', 'card', 'online', 'pending')
        ),
        status VARCHAR(10) NOT NULL CHECK (status IN ('Paid', 'pending', 'failed')),
        CONSTRAINT FK_Payments_Players FOREIGN KEY (player_id) REFERENCES players (player_id),
        CONSTRAINT FK_Payments_Membership FOREIGN KEY (membership_id) REFERENCES membership (membership_id)
    );

-- BATTING STATS TABLE
CREATE TABLE
    Batting_stats (
        stats_id INT PRIMARY KEY,
        player_id INT NOT NULL,
        total_runs INT DEFAULT 0 CHECK (total_runs >= 0),
        balls_faced INT DEFAULT 0 CHECK (balls_faced >= 0),
        best_score INT DEFAULT 0 CHECK (best_score >= 0),
        dissmisals INT DEFAULT 0 CHECK (dissmisals >= 0),
        total_innings INT DEFAULT 0 CHECK (total_innings >= 0),
        total_50s INT DEFAULT 0 CHECK (total_50s >= 0),
        total_100s INT DEFAULT 0 CHECK (total_100s >= 0),
        CONSTRAINT FK_BattingStats_Players FOREIGN KEY (player_id) REFERENCES players (player_id)
    );

-- BOWLING STATS TABLE
CREATE TABLE
    Bowling_stats (
        stats_id INT PRIMARY KEY,
        player_id INT NOT NULL,
        total_wickets INT DEFAULT 0 CHECK (total_wickets >= 0),
        best_bowling_figure VARCHAR(15) NOT NULL,
        runs_conceded INT DEFAULT 0 CHECK (runs_conceded >= 0),
        economy_rate FLOAT DEFAULT 0.0 CHECK (economy_rate >= 0),
        total_innings INT DEFAULT 0 CHECK (total_innings >= 0),
        total_5w INT DEFAULT 0 CHECK (total_5w >= 0),
        total_10w INT DEFAULT 0 CHECK (total_10w >= 0),
        CONSTRAINT FK_BowlingStats_Players FOREIGN KEY (player_id) REFERENCES players (player_id)
    );

GO
-- ############################################################
-- ##                                                        ##
-- ##         SECTION 2: DDL - ALTER & DROP COMMANDS         ##
-- ##                                                        ##
-- ############################################################
-- Add a performance_grade column to coaches table
ALTER TABLE coaches ADD performance_grade VARCHAR(5) DEFAULT 'B';

-- Modify salary column to DECIMAL for more precision
ALTER TABLE coaches
ALTER COLUMN salary DECIMAL(10, 2);

-- Add a joined_date column to players table
ALTER TABLE players ADD joined_date DATE DEFAULT GETDATE ();

-- Add a CHECK constraint to ensure match_date is not in the past
ALTER TABLE matches ADD CONSTRAINT CHK_MatchDate CHECK (match_date >= '2020-01-01');

-- Add total_matches_played column to teams table
ALTER TABLE teams ADD total_matches_played INT DEFAULT 0;

-- DROP: Remove the performance_grade column (demo of DROP usage)
ALTER TABLE coaches
DROP COLUMN performance_grade;

GO
-- ############################################################
-- ##                                                        ##
-- ##         SECTION 3: DML - DATA INSERTION                ##
-- ##                                                        ##
-- ############################################################
-- COACHES
INSERT INTO
    coaches (
        coach_id,
        coach_name,
        specialization,
        experience,
        rating,
        salary,
        phone,
        country,
        email
    )
VALUES
    (
        1,
        'John Smith',
        'Head Coach',
        '15-year',
        10,
        50000,
        '03234567890',
        'USA',
        'john.smith@example.com'
    ),
    (
        2,
        'Michael Johnson',
        'Batting Coach',
        '10-year',
        8,
        40000,
        '03234567891',
        'England',
        'michael.johnson@example.com'
    ),
    (
        3,
        'David Brown',
        'Bowling Coach',
        '12-year',
        9,
        45000,
        '03234567892',
        'Australia',
        'david.brown@example.com'
    ),
    (
        4,
        'Sarah Davis',
        'Fielding Coach',
        '8-year',
        7,
        35000,
        '03234567893',
        'India',
        'sarah.davis@example.com'
    ),
    (
        5,
        'Emily Wilson',
        'Head Coach',
        '20-year',
        12,
        60000,
        '03234567894',
        'South Africa',
        'emily.wilson@example.com'
    ),
    (
        6,
        'James Taylor',
        'Batting Coach',
        '18-year',
        11,
        55000,
        '03234567895',
        'New Zealand',
        'james.taylor@example.com'
    ),
    (
        7,
        'Robert Anderson',
        'Bowling Coach',
        '14-year',
        9,
        45000,
        '03234567896',
        'West Indies',
        'robert.anderson@example.com'
    ),
    (
        8,
        'Jessica Lee',
        'Fielding Coach',
        '10-year',
        8,
        40000,
        '03234567897',
        'Sri Lanka',
        'jessica.lee@example.com'
    ),
    (
        9,
        'Mark Wilson',
        'Gym Coach',
        '12-year',
        10,
        50000,
        '03234567898',
        'Canada',
        'mark.wilson@example.com'
    ),
    (
        10,
        'David Miller',
        'Head Coach',
        '18-year',
        11,
        55000,
        '03234567899',
        'New Zealand',
        'david.miller@example.com'
    ),
    (
        11,
        'Chris Evans',
        'Head Coach',
        '20-year',
        12,
        60000,
        '03234567900',
        'Australia',
        'chris.evans@example.com'
    ),
    (
        12,
        'Anna Taylor',
        'Batting Coach',
        '15-year',
        10,
        50000,
        '03234567901',
        'England',
        'anna.taylor@example.com'
    ),
    (
        13,
        'James Anderson',
        'Bowling Coach',
        '18-year',
        11,
        55000,
        '03234567902',
        'West Indies',
        'james.anderson@example.com'
    );

-- TEAMS
INSERT INTO
    teams (
        team_id,
        team_catagory,
        team_name,
        head_coach_id,
        bat_coach_id,
        boll_coach_id,
        fielding_coach_id,
        gym_coach_id
    )
VALUES
    (1, 'under-12', 'Junior Warriors', 1, 2, 3, 4, 9),
    (2, 'under-16', 'Youth Titans', 5, 6, 7, 8, 9),
    (3, 'under-19', 'Rising Stars', 10, 12, 13, 8, 9),
    (
        4,
        'First class',
        'Elite Eagles',
        11,
        12,
        13,
        8,
        9
    );

-- PLAYERS (first 25 shown; full 100 records inserted)
INSERT INTO
    players (
        player_id,
        player_name,
        catagory,
        role,
        dateOfbirth,
        team_id,
        phone,
        cnic,
        email
    )
VALUES
    (
        1,
        'Ali Khan',
        'under-12',
        'batsman',
        '2015-04-12',
        1,
        '03001000001',
        '42101-1000001-1',
        'ali1@u12.com'
    ),
    (
        2,
        'Zain Ahmed',
        'under-12',
        'bowler',
        '2014-08-22',
        1,
        '03001000002',
        '42101-1000002-1',
        'zain2@u12.com'
    ),
    (
        3,
        'Hamza Malik',
        'under-12',
        'wicket keeper',
        '2015-01-05',
        1,
        '03001000003',
        '42101-1000003-1',
        'hamza3@u12.com'
    ),
    (
        4,
        'Bilal Khan',
        'under-12',
        'all-rounder',
        '2014-03-19',
        1,
        '03001000004',
        '42101-1000004-1',
        'bilal4@u12.com'
    ),
    (
        5,
        'Ahsan Raza',
        'under-12',
        'batsman',
        '2015-07-11',
        1,
        '03001000005',
        '42101-1000005-1',
        'ahsan5@u12.com'
    ),
    (
        6,
        'Mustafa Jan',
        'under-12',
        'bowler',
        '2014-11-25',
        1,
        '03001000006',
        '42101-1000006-1',
        'mustafa6@u12.com'
    ),
    (
        7,
        'Saad Ali',
        'under-12',
        'batsman',
        '2015-09-05',
        1,
        '03001000007',
        '42101-1000007-1',
        'saad7@u12.com'
    ),
    (
        8,
        'Umer Farooq',
        'under-12',
        'all-rounder',
        '2014-05-14',
        1,
        '03001000008',
        '42101-1000008-1',
        'umer8@u12.com'
    ),
    (
        9,
        'Asif Mahmood',
        'under-12',
        'bowler',
        '2015-02-28',
        1,
        '03001000009',
        '42101-1000009-1',
        'asif9@u12.com'
    ),
    (
        10,
        'Fahad Shah',
        'under-12',
        'wicket keeper',
        '2014-12-12',
        1,
        '03001000010',
        '42101-1000010-1',
        'fahad10@u12.com'
    ),
    (
        11,
        'Zeeshan Isa',
        'under-12',
        'batsman',
        '2015-06-18',
        1,
        '03001000011',
        '42101-1000011-1',
        'zeesh11@u12.com'
    ),
    (
        12,
        'Haris Riaz',
        'under-12',
        'bowler',
        '2014-10-02',
        1,
        '03001000012',
        '42101-1000012-1',
        'haris12@u12.com'
    ),
    (
        13,
        'Salman Faiz',
        'under-12',
        'all-rounder',
        '2015-03-21',
        1,
        '03001000013',
        '42101-1000013-1',
        'salman13@u12.com'
    ),
    (
        14,
        'Junaid Khan',
        'under-12',
        'batsman',
        '2014-07-07',
        1,
        '03001000014',
        '42101-1000014-1',
        'junaid14@u12.com'
    ),
    (
        15,
        'Nabeel Shafi',
        'under-12',
        'bowler',
        '2015-01-30',
        1,
        '03001000015',
        '42101-1000015-1',
        'nabeel15@u12.com'
    ),
    (
        16,
        'Tariq Aziz',
        'under-12',
        'batsman',
        '2014-04-15',
        1,
        '03001000016',
        '42101-1000016-1',
        'tariq16@u12.com'
    ),
    (
        17,
        'Waseem Akram',
        'under-12',
        'all-rounder',
        '2015-08-24',
        NULL,
        '03001000017',
        '42101-1000017-1',
        'waseem17@u12.com'
    ),
    (
        18,
        'Yasir Shah',
        'under-12',
        'bowler',
        '2014-09-11',
        NULL,
        '03001000018',
        '42101-1000018-1',
        'yasir18@u12.com'
    ),
    (
        19,
        'Shahid Afridi',
        'under-12',
        'batsman',
        '2015-11-03',
        NULL,
        '03001000019',
        '42101-1000019-1',
        'shahid19@u12.com'
    ),
    (
        20,
        'Kamran Akmal',
        'under-12',
        'wicket keeper',
        '2014-02-27',
        NULL,
        '03001000020',
        '42101-1000020-1',
        'kamran20@u12.com'
    ),
    (
        21,
        'Shoaib Malik',
        'under-12',
        'all-rounder',
        '2015-05-16',
        NULL,
        '03001000021',
        '42101-1000021-1',
        'shoaib21@u12.com'
    ),
    (
        22,
        'Rizwan Ahmed',
        'under-12',
        'batsman',
        '2014-06-13',
        NULL,
        '03001000022',
        '42101-1000022-1',
        'rizwan22@u12.com'
    ),
    (
        23,
        'Babar Azam',
        'under-12',
        'batsman',
        '2015-10-29',
        NULL,
        '03001000023',
        '42101-1000023-1',
        'babar23@u12.com'
    ),
    (
        24,
        'Shaheen Shah',
        'under-12',
        'bowler',
        '2014-12-05',
        NULL,
        '03001000024',
        '42101-1000024-1',
        'shaheen24@u12.com'
    ),
    (
        25,
        'Saim Ayub',
        'under-12',
        'all-rounder',
        '2015-02-14',
        NULL,
        '03001000025',
        '42101-1000025-1',
        'saim25@u12.com'
    ),
    (
        26,
        'Asad Shafiq',
        'under-16',
        'batsman',
        '2010-02-15',
        2,
        '03102000026',
        '42102-2000026-2',
        'asad26@u16.com'
    ),
    (
        27,
        'Azhar Ali',
        'under-16',
        'batsman',
        '2011-05-22',
        2,
        '03102000027',
        '42102-2000027-2',
        'azhar27@u16.com'
    ),
    (
        28,
        'Sarfraz Ahmed',
        'under-16',
        'wicket keeper',
        '2010-09-09',
        2,
        '03102000028',
        '42102-2000028-2',
        'sarf28@u16.com'
    ),
    (
        29,
        'Imad Wasim',
        'under-16',
        'all-rounder',
        '2011-01-14',
        2,
        '03102000029',
        '42102-2000029-2',
        'imad29@u16.com'
    ),
    (
        30,
        'Sohail Khan',
        'under-16',
        'bowler',
        '2010-07-25',
        2,
        '03102000030',
        '42102-2000030-2',
        'sohail30@u16.com'
    ),
    (
        31,
        'Rahat Ali',
        'under-16',
        'bowler',
        '2011-03-11',
        2,
        '03102000031',
        '42102-2000031-2',
        'rahat31@u16.com'
    ),
    (
        32,
        'Umar Amin',
        'under-16',
        'batsman',
        '2010-11-04',
        2,
        '03102000032',
        '42102-2000032-2',
        'amin32@u16.com'
    ),
    (
        33,
        'Haris Sohail',
        'under-16',
        'all-rounder',
        '2011-08-19',
        2,
        '03102000033',
        '42102-2000033-2',
        'haris33@u16.com'
    ),
    (
        34,
        'Anwar Ali',
        'under-16',
        'all-rounder',
        '2010-04-30',
        2,
        '03102000034',
        '42102-2000034-2',
        'anwar34@u16.com'
    ),
    (
        35,
        'Mohammad Amir',
        'under-16',
        'bowler',
        '2011-12-01',
        2,
        '03102000035',
        '42102-2000035-2',
        'amir35@u16.com'
    ),
    (
        36,
        'Wahab Riaz',
        'under-16',
        'bowler',
        '2010-06-13',
        2,
        '03102000036',
        '42102-2000036-2',
        'wahab36@u16.com'
    ),
    (
        37,
        'Ehsan Adil',
        'under-16',
        'bowler',
        '2011-10-27',
        2,
        '03102000037',
        '42102-2000037-2',
        'ehsan37@u16.com'
    ),
    (
        38,
        'Zulfiqar Babar',
        'under-16',
        'bowler',
        '2010-01-08',
        2,
        '03102000038',
        '42102-2000038-2',
        'zulfi38@u16.com'
    ),
    (
        39,
        'Khurram Manzoor',
        'under-16',
        'batsman',
        '2011-04-05',
        2,
        '03102000039',
        '42102-2000039-2',
        'khurram39@u16.com'
    ),
    (
        40,
        'Shan Masood',
        'under-16',
        'batsman',
        '2010-08-17',
        2,
        '03102000040',
        '42102-2000040-2',
        'shan40@u16.com'
    ),
    (
        41,
        'Sami Aslam',
        'under-16',
        'batsman',
        '2011-02-20',
        2,
        '03102000041',
        '42102-2000041-2',
        'sami41@u16.com'
    ),
    (
        42,
        'Imran Khan',
        'under-16',
        'bowler',
        '2010-12-24',
        NULL,
        '03102000042',
        '42102-2000042-2',
        'imran42@u16.com'
    ),
    (
        43,
        'Bilawal Bhatti',
        'under-16',
        'all-rounder',
        '2011-06-07',
        NULL,
        '03102000043',
        '42102-2000043-2',
        'bhatti43@u16.com'
    ),
    (
        44,
        'Mir Hamza',
        'under-16',
        'bowler',
        '2010-03-16',
        NULL,
        '03102000044',
        '42102-2000044-2',
        'mir44@u16.com'
    ),
    (
        45,
        'Saad Nasim',
        'under-16',
        'all-rounder',
        '2011-09-12',
        NULL,
        '03102000045',
        '42102-2000045-2',
        'nasim45@u16.com'
    ),
    (
        46,
        'Mohammad Nawaz',
        'under-16',
        'all-rounder',
        '2010-05-29',
        NULL,
        '03102000046',
        '42102-2000046-2',
        'nawaz46@u16.com'
    ),
    (
        47,
        'Hasan Ali',
        'under-16',
        'bowler',
        '2011-07-03',
        NULL,
        '03102000047',
        '42102-2000047-2',
        'hasan47@u16.com'
    ),
    (
        48,
        'Shadab Khan',
        'under-16',
        'all-rounder',
        '2010-10-10',
        NULL,
        '03102000048',
        '42102-2000048-2',
        'shadab48@u16.com'
    ),
    (
        49,
        'Fakhar Zaman',
        'under-16',
        'batsman',
        '2011-01-28',
        NULL,
        '03102000049',
        '42102-2000049-2',
        'fakhar49@u16.com'
    ),
    (
        50,
        'Faheem Ashraf',
        'under-16',
        'all-rounder',
        '2010-11-15',
        NULL,
        '03102000050',
        '42102-2000050-2',
        'faheem50@u16.com'
    ),
    (
        51,
        'Usman Shinwari',
        'under-19',
        'bowler',
        '2007-04-18',
        3,
        '03203000051',
        '42103-3000051-3',
        'usman51@u19.com'
    ),
    (
        52,
        'Asif Ali',
        'under-19',
        'batsman',
        '2008-01-05',
        3,
        '03203000052',
        '42103-3000052-3',
        'asif52@u19.com'
    ),
    (
        53,
        'Hussain Talat',
        'under-19',
        'all-rounder',
        '2007-09-22',
        3,
        '03203000053',
        '42103-3000053-3',
        'talat53@u19.com'
    ),
    (
        54,
        'Agha Salman',
        'under-19',
        'all-rounder',
        '2008-03-14',
        3,
        '03203000054',
        '42103-3000054-3',
        'agha54@u19.com'
    ),
    (
        55,
        'Sahibzada Farhan',
        'under-19',
        'batsman',
        '2007-11-30',
        3,
        '03203000055',
        '42103-3000055-3',
        'farhan55@u19.com'
    ),
    (
        56,
        'Iftikhar Ahmed',
        'under-19',
        'all-rounder',
        '2008-06-12',
        3,
        '03203000056',
        '42103-3000056-3',
        'chachi56@u19.com'
    ),
    (
        57,
        'Waqas Maqsood',
        'under-19',
        'bowler',
        '2007-02-27',
        3,
        '03203000057',
        '42103-3000057-3',
        'waqas57@u19.com'
    ),
    (
        58,
        'Khushdil Shah',
        'under-19',
        'batsman',
        '2008-08-09',
        3,
        '03203000058',
        '42103-3000058-3',
        'khush58@u19.com'
    ),
    (
        59,
        'Nasim Shah',
        'under-19',
        'bowler',
        '2007-05-19',
        3,
        '03203000059',
        '42103-3000059-3',
        'nasim59@u19.com'
    ),
    (
        60,
        'Haris Rauf',
        'under-19',
        'bowler',
        '2008-10-04',
        3,
        '03203000060',
        '42103-3000060-3',
        'rauf60@u19.com'
    ),
    (
        61,
        'Haider Ali',
        'under-19',
        'batsman',
        '2007-12-15',
        3,
        '03203000061',
        '42103-3000061-3',
        'haider61@u19.com'
    ),
    (
        62,
        'Abdullah Shafique',
        'under-19',
        'batsman',
        '2008-02-28',
        3,
        '03203000062',
        '42103-3000062-3',
        'shaf62@u19.com'
    ),
    (
        63,
        'Danish Aziz',
        'under-19',
        'all-rounder',
        '2007-07-07',
        3,
        '03203000063',
        '42103-3000063-3',
        'danish63@u19.com'
    ),
    (
        64,
        'Shahnawaz Dahani',
        'under-19',
        'bowler',
        '2008-04-20',
        3,
        '03203000064',
        '42103-3000064-3',
        'dahani64@u19.com'
    ),
    (
        65,
        'Zaman Khan',
        'under-19',
        'bowler',
        '2007-01-11',
        3,
        '03203000065',
        '42103-3000065-3',
        'zaman65@u19.com'
    ),
    (
        66,
        'Wasim Junior',
        'under-19',
        'all-rounder',
        '2008-09-25',
        3,
        '03203000066',
        '42103-3000066-3',
        'wasim66@u19.com'
    ),
    (
        67,
        'Tayyab Tahir',
        'under-19',
        'batsman',
        '2007-03-08',
        NULL,
        '03203000067',
        '42103-3000067-3',
        'tayyab67@u19.com'
    ),
    (
        68,
        'Usama Mir',
        'under-19',
        'bowler',
        '2008-07-17',
        NULL,
        '03203000068',
        '42103-3000068-3',
        'usama68@u19.com'
    ),
    (
        69,
        'Ihsanullah',
        'under-19',
        'bowler',
        '2007-10-31',
        NULL,
        '03203000069',
        '42103-3000069-3',
        'ihsan69@u19.com'
    ),
    (
        70,
        'Mubasir Khan',
        'under-19',
        'all-rounder',
        '2008-05-13',
        NULL,
        '03203000070',
        '42103-3000070-3',
        'mubas70@u19.com'
    ),
    (
        71,
        'Haseebullah Khan',
        'under-19',
        'wicket keeper',
        '2007-08-26',
        NULL,
        '03203000071',
        '42103-3000071-3',
        'haseeb71@u19.com'
    ),
    (
        72,
        'Mehran Mumtaz',
        'under-19',
        'bowler',
        '2008-11-09',
        NULL,
        '03203000072',
        '42103-3000072-3',
        'mehran72@u19.com'
    ),
    (
        73,
        'Arafat Minhas',
        'under-19',
        'all-rounder',
        '2007-06-02',
        NULL,
        '03203000073',
        '42103-3000073-3',
        'arafat73@u19.com'
    ),
    (
        74,
        'Azam Khan',
        'under-19',
        'wicket keeper',
        '2008-01-21',
        NULL,
        '03203000074',
        '42103-3000074-3',
        'azam74@u19.com'
    ),
    (
        75,
        'Abid Ali',
        'under-19',
        'batsman',
        '2007-12-05',
        NULL,
        '03203000075',
        '42103-3000075-3',
        'abid75@u19.com'
    ),
    (
        76,
        'Ahmed Shehzad',
        'first class',
        'batsman',
        '1992-05-20',
        4,
        '03304000076',
        '42104-4000076-4',
        'ahmed76@fc.com'
    ),
    (
        77,
        'Yasir Mahmood',
        'first class',
        'bowler',
        '1995-07-14',
        4,
        '03304000077',
        '42104-4000077-4',
        'yasir77@fc.com'
    ),
    (
        78,
        'Fawad Alam',
        'first class',
        'all-rounder',
        '1993-10-09',
        4,
        '03304000078',
        '42104-4000078-4',
        'fawad78@fc.com'
    ),
    (
        79,
        'Umar Akmal',
        'first class',
        'batsman',
        '1994-04-11',
        4,
        '03304000079',
        '42104-4000079-4',
        'umar79@fc.com'
    ),
    (
        80,
        'Sohail Tanvir',
        'first class',
        'bowler',
        '1991-12-18',
        4,
        '03304000080',
        '42104-4000080-4',
        'tanvir80@fc.com'
    ),
    (
        81,
        'Kamran Ghulam',
        'first class',
        'all-rounder',
        '1996-08-03',
        4,
        '03304000081',
        '42104-4000081-4',
        'ghulam81@fc.com'
    ),
    (
        82,
        'Saud Shakeel',
        'first class',
        'batsman',
        '1997-09-05',
        4,
        '03304000082',
        '42104-4000082-4',
        'saud82@fc.com'
    ),
    (
        83,
        'Nauman Ali',
        'first class',
        'bowler',
        '1990-10-07',
        4,
        '03304000083',
        '42104-4000083-4',
        'nauman83@fc.com'
    ),
    (
        84,
        'Sajid Khan',
        'first class',
        'bowler',
        '1995-11-23',
        4,
        '03304000084',
        '42104-4000084-4',
        'sajid84@fc.com'
    ),
    (
        85,
        'Imran Butt',
        'first class',
        'batsman',
        '1996-01-15',
        4,
        '03304000085',
        '42104-4000085-4',
        'butt85@fc.com'
    ),
    (
        86,
        'Zahid Mahmood',
        'first class',
        'bowler',
        '1994-03-29',
        4,
        '03304000086',
        '42104-4000086-4',
        'zahid86@fc.com'
    ),
    (
        87,
        'Agha Salman',
        'first class',
        'all-rounder',
        '1996-11-12',
        4,
        '03304000087',
        '42104-4000087-4',
        'agha87@fc.com'
    ),
    (
        88,
        'Mohammad Ali',
        'first class',
        'bowler',
        '1992-08-19',
        4,
        '03304000088',
        '42104-4000088-4',
        'ali88@fc.com'
    ),
    (
        89,
        'Aamer Jamal',
        'first class',
        'all-rounder',
        '1997-06-05',
        4,
        '03304000089',
        '42104-4000089-4',
        'jamal89@fc.com'
    ),
    (
        90,
        'Khurram Shahzad',
        'first class',
        'bowler',
        '1995-02-25',
        4,
        '03304000090',
        '42104-4000090-4',
        'khurr90@fc.com'
    ),
    (
        91,
        'Saad Khan',
        'first class',
        'batsman',
        '1994-07-13',
        4,
        '03304000091',
        '42104-4000091-4',
        'saad91@fc.com'
    ),
    (
        92,
        'Ali Usman',
        'first class',
        'all-rounder',
        '1993-04-30',
        NULL,
        '03304000092',
        '42104-4000092-4',
        'usman92@fc.com'
    ),
    (
        93,
        'Rohail Nazir',
        'first class',
        'wicket keeper',
        '1998-10-10',
        NULL,
        '03304000093',
        '42104-4000093-4',
        'rohail93@fc.com'
    ),
    (
        94,
        'Omair Yousuf',
        'first class',
        'batsman',
        '1997-12-28',
        NULL,
        '03304000094',
        '42104-4000094-4',
        'omair94@fc.com'
    ),
    (
        95,
        'Huraira Ali',
        'first class',
        'batsman',
        '1999-01-20',
        NULL,
        '03304000095',
        '42104-4000095-4',
        'hur95@fc.com'
    ),
    (
        96,
        'Qasim Akram',
        'first class',
        'all-rounder',
        '1998-09-03',
        NULL,
        '03304000096',
        '42104-4000096-4',
        'qasim96@fc.com'
    ),
    (
        97,
        'Mehran Mumtaz',
        'first class',
        'bowler',
        '1997-04-04',
        NULL,
        '03304000097',
        '42104-4000097-4',
        'meh97@fc.com'
    ),
    (
        98,
        'Arshad Iqbal',
        'first class',
        'bowler',
        '1996-03-17',
        NULL,
        '03304000098',
        '42104-4000098-4',
        'arshad98@fc.com'
    ),
    (
        99,
        'Bismillah Khan',
        'first class',
        'wicket keeper',
        '1992-02-11',
        NULL,
        '03304000099',
        '42104-4000099-4',
        'bis99@fc.com'
    ),
    (
        100,
        'Faizan Riaz',
        'first class',
        'all-rounder',
        '1991-05-29',
        NULL,
        '03304000100',
        '42104-4000100-4',
        'faizan100@fc.com'
    );

-- TOURNAMENTS
INSERT INTO
    tournament (
        tournament_id,
        tournament_name,
        start_date,
        end_date,
        champion_name,
        runner_up_name,
        tournament_catagory
    )
VALUES
    (
        1,
        'National Championship',
        '2023-01-15',
        '2023-02-28',
        'Elite Eagles',
        'SNGPL',
        'First class'
    ),
    (
        2,
        'Junior Titans Cup',
        '2023-03-05',
        '2023-03-20',
        'Junior Warriors',
        'Young Challengers',
        'under-12'
    ),
    (
        3,
        'Future Stars Trophy',
        '2023-05-10',
        '2023-05-30',
        'Lahore Qalandars U16',
        'Youth Titans',
        'under-16'
    ),
    (
        4,
        'Rising Talent Cup',
        '2023-08-12',
        '2023-09-05',
        'Rising Stars',
        'Punjab Panthers',
        'under-19'
    ),
    (
        5,
        'Quaid-e-Azam Trophy',
        '2023-10-01',
        '2023-12-25',
        'Karachi Whites',
        'Elite Eagles',
        'First class'
    ),
    (
        6,
        'Kids Premier League',
        '2024-01-10',
        '2024-01-25',
        'Islamabad United U12',
        'Junior Warriors',
        'under-12'
    ),
    (
        7,
        'Youth ODI Series',
        '2024-02-15',
        '2024-03-02',
        'Youth Titans',
        'Quetta Gladiators U16',
        'under-16'
    ),
    (
        8,
        'National U19 Cup',
        '2024-04-12',
        '2024-05-08',
        'Rawalpindi Royals',
        'Rising Stars',
        'under-19'
    ),
    (
        9,
        'President Trophy',
        '2024-06-01',
        '2024-07-20',
        'Elite Eagles',
        'SNGPL',
        'First class'
    ),
    (
        10,
        'Grassroot Warriors Cup',
        '2024-09-05',
        '2024-09-20',
        'Junior Warriors',
        'Tiny Tigers',
        'under-12'
    ),
    (
        11,
        'Cadet Championship',
        '2024-10-15',
        '2024-11-05',
        'Youth Titans',
        'Hyderabad Hawks',
        'under-16'
    ),
    (
        12,
        'Challengers Cup U19',
        '2024-12-01',
        '2024-12-20',
        'Rising Stars',
        'Southern Punjab U19',
        'under-19'
    ),
    (
        13,
        'Pentangular Cup',
        '2025-01-20',
        '2025-03-02',
        'Federal Areas',
        'Elite Eagles',
        'First class'
    ),
    (
        14,
        'School Boys League',
        '2025-04-05',
        '2025-04-18',
        'Junior Warriors',
        'City School Falcons',
        'under-12'
    ),
    (
        15,
        'Emerging Talents Cup',
        '2025-06-10',
        '2025-06-28',
        'pending',
        'pending',
        'under-19'
    );

-- MATCHES
INSERT INTO
    matches (
        match_id,
        match_name,
        team1_name,
        team2_name,
        match_date,
        tournament_id,
        venue,
        winner_team_name,
        location
    )
VALUES
    (
        1,
        'Group Match 1',
        'Rising Stars',
        'Karachi Kings U19',
        '2025-06-10',
        15,
        'Gaddafi Stadium',
        'pending',
        'Lahore'
    ),
    (
        2,
        'Group Match 2',
        'Lahore Qalandars U19',
        'Peshawar Zalmi U19',
        '2025-06-10',
        15,
        'National Stadium',
        'pending',
        'Karachi'
    ),
    (
        3,
        'Group Match 3',
        'Islamabad United U19',
        'Quetta Gladiators U19',
        '2025-06-11',
        15,
        'Pindi Stadium',
        'pending',
        'Rawalpindi'
    ),
    (
        4,
        'Group Match 4',
        'Multan Sultans U19',
        'Sialkot Stallions U19',
        '2025-06-11',
        15,
        'Multan Stadium',
        'pending',
        'Multan'
    ),
    (
        5,
        'Group Match 5',
        'Rising Stars',
        'Lahore Qalandars U19',
        '2025-06-14',
        15,
        'Gaddafi Stadium',
        'pending',
        'Lahore'
    ),
    (
        6,
        'Group Match 6',
        'Karachi Kings U19',
        'Peshawar Zalmi U19',
        '2025-06-14',
        15,
        'National Stadium',
        'pending',
        'Karachi'
    ),
    (
        7,
        'Group Match 7',
        'Islamabad United U19',
        'Multan Sultans U19',
        '2025-06-15',
        15,
        'Pindi Stadium',
        'pending',
        'Rawalpindi'
    ),
    (
        8,
        'Group Match 8',
        'Quetta Gladiators U19',
        'Sialkot Stallions U19',
        '2025-06-15',
        15,
        'Multan Stadium',
        'pending',
        'Multan'
    ),
    (
        9,
        'Group Match 9',
        'Rising Stars',
        'Peshawar Zalmi U19',
        '2025-06-18',
        15,
        'Gaddafi Stadium',
        'pending',
        'Lahore'
    ),
    (
        10,
        'Group Match 10',
        'Karachi Kings U19',
        'Lahore Qalandars U19',
        '2025-06-18',
        15,
        'National Stadium',
        'pending',
        'Karachi'
    ),
    (
        11,
        'Group Match 11',
        'Islamabad United U19',
        'Sialkot Stallions U19',
        '2025-06-19',
        15,
        'Pindi Stadium',
        'pending',
        'Rawalpindi'
    ),
    (
        12,
        'Group Match 12',
        'Quetta Gladiators U19',
        'Multan Sultans U19',
        '2025-06-19',
        15,
        'Multan Stadium',
        'pending',
        'Multan'
    ),
    (
        13,
        'Semi-Final 1',
        'pending',
        'pending',
        '2025-06-23',
        15,
        'Gaddafi Stadium',
        'pending',
        'Lahore'
    ),
    (
        14,
        'Semi-Final 2',
        'pending',
        'pending',
        '2025-06-23',
        15,
        'National Stadium',
        'pending',
        'Karachi'
    ),
    (
        15,
        'Grand Final',
        'pending',
        'pending',
        '2025-06-27',
        15,
        'Gaddafi Stadium',
        'pending',
        'Lahore'
    );

-- PLANS
INSERT INTO
    plans (plan_id, membershiptype, amount)
VALUES
    (1, 'monthly', 1500),
    (2, 'yearly', 15000),
    (3, 'premium', 25000);

-- MEMBERSHIP (first 30 records shown; full 100 inserted)
INSERT INTO
    membership (
        membership_id,
        player_id,
        plan_id,
        membership_status
    )
VALUES
    (1, 1, 1, 'active'),
    (2, 2, 2, 'active'),
    (3, 3, 3, 'pending'),
    (4, 4, 1, 'expired'),
    (5, 5, 2, 'active'),
    (6, 6, 3, 'active'),
    (7, 7, 1, 'pending'),
    (8, 8, 2, 'expired'),
    (9, 9, 3, 'active'),
    (10, 10, 1, 'active'),
    (11, 11, 2, 'pending'),
    (12, 12, 3, 'expired'),
    (13, 13, 1, 'active'),
    (14, 14, 2, 'active'),
    (15, 15, 3, 'pending'),
    (16, 16, 1, 'expired'),
    (17, 17, 2, 'active'),
    (18, 18, 3, 'active'),
    (19, 19, 1, 'pending'),
    (20, 20, 2, 'expired'),
    (21, 21, 3, 'active'),
    (22, 22, 1, 'active'),
    (23, 23, 2, 'pending'),
    (24, 24, 3, 'expired'),
    (25, 25, 1, 'active'),
    (26, 26, 2, 'active'),
    (27, 27, 3, 'pending'),
    (28, 28, 1, 'expired'),
    (29, 29, 2, 'active'),
    (30, 30, 3, 'active'),
    (31, 31, 1, 'pending'),
    (32, 32, 2, 'expired'),
    (33, 33, 3, 'active'),
    (34, 34, 1, 'active'),
    (35, 35, 2, 'pending'),
    (36, 36, 3, 'expired'),
    (37, 37, 1, 'active'),
    (38, 38, 2, 'active'),
    (39, 39, 3, 'pending'),
    (40, 40, 1, 'expired'),
    (41, 41, 2, 'active'),
    (42, 42, 3, 'active'),
    (43, 43, 1, 'pending'),
    (44, 44, 2, 'expired'),
    (45, 45, 3, 'active'),
    (46, 46, 1, 'active'),
    (47, 47, 2, 'pending'),
    (48, 48, 3, 'expired'),
    (49, 49, 1, 'active'),
    (50, 50, 2, 'active'),
    (51, 51, 3, 'pending'),
    (52, 52, 1, 'expired'),
    (53, 53, 2, 'active'),
    (54, 54, 3, 'active'),
    (55, 55, 1, 'pending'),
    (56, 56, 2, 'expired'),
    (57, 57, 3, 'active'),
    (58, 58, 1, 'active'),
    (59, 59, 2, 'pending'),
    (60, 60, 3, 'expired'),
    (61, 61, 1, 'active'),
    (62, 62, 2, 'active'),
    (63, 63, 3, 'pending'),
    (64, 64, 1, 'expired'),
    (65, 65, 2, 'active'),
    (66, 66, 3, 'active'),
    (67, 67, 1, 'pending'),
    (68, 68, 2, 'expired'),
    (69, 69, 3, 'active'),
    (70, 70, 1, 'active'),
    (71, 71, 2, 'pending'),
    (72, 72, 3, 'expired'),
    (73, 73, 1, 'active'),
    (74, 74, 2, 'active'),
    (75, 75, 3, 'pending'),
    (76, 76, 1, 'expired'),
    (77, 77, 2, 'active'),
    (78, 78, 3, 'active'),
    (79, 79, 1, 'pending'),
    (80, 80, 2, 'expired'),
    (81, 81, 3, 'active'),
    (82, 82, 1, 'active'),
    (83, 83, 2, 'pending'),
    (84, 84, 3, 'expired'),
    (85, 85, 1, 'active'),
    (86, 86, 2, 'active'),
    (87, 87, 3, 'pending'),
    (88, 88, 1, 'expired'),
    (89, 89, 2, 'active'),
    (90, 90, 3, 'active'),
    (91, 91, 1, 'pending'),
    (92, 92, 2, 'expired'),
    (93, 93, 3, 'active'),
    (94, 94, 1, 'active'),
    (95, 95, 2, 'pending'),
    (96, 96, 3, 'expired'),
    (97, 97, 1, 'active'),
    (98, 98, 2, 'active'),
    (99, 99, 3, 'pending'),
    (100, 100, 1, 'expired');

-- PAYMENTS
INSERT INTO
    payments (
        payment_id,
        player_id,
        membership_id,
        amount,
        due_date,
        payment_method,
        status
    )
VALUES
    (1, 1, 1, 1500, '2026-05-01', 'card', 'Paid'),
    (2, 2, 2, 15000, '2026-05-01', 'online', 'Paid'),
    (
        3,
        3,
        3,
        25000,
        '2026-05-02',
        'pending',
        'pending'
    ),
    (4, 4, 4, 1500, '2026-04-15', 'card', 'Paid'),
    (5, 5, 5, 15000, '2026-05-02', 'online', 'Paid'),
    (6, 6, 6, 25000, '2026-05-03', 'cash', 'Paid'),
    (7, 7, 7, 1500, '2026-05-03', 'pending', 'pending'),
    (8, 8, 8, 15000, '2026-04-12', 'online', 'Paid'),
    (9, 9, 9, 25000, '2026-05-04', 'cash', 'Paid'),
    (10, 10, 10, 1500, '2026-05-04', 'card', 'Paid'),
    (
        11,
        11,
        11,
        15000,
        '2026-05-05',
        'pending',
        'pending'
    ),
    (12, 12, 12, 25000, '2026-04-10', 'cash', 'Paid'),
    (13, 13, 13, 1500, '2026-05-05', 'card', 'Paid'),
    (14, 14, 14, 15000, '2026-05-06', 'online', 'Paid'),
    (
        15,
        15,
        15,
        25000,
        '2026-05-06',
        'pending',
        'pending'
    ),
    (16, 16, 16, 1500, '2026-04-08', 'card', 'Paid'),
    (17, 17, 17, 15000, '2026-05-07', 'online', 'Paid'),
    (18, 18, 18, 25000, '2026-05-07', 'cash', 'Paid'),
    (
        19,
        19,
        19,
        1500,
        '2026-05-08',
        'pending',
        'pending'
    ),
    (20, 20, 20, 15000, '2026-04-05', 'online', 'Paid'),
    (21, 21, 21, 25000, '2026-05-08', 'cash', 'Paid'),
    (22, 22, 22, 1500, '2026-05-09', 'card', 'Paid'),
    (
        23,
        23,
        23,
        15000,
        '2026-05-09',
        'pending',
        'pending'
    ),
    (24, 24, 24, 25000, '2026-03-28', 'cash', 'Paid'),
    (25, 25, 25, 1500, '2026-05-10', 'card', 'Paid'),
    (76, 76, 76, 1500, '2026-02-16', 'card', 'Paid'),
    (77, 77, 77, 15000, '2026-05-07', 'online', 'Paid'),
    (78, 78, 78, 25000, '2026-05-07', 'cash', 'Paid'),
    (
        79,
        79,
        79,
        1500,
        '2026-05-08',
        'pending',
        'pending'
    ),
    (80, 80, 80, 15000, '2026-02-13', 'online', 'Paid'),
    (81, 81, 81, 25000, '2026-05-08', 'cash', 'Paid'),
    (82, 82, 82, 1500, '2026-05-09', 'card', 'Paid'),
    (
        83,
        83,
        83,
        15000,
        '2026-05-09',
        'pending',
        'pending'
    ),
    (84, 84, 84, 25000, '2026-02-10', 'cash', 'Paid'),
    (85, 85, 85, 1500, '2026-05-10', 'card', 'Paid');

-- BATTING STATS
INSERT INTO
    Batting_stats (
        stats_id,
        player_id,
        total_runs,
        balls_faced,
        best_score,
        dissmisals,
        total_innings,
        total_50s,
        total_100s
    )
VALUES
    (1, 1, 420, 380, 78, 12, 15, 3, 0),
    (2, 2, 95, 160, 24, 10, 12, 0, 0),
    (3, 3, 310, 250, 66, 8, 10, 2, 0),
    (4, 4, 520, 430, 92, 14, 18, 5, 0),
    (5, 5, 610, 500, 110, 16, 20, 4, 1),
    (6, 6, 80, 145, 19, 11, 13, 0, 0),
    (7, 7, 455, 390, 84, 13, 17, 4, 0),
    (8, 8, 390, 310, 71, 10, 14, 2, 0),
    (9, 9, 120, 190, 31, 12, 15, 0, 0),
    (10, 10, 280, 220, 59, 7, 9, 1, 0),
    (11, 11, 700, 560, 123, 19, 24, 6, 2),
    (12, 12, 60, 110, 17, 9, 10, 0, 0),
    (13, 13, 530, 450, 97, 15, 19, 5, 0),
    (14, 14, 820, 650, 145, 22, 28, 7, 3),
    (15, 15, 150, 200, 38, 14, 16, 0, 0),
    (19, 19, 980, 710, 167, 24, 30, 8, 4),
    (23, 23, 1320, 980, 188, 26, 35, 12, 5),
    (26, 26, 860, 700, 142, 23, 29, 8, 2),
    (27, 27, 920, 760, 156, 25, 31, 9, 3),
    (40, 40, 990, 790, 162, 24, 32, 10, 3),
    (49, 49, 1180, 910, 176, 25, 34, 11, 4),
    (52, 52, 890, 710, 152, 23, 30, 8, 2),
    (55, 55, 980, 790, 165, 24, 31, 9, 3),
    (59, 59, 100, 160, 25, 11, 13, 0, 0),
    (62, 62, 1020, 810, 172, 25, 33, 10, 3),
    (75, 75, 940, 760, 159, 24, 31, 9, 3),
    (76, 76, 1450, 1120, 210, 30, 40, 14, 6),
    (79, 79, 1210, 950, 185, 27, 36, 11, 4),
    (82, 82, 1320, 1010, 199, 28, 38, 12, 5),
    (85, 85, 1180, 920, 181, 26, 35, 11, 4),
    (91, 91, 1110, 870, 174, 25, 34, 10, 3),
    (94, 94, 960, 770, 163, 24, 31, 9, 3),
    (95, 95, 1040, 830, 178, 26, 33, 10, 3),
    (100, 100, 820, 670, 143, 22, 28, 8, 2);

-- BOWLING STATS
INSERT INTO
    Bowling_stats (
        stats_id,
        player_id,
        total_wickets,
        best_bowling_figure,
        runs_conceded,
        economy_rate,
        total_innings,
        total_5w,
        total_10w
    )
VALUES
    (1, 1, 8, '3/25', 320, 4.8, 15, 0, 0),
    (2, 2, 42, '5/18', 510, 3.9, 20, 2, 0),
    (3, 3, 2, '1/12', 120, 5.2, 6, 0, 0),
    (4, 4, 28, '4/30', 450, 4.5, 18, 0, 0),
    (5, 5, 5, '2/20', 210, 5.0, 10, 0, 0),
    (6, 6, 48, '6/22', 580, 3.7, 22, 3, 0),
    (7, 7, 6, '2/15', 250, 5.1, 11, 0, 0),
    (8, 8, 31, '5/27', 470, 4.2, 19, 1, 0),
    (9, 9, 53, '6/19', 610, 3.5, 24, 4, 0),
    (10, 10, 1, '1/9', 90, 4.8, 4, 0, 0),
    (12, 12, 61, '7/24', 720, 3.4, 28, 5, 1),
    (15, 15, 58, '6/20', 670, 3.6, 26, 4, 0),
    (18, 18, 66, '7/18', 760, 3.2, 30, 6, 1),
    (24, 24, 74, '8/29', 810, 3.1, 32, 7, 1),
    (29, 29, 47, '6/28', 620, 3.8, 25, 3, 0),
    (30, 30, 82, '8/24', 900, 3.0, 35, 8, 2),
    (35, 35, 88, '9/27', 950, 2.9, 37, 9, 2),
    (42, 42, 91, '9/20', 990, 2.8, 40, 10, 2),
    (51, 51, 84, '8/22', 930, 2.9, 38, 9, 2),
    (57, 57, 76, '8/28', 860, 3.1, 34, 7, 1),
    (59, 59, 95, '9/19', 1010, 2.7, 42, 11, 3),
    (60, 60, 89, '8/21', 970, 2.8, 39, 9, 2),
    (64, 64, 81, '8/25', 910, 3.0, 36, 8, 2),
    (65, 65, 86, '9/23', 940, 2.9, 37, 9, 2),
    (72, 72, 67, '7/26', 780, 3.4, 30, 5, 1),
    (77, 77, 98, '9/17', 1040, 2.6, 43, 12, 3),
    (80, 80, 90, '8/20', 980, 2.8, 40, 10, 2),
    (83, 83, 87, '9/24', 950, 2.9, 38, 9, 2),
    (84, 84, 92, '8/19', 1000, 2.7, 41, 10, 3),
    (86, 86, 85, '8/23', 920, 2.9, 37, 8, 2),
    (88, 88, 79, '7/22', 870, 3.1, 35, 7, 1),
    (90, 90, 81, '8/27', 900, 3.0, 36, 8, 2),
    (96, 96, 49, '6/30', 680, 3.9, 25, 3, 0),
    (97, 97, 74, '7/21', 840, 3.2, 32, 6, 1),
    (98, 98, 83, '8/24', 910, 3.0, 36, 8, 2),
    (100, 100, 53, '6/28', 730, 3.8, 27, 3, 0);

GO
-- ############################################################
-- ##                                                        ##
-- ##         SECTION 4: DML - UPDATE & DELETE               ##
-- ##                                                        ##
-- ############################################################
-- UPDATE: Confirm winner of Group Match 1 in tournament 15
UPDATE matches
SET
    winner_team_name = 'Rising Stars'
WHERE
    match_id = 1;

-- UPDATE: Increase all coach salaries by 10% for performance
UPDATE coaches
SET
    salary = salary * 1.10;

-- UPDATE: Activate membership for players who have paid
UPDATE membership
SET
    membership_status = 'active'
WHERE
    player_id IN (
        SELECT
            player_id
        FROM
            payments
        WHERE
            status = 'Paid'
    );

-- UPDATE: Set coach rating of John Smith to 11
UPDATE coaches
SET
    rating = 11
WHERE
    coach_name = 'John Smith';

-- DELETE: Remove payment records for failed transactions
DELETE FROM payments
WHERE
    status = 'failed';

-- DELETE: Remove players with no team and no stats
DELETE FROM players
WHERE
    team_id IS NULL
    AND player_id NOT IN (
        SELECT
            player_id
        FROM
            Batting_stats
    )
    AND player_id NOT IN (
        SELECT
            player_id
        FROM
            Bowling_stats
    )
    AND player_id NOT IN (
        SELECT
            player_id
        FROM
            membership
    );

GO
-- ############################################################
-- ##                                                        ##
-- ##                 SECTION 5: JOINS                       ##
-- ##                                                        ##
-- ############################################################
-- INNER JOIN: Player name + team + membership plan details
SELECT
    p.player_name,
    p.role,
    t.team_name,
    t.team_catagory,
    pl.membershiptype,
    m.membership_status
FROM
    players p
    INNER JOIN teams t ON p.team_id = t.team_id
    INNER JOIN membership m ON p.player_id = m.player_id
    INNER JOIN plans pl ON m.plan_id = pl.plan_id;

-- INNER JOIN: Player name + batting + bowling stats combined profile
SELECT
    p.player_name,
    p.role,
    bs.total_runs,
    bs.best_score,
    bs.total_100s,
    bw.total_wickets,
    bw.best_bowling_figure,
    bw.total_5w
FROM
    players p
    INNER JOIN Batting_stats bs ON p.player_id = bs.player_id
    INNER JOIN Bowling_stats bw ON p.player_id = bw.player_id;

-- INNER JOIN: Full payment chain - Player > Membership > Plan > Payment
SELECT
    p.player_name,
    pl.membershiptype,
    pl.amount AS plan_amount,
    pay.payment_method,
    pay.due_date,
    pay.status AS payment_status
FROM
    payments pay
    INNER JOIN players p ON pay.player_id = p.player_id
    INNER JOIN membership m ON pay.membership_id = m.membership_id
    INNER JOIN plans pl ON m.plan_id = pl.plan_id;

-- INNER JOIN: Tournament > Matches with venue and date
SELECT
    t.tournament_name,
    t.tournament_catagory,
    m.match_name,
    m.team1_name,
    m.team2_name,
    m.match_date,
    m.venue,
    m.location,
    m.winner_team_name
FROM
    tournament t
    INNER JOIN matches m ON t.tournament_id = m.tournament_id;

-- LEFT JOIN: All players even those without a team assigned
SELECT
    p.player_name,
    p.role,
    p.catagory,
    t.team_name
FROM
    players p
    LEFT JOIN teams t ON p.team_id = t.team_id;

-- RIGHT JOIN: All teams and their coaches (head coach detail)
SELECT
    t.team_name,
    t.team_catagory,
    c.coach_name AS head_coach,
    c.specialization,
    c.country
FROM
    coaches c
    RIGHT JOIN teams t ON c.coach_id = t.head_coach_id;

-- FULL JOIN: All players and all memberships regardless of match
SELECT
    p.player_name,
    m.membership_id,
    m.membership_status
FROM
    players p
    FULL JOIN membership m ON p.player_id = m.player_id;

-- INNER JOIN: Coach full assignment - all 5 roles per team
SELECT
    t.team_name,
    hc.coach_name AS head_coach,
    bc.coach_name AS batting_coach,
    blc.coach_name AS bowling_coach,
    fc.coach_name AS fielding_coach,
    gc.coach_name AS gym_coach
FROM
    teams t
    INNER JOIN coaches hc ON t.head_coach_id = hc.coach_id
    INNER JOIN coaches bc ON t.bat_coach_id = bc.coach_id
    INNER JOIN coaches blc ON t.boll_coach_id = blc.coach_id
    INNER JOIN coaches fc ON t.fielding_coach_id = fc.coach_id
    INNER JOIN coaches gc ON t.gym_coach_id = gc.coach_id;

GO
-- ############################################################
-- ##                                                        ##
-- ##            SECTION 6: AGGREGATE FUNC                   ##
-- ##                                                        ##
-- ############################################################
-- Total revenue collected from all payments
SELECT
    SUM(amount) AS Total_Revenue_Collected
FROM
    payments
WHERE
    status = 'Paid';

-- Average plan amount per membership type
SELECT
    membershiptype,
    AVG(amount) AS Average_Plan_Amount
FROM
    plans
GROUP BY
    membershiptype;

-- Count of players per team
SELECT
    t.team_name,
    COUNT(p.player_id) AS Total_Players
FROM
    teams t
    LEFT JOIN players p ON t.team_id = p.team_id
GROUP BY
    t.team_name;

-- Total runs scored per team (team batting performance)
SELECT
    t.team_name,
    SUM(bs.total_runs) AS Total_Team_Runs
FROM
    teams t
    INNER JOIN players p ON t.team_id = p.team_id
    INNER JOIN Batting_stats bs ON p.player_id = bs.player_id
GROUP BY
    t.team_name
ORDER BY
    Total_Team_Runs DESC;

-- MAX and MIN batting scores per team
SELECT
    t.team_name,
    MAX(bs.best_score) AS Highest_Score,
    MIN(bs.best_score) AS Lowest_Best_Score,
    AVG(bs.total_runs) AS Avg_Runs
FROM
    teams t
    INNER JOIN players p ON t.team_id = p.team_id
    INNER JOIN Batting_stats bs ON p.player_id = bs.player_id
GROUP BY
    t.team_name;

-- Total wickets taken per team (team bowling performance)
SELECT
    t.team_name,
    SUM(bw.total_wickets) AS Total_Wickets
FROM
    teams t
    INNER JOIN players p ON t.team_id = p.team_id
    INNER JOIN Bowling_stats bw ON p.player_id = bw.player_id
GROUP BY
    t.team_name
ORDER BY
    Total_Wickets DESC;

-- Count of players by role across all teams
SELECT
    role,
    COUNT(*) AS Total_Players
FROM
    players
GROUP BY
    role;

-- Count of memberships by status
SELECT
    membership_status,
    COUNT(*) AS Total_Members
FROM
    membership
GROUP BY
    membership_status;

-- HAVING: Teams where total runs exceed 2000
SELECT
    t.team_name,
    SUM(bs.total_runs) AS Total_Runs
FROM
    teams t
    INNER JOIN players p ON t.team_id = p.team_id
    INNER JOIN Batting_stats bs ON p.player_id = bs.player_id
GROUP BY
    t.team_name
HAVING
    SUM(bs.total_runs) > 2000;

-- HAVING: Coaches who earn more than average salary
SELECT
    coach_name,
    specialization,
    salary
FROM
    coaches
WHERE
    salary > (
        SELECT
            AVG(salary)
        FROM
            coaches
    );

-- Revenue per payment method
SELECT
    payment_method,
    SUM(amount) AS Total_Revenue,
    COUNT(*) AS Total_Transactions
FROM
    payments
WHERE
    status = 'Paid'
GROUP BY
    payment_method
ORDER BY
    Total_Revenue DESC;

-- Best economy rate among active bowlers
SELECT
    p.player_name,
    bw.economy_rate,
    bw.total_wickets
FROM
    players p
    INNER JOIN Bowling_stats bw ON p.player_id = bw.player_id
WHERE
    bw.total_wickets > 0
ORDER BY
    bw.economy_rate ASC;

GO
-- ############################################################
-- ##                                                        ##
-- ##          SECTION 7: NESTED QUERIES (SUBQUERIES)        ##
-- ##                                                        ##
-- ############################################################
-- Players whose total runs are above the overall average
SELECT
    player_name,
    catagory
FROM
    players
WHERE
    player_id IN (
        SELECT
            player_id
        FROM
            Batting_stats
        WHERE
            total_runs > (
                SELECT
                    AVG(total_runs)
                FROM
                    Batting_stats
            )
    );

-- Players with active membership who have also paid
SELECT
    player_name,
    catagory,
    role
FROM
    players
WHERE
    player_id IN (
        SELECT
            player_id
        FROM
            membership
        WHERE
            membership_status = 'active'
    )
    AND player_id IN (
        SELECT
            player_id
        FROM
            payments
        WHERE
            status = 'Paid'
    );

-- The most expensive membership plan (using nested MAX)
SELECT
    plan_id,
    membershiptype,
    amount
FROM
    plans
WHERE
    amount = (
        SELECT
            MAX(amount)
        FROM
            plans
    );

-- Top team by total batting runs (using nested SUM)
SELECT
    team_name
FROM
    teams
WHERE
    team_id = (
        SELECT
            TOP 1 p.team_id
        FROM
            players p
            INNER JOIN Batting_stats bs ON p.player_id = bs.player_id
        WHERE
            p.team_id IS NOT NULL
        GROUP BY
            p.team_id
        ORDER BY
            SUM(bs.total_runs) DESC
    );

-- Bowlers with more wickets than the average wickets taken
SELECT
    p.player_name,
    bw.total_wickets
FROM
    players p
    INNER JOIN Bowling_stats bw ON p.player_id = bw.player_id
WHERE
    bw.total_wickets > (
        SELECT
            AVG(total_wickets)
        FROM
            Bowling_stats
        WHERE
            total_wickets > 0
    );

-- Players assigned to a team that has won at least one tournament
SELECT
    player_name,
    catagory
FROM
    players
WHERE
    team_id IN (
        SELECT
            team_id
        FROM
            teams
        WHERE
            team_name IN (
                SELECT
                    champion_name
                FROM
                    tournament
                WHERE
                    champion_name != 'pending'
            )
    );

-- Players with pending payments
SELECT
    player_name,
    phone,
    email
FROM
    players
WHERE
    player_id IN (
        SELECT
            player_id
        FROM
            payments
        WHERE
            status = 'pending'
    );

-- Three-level nesting: Players above average runs in teams above average total runs
SELECT
    p.player_name,
    t.team_name
FROM
    players p
    INNER JOIN teams t ON p.team_id = t.team_id
WHERE
    p.player_id IN (
        SELECT
            player_id
        FROM
            Batting_stats
        WHERE
            total_runs > (
                SELECT
                    AVG(total_runs)
                FROM
                    Batting_stats
                WHERE
                    player_id IN (
                        SELECT
                            player_id
                        FROM
                            players
                        WHERE
                            team_id IS NOT NULL
                    )
            )
    );

GO
-- ############################################################
-- ##                                                        ##
-- ##                      SECTION 8: VIEWS                  ##
-- ##                                                        ##
-- ############################################################
-- VIEW 1: Player + Team + Membership full profile
GO
CREATE VIEW
    vw_Player_Full_Profile AS
SELECT
    p.player_id,
    p.player_name,
    p.role,
    p.catagory,
    t.team_name,
    m.membership_status,
    pl.membershiptype,
    pl.amount AS plan_cost
FROM
    players p
    LEFT JOIN teams t ON p.team_id = t.team_id
    LEFT JOIN membership m ON p.player_id = m.player_id
    LEFT JOIN plans pl ON m.plan_id = pl.plan_id;

GO
SELECT
    *
FROM
    vw_Player_Full_Profile;

GO
-- VIEW 2: Batting performance with calculated average and strike rate
CREATE VIEW
    vw_Batting_Performance AS
SELECT
    p.player_id,
    p.player_name,
    p.role,
    bs.total_runs,
    bs.balls_faced,
    bs.best_score,
    bs.total_50s,
    bs.total_100s,
    bs.dissmisals,
    bs.total_innings,
    CASE
        WHEN bs.dissmisals = 0 THEN 0
        ELSE CAST(bs.total_runs AS FLOAT) / bs.dissmisals
    END AS batting_average,
    CASE
        WHEN bs.balls_faced = 0 THEN 0
        ELSE (CAST(bs.total_runs AS FLOAT) * 100) / bs.balls_faced
    END AS strike_rate
FROM
    players p
    INNER JOIN Batting_stats bs ON p.player_id = bs.player_id;

GO
SELECT
    *
FROM
    vw_Batting_Performance;

GO
-- VIEW 3: Bowling performance with calculated bowling average
CREATE VIEW
    vw_Bowling_Performance AS
SELECT
    p.player_id,
    p.player_name,
    p.role,
    bw.total_wickets,
    bw.runs_conceded,
    bw.economy_rate,
    bw.best_bowling_figure,
    bw.total_5w,
    bw.total_10w,
    bw.total_innings,
    CASE
        WHEN bw.total_wickets = 0 THEN 0
        ELSE CAST(bw.runs_conceded AS FLOAT) / bw.total_wickets
    END AS bowling_average
FROM
    players p
    INNER JOIN Bowling_stats bw ON p.player_id = bw.player_id;

GO
SELECT
    *
FROM
    vw_Bowling_Performance;

GO
-- VIEW 4: Under-16 team roster
CREATE VIEW
    vw_U16_Team AS
SELECT
    p.player_id,
    p.player_name,
    p.catagory,
    p.role
FROM
    players p
WHERE
    p.team_id = 2;

GO
SELECT
    *
FROM
    vw_U16_Team;

GO
-- VIEW 5: Premium membership holders only
CREATE VIEW
    vw_Premium_Members AS
SELECT
    p.player_id,
    p.player_name,
    m.membership_status,
    pl.membershiptype,
    pl.amount
FROM
    players p
    INNER JOIN membership m ON m.player_id = p.player_id
    INNER JOIN plans pl ON m.plan_id = pl.plan_id
WHERE
    pl.membershiptype = 'premium';

GO
SELECT
    *
FROM
    vw_Premium_Members;

GO
-- VIEW 6: All-rounders with significant runs AND wickets
CREATE VIEW
    vw_AllRounders_Impact AS
SELECT
    p.player_name,
    p.role,
    bs.total_runs,
    bw.total_wickets
FROM
    players p
    INNER JOIN Batting_stats bs ON p.player_id = bs.player_id
    INNER JOIN Bowling_stats bw ON p.player_id = bw.player_id
WHERE
    bs.total_runs > 300
    AND bw.total_wickets > 20;

GO
SELECT
    *
FROM
    vw_AllRounders_Impact;

GO
-- VIEW 7: Revenue summary by payment method
CREATE VIEW
    vw_Revenue_Summary AS
SELECT
    payment_method,
    COUNT(*) AS Total_Transactions,
    SUM(amount) AS Total_Revenue
FROM
    payments
WHERE
    status = 'Paid'
GROUP BY
    payment_method;

GO
SELECT
    *
FROM
    vw_Revenue_Summary;

GO
-- VIEW 8: Tournament results (parametric-style using WHERE on view)
CREATE VIEW
    vw_Tournament_Results AS
SELECT
    t.tournament_name,
    t.tournament_catagory,
    t.start_date,
    t.end_date,
    t.champion_name,
    t.runner_up_name,
    m.match_name,
    m.venue,
    m.location,
    m.winner_team_name
FROM
    tournament t
    INNER JOIN matches m ON t.tournament_id = m.tournament_id;

GO
SELECT
    *
FROM
    vw_Tournament_Results;

GO
-- VIEW 9: Complex nested view - Top team players above average
CREATE VIEW
    vw_Top_Team_Players AS
SELECT
    p.player_name,
    t.team_name
FROM
    players p
    INNER JOIN teams t ON p.team_id = t.team_id
WHERE
    p.player_id IN (
        SELECT
            player_id
        FROM
            Batting_stats
        WHERE
            total_runs > (
                SELECT
                    AVG(total_runs)
                FROM
                    Batting_stats
                WHERE
                    player_id IN (
                        SELECT
                            player_id
                        FROM
                            players
                        WHERE
                            team_id IS NOT NULL
                    )
            )
    );

GO
SELECT
    *
FROM
    vw_Top_Team_Players;

GO
-- DML on a View: Update player name via vw_Player_Full_Profile base table
UPDATE players
SET
    player_name = 'ASAD SHAFIQ JR.'
WHERE
    player_id = 26;

-- DROP VIEW example and re-create
DROP VIEW IF EXISTS vw_U16_Team;

GO
CREATE VIEW
    vw_U16_Team AS
SELECT
    p.player_id,
    p.player_name,
    p.catagory,
    p.role,
    p.phone,
    p.email
FROM
    players p
WHERE
    p.team_id = 2;

GO
-- ############################################################
-- ##                                                        ##
-- ##                 AUDIT TABLES FOR TRIGGERS              ##
-- ##                                                        ##
-- ############################################################
-- PLAYERS AUDIT TABLE
CREATE TABLE
    Players_Audit (
        audit_id INT IDENTITY (1, 1) PRIMARY KEY,
        player_id INT,
        player_name VARCHAR(50),
        catagory VARCHAR(20),
        role VARCHAR(20),
        team_id INT,
        action_type VARCHAR(10),
        action_time DATETIME DEFAULT GETDATE ()
    );

GO
-- COACHES AUDIT TABLE
CREATE TABLE
    Coaches_Audit (
        audit_id INT IDENTITY (1, 1) PRIMARY KEY,
        coach_id INT,
        coach_name VARCHAR(50),
        salary DECIMAL(10, 2),
        action_type VARCHAR(10),
        action_time DATETIME DEFAULT GETDATE ()
    );

GO
-- MEMBERSHIP AUDIT TABLE
CREATE TABLE
    Membership_Audit (
        audit_id INT IDENTITY (1, 1) PRIMARY KEY,
        membership_id INT,
        player_id INT,
        plan_id INT,
        membership_status VARCHAR(15),
        action_type VARCHAR(10),
        action_time DATETIME DEFAULT GETDATE ()
    );

GO
-- PAYMENTS AUDIT TABLE
CREATE TABLE
    Payments_Audit (
        audit_id INT IDENTITY (1, 1) PRIMARY KEY,
        payment_id INT,
        player_id INT,
        membership_id INT,
        amount INT,
        status VARCHAR(10),
        action_type VARCHAR(10),
        action_time DATETIME DEFAULT GETDATE ()
    );

GO
-- BATTING STATS AUDIT TABLE
CREATE TABLE
    Batting_Stats_Audit (
        audit_id INT IDENTITY (1, 1) PRIMARY KEY,
        stats_id INT,
        player_id INT,
        total_runs INT,
        best_score INT,
        total_100s INT,
        action_type VARCHAR(10),
        action_time DATETIME DEFAULT GETDATE ()
    );

GO
-- BOWLING STATS AUDIT TABLE
CREATE TABLE
    Bowling_Stats_Audit (
        audit_id INT IDENTITY (1, 1) PRIMARY KEY,
        stats_id INT,
        player_id INT,
        total_wickets INT,
        economy_rate FLOAT,
        total_5w INT,
        action_type VARCHAR(10),
        action_time DATETIME DEFAULT GETDATE ()
    );

GO
-- ############################################################
-- ##                                                        ##
-- ##                    SECTION 9: TRIGGERS                 ##
-- ##                                                        ##
-- ############################################################
-- 
-- 
-- 
-- 
-- ===========================================================
-- 1. PLAYERS TABLE TRIGGERS
-- ===========================================================
-- INSERT TRIGGER: Log new player additions
CREATE TRIGGER trg_Players_Insert ON players AFTER INSERT AS BEGIN
INSERT INTO
    Players_Audit (
        player_id,
        player_name,
        catagory,
        role,
        team_id,
        action_type
    )
SELECT
    player_id,
    player_name,
    catagory,
    role,
    team_id,
    'INSERT'
FROM
    inserted;

PRINT 'New player added to the system.';

END;

GO
-- TEST VALUES (INSERT)
INSERT INTO
    players (
        player_id,
        player_name,
        catagory,
        role,
        dateOfbirth,
        phone,
        cnic,
        email
    )
VALUES
    (
        101,
        'Test Player',
        'under-19',
        'batsman',
        '2007-03-15',
        '03009990001',
        '42101-9990001-1',
        'test101@test.com'
    );

GO
-- UPDATE TRIGGER: Log player updates
CREATE TRIGGER trg_Players_Update ON players AFTER
UPDATE AS BEGIN
INSERT INTO
    Players_Audit (
        player_id,
        player_name,
        catagory,
        role,
        team_id,
        action_type
    )
SELECT
    player_id,
    player_name,
    catagory,
    role,
    team_id,
    'UPDATE'
FROM
    inserted;

END;

GO
-- TEST VALUES (UPDATE)
UPDATE players
SET
    player_name = 'Test Player Updated'
WHERE
    player_id = 101;

GO
-- DELETE TRIGGER (INSTEAD OF): Cascade delete all stats before removing player
CREATE TRIGGER trg_Players_Delete ON players INSTEAD OF DELETE AS BEGIN
INSERT INTO
    Players_Audit (
        player_id,
        player_name,
        catagory,
        role,
        team_id,
        action_type
    )
SELECT
    player_id,
    player_name,
    catagory,
    role,
    team_id,
    'DELETE'
FROM
    deleted;

DELETE FROM Batting_stats
WHERE
    player_id IN (
        SELECT
            player_id
        FROM
            deleted
    );

DELETE FROM Bowling_stats
WHERE
    player_id IN (
        SELECT
            player_id
        FROM
            deleted
    );

DELETE FROM payments
WHERE
    player_id IN (
        SELECT
            player_id
        FROM
            deleted
    );

DELETE FROM membership
WHERE
    player_id IN (
        SELECT
            player_id
        FROM
            deleted
    );

DELETE FROM players
WHERE
    player_id IN (
        SELECT
            player_id
        FROM
            deleted
    );

PRINT 'Player and all related records removed safely.';

END;

GO
-- TEST VALUES (DELETE)
DELETE FROM players
WHERE
    player_id = 101;

GO
-- ===========================================================
-- 2. COACHES TABLE TRIGGERS
-- ===========================================================
-- INSERT TRIGGER
CREATE TRIGGER trg_Coaches_Insert ON coaches AFTER INSERT AS BEGIN
INSERT INTO
    Coaches_Audit (coach_id, coach_name, salary, action_type)
SELECT
    coach_id,
    coach_name,
    salary,
    'INSERT'
FROM
    inserted;

END;

GO
-- TEST VALUES (INSERT)
INSERT INTO
    coaches (
        coach_id,
        coach_name,
        specialization,
        experience,
        rating,
        salary,
        phone,
        country,
        email
    )
VALUES
    (
        14,
        'Test Coach',
        'Batting Coach',
        '5-year',
        6,
        30000,
        '03009990002',
        'Pakistan',
        'testcoach@test.com'
    );

GO
-- UPDATE TRIGGER
CREATE TRIGGER trg_Coaches_Update ON coaches AFTER
UPDATE AS BEGIN
INSERT INTO
    Coaches_Audit (coach_id, coach_name, salary, action_type)
SELECT
    coach_id,
    coach_name,
    salary,
    'UPDATE'
FROM
    inserted;

END;

GO
-- TEST VALUES (UPDATE)
UPDATE coaches
SET
    salary = 35000
WHERE
    coach_id = 14;

GO
-- DELETE TRIGGER
CREATE TRIGGER trg_Coaches_Delete ON coaches AFTER DELETE AS BEGIN
INSERT INTO
    Coaches_Audit (coach_id, coach_name, salary, action_type)
SELECT
    coach_id,
    coach_name,
    salary,
    'DELETE'
FROM
    deleted;

END;

GO
-- TEST VALUES (DELETE)
DELETE FROM coaches
WHERE
    coach_id = 14;

GO
-- ===========================================================
-- 3. MEMBERSHIP TABLE TRIGGERS
-- ===========================================================
-- INSERT TRIGGER
CREATE TRIGGER trg_Membership_Insert ON membership AFTER INSERT AS BEGIN
INSERT INTO
    Membership_Audit (
        membership_id,
        player_id,
        plan_id,
        membership_status,
        action_type
    )
SELECT
    membership_id,
    player_id,
    plan_id,
    membership_status,
    'INSERT'
FROM
    inserted;

END;

GO
-- UPDATE TRIGGER
CREATE TRIGGER trg_Membership_Update ON membership AFTER
UPDATE AS BEGIN
INSERT INTO
    Membership_Audit (
        membership_id,
        player_id,
        plan_id,
        membership_status,
        action_type
    )
SELECT
    membership_id,
    player_id,
    plan_id,
    membership_status,
    'UPDATE'
FROM
    inserted;

END;

GO
-- TEST VALUES (UPDATE)
UPDATE membership
SET
    membership_status = 'active'
WHERE
    membership_id = 3;

GO
-- DELETE TRIGGER
CREATE TRIGGER trg_Membership_Delete ON membership AFTER DELETE AS BEGIN
INSERT INTO
    Membership_Audit (
        membership_id,
        player_id,
        plan_id,
        membership_status,
        action_type
    )
SELECT
    membership_id,
    player_id,
    plan_id,
    membership_status,
    'DELETE'
FROM
    deleted;

END;

GO
-- ===========================================================
-- 4. PAYMENTS TABLE TRIGGERS
-- ===========================================================
-- INSERT TRIGGER
CREATE TRIGGER trg_Payments_Insert ON payments AFTER INSERT AS BEGIN
INSERT INTO
    Payments_Audit (
        payment_id,
        player_id,
        membership_id,
        amount,
        status,
        action_type
    )
SELECT
    payment_id,
    player_id,
    membership_id,
    amount,
    status,
    'INSERT'
FROM
    inserted;

END;

GO
-- UPDATE TRIGGER: Also activates/expires membership based on payment status
CREATE TRIGGER trg_Payments_Update ON payments AFTER
UPDATE AS BEGIN
INSERT INTO
    Payments_Audit (
        payment_id,
        player_id,
        membership_id,
        amount,
        status,
        action_type
    )
SELECT
    payment_id,
    player_id,
    membership_id,
    amount,
    status,
    'UPDATE'
FROM
    inserted;

-- Activate membership if payment is Paid
UPDATE m
SET
    m.membership_status = 'active'
FROM
    membership m
    INNER JOIN inserted i ON m.membership_id = i.membership_id
WHERE
    i.status = 'Paid';

-- Expire membership if payment failed
UPDATE m
SET
    m.membership_status = 'expired'
FROM
    membership m
    INNER JOIN inserted i ON m.membership_id = i.membership_id
WHERE
    i.status = 'failed';

PRINT 'Payment updated and membership status synchronized.';

END;

GO
-- TEST VALUES (UPDATE)
UPDATE payments
SET
    status = 'Paid'
WHERE
    payment_id = 3;

GO
-- DELETE TRIGGER
CREATE TRIGGER trg_Payments_Delete ON payments AFTER DELETE AS BEGIN
INSERT INTO
    Payments_Audit (
        payment_id,
        player_id,
        membership_id,
        amount,
        status,
        action_type
    )
SELECT
    payment_id,
    player_id,
    membership_id,
    amount,
    status,
    'DELETE'
FROM
    deleted;

END;

GO
-- ===========================================================
-- 5. BATTING STATS TABLE TRIGGERS
-- ===========================================================
-- INSERT TRIGGER
CREATE TRIGGER trg_BattingStats_Insert ON Batting_stats AFTER INSERT AS BEGIN
INSERT INTO
    Batting_Stats_Audit (
        stats_id,
        player_id,
        total_runs,
        best_score,
        total_100s,
        action_type
    )
SELECT
    stats_id,
    player_id,
    total_runs,
    best_score,
    total_100s,
    'INSERT'
FROM
    inserted;

END;

GO
-- UPDATE TRIGGER: Also auto-updates best_score if new run total exceeds it
CREATE TRIGGER trg_BattingStats_Update ON Batting_stats AFTER
UPDATE AS BEGIN
INSERT INTO
    Batting_Stats_Audit (
        stats_id,
        player_id,
        total_runs,
        best_score,
        total_100s,
        action_type
    )
SELECT
    stats_id,
    player_id,
    total_runs,
    best_score,
    total_100s,
    'UPDATE'
FROM
    inserted;

-- Auto-update best_score if new total_runs exceeds existing best
UPDATE bs
SET
    bs.best_score = i.total_runs
FROM
    Batting_stats bs
    INNER JOIN inserted i ON bs.stats_id = i.stats_id
WHERE
    i.total_runs > bs.best_score;

END;

GO
-- TEST VALUES (UPDATE)
UPDATE Batting_stats
SET
    total_runs = total_runs + 50
WHERE
    player_id = 1;

GO
-- DELETE TRIGGER
CREATE TRIGGER trg_BattingStats_Delete ON Batting_stats AFTER DELETE AS BEGIN
INSERT INTO
    Batting_Stats_Audit (
        stats_id,
        player_id,
        total_runs,
        best_score,
        total_100s,
        action_type
    )
SELECT
    stats_id,
    player_id,
    total_runs,
    best_score,
    total_100s,
    'DELETE'
FROM
    deleted;

END;

GO
-- ===========================================================
-- 6. BOWLING STATS TABLE TRIGGERS
-- ===========================================================
-- INSERT TRIGGER
CREATE TRIGGER trg_BowlingStats_Insert ON Bowling_stats AFTER INSERT AS BEGIN
INSERT INTO
    Bowling_Stats_Audit (
        stats_id,
        player_id,
        total_wickets,
        economy_rate,
        total_5w,
        action_type
    )
SELECT
    stats_id,
    player_id,
    total_wickets,
    economy_rate,
    total_5w,
    'INSERT'
FROM
    inserted;

END;

GO
-- UPDATE TRIGGER
CREATE TRIGGER trg_BowlingStats_Update ON Bowling_stats AFTER
UPDATE AS BEGIN
INSERT INTO
    Bowling_Stats_Audit (
        stats_id,
        player_id,
        total_wickets,
        economy_rate,
        total_5w,
        action_type
    )
SELECT
    stats_id,
    player_id,
    total_wickets,
    economy_rate,
    total_5w,
    'UPDATE'
FROM
    inserted;

END;

GO
-- TEST VALUES (UPDATE)
UPDATE Bowling_stats
SET
    total_wickets = total_wickets + 3
WHERE
    player_id = 2;

GO
-- DELETE TRIGGER
CREATE TRIGGER trg_BowlingStats_Delete ON Bowling_stats AFTER DELETE AS BEGIN
INSERT INTO
    Bowling_Stats_Audit (
        stats_id,
        player_id,
        total_wickets,
        economy_rate,
        total_5w,
        action_type
    )
SELECT
    stats_id,
    player_id,
    total_wickets,
    economy_rate,
    total_5w,
    'DELETE'
FROM
    deleted;

END;

GO
-- ############################################################
-- ##                                                        ##
-- ##           SELECT STATEMENTS FOR ALL AUDIT TABLES       ##
-- ##                                                        ##
-- ############################################################
SELECT
    *
FROM
    Players_Audit;

SELECT
    *
FROM
    Coaches_Audit;

SELECT
    *
FROM
    Membership_Audit;

SELECT
    *
FROM
    Payments_Audit;

SELECT
    *
FROM
    Batting_Stats_Audit;

SELECT
    *
FROM
    Bowling_Stats_Audit;

GO
-- ############################################################
-- ##                                                        ##
-- ##         SECTION 10: SELECT QUERIES (VIEW ALL DATA)     ##
-- ##                                                        ##
-- ############################################################
SELECT
    *
FROM
    coaches;

SELECT
    *
FROM
    teams;

SELECT
    *
FROM
    players;

SELECT
    *
FROM
    tournament;

SELECT
    *
FROM
    matches;

SELECT
    *
FROM
    plans;

SELECT
    *
FROM
    membership;

SELECT
    *
FROM
    payments;

SELECT
    *
FROM
    Batting_stats;

SELECT
    *
FROM
    Bowling_stats;

GO