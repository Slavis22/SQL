--Vytvorenie databázy
CREATE DATABASE shifts

--Tabuľka Kalendár
CREATE TABLE Kalendar (
    datum DATE NOT NULL PRIMARY KEY,
    den NVARCHAR(20) NOT NULL,
    cislo_dna_v_tyzdni INT NOT NULL,
    mesiac INT NOT NULL,
    nazov_mesiaca NVARCHAR(20),
    rok INT NOT NULL,
    vikend BIT NOT NULL
);
--Názvy mesiacov
UPDATE Kalendar
SET nazov_mesiaca =
CASE mesiac
    WHEN 1 THEN 'Január'
    WHEN 2 THEN 'Február'
    WHEN 3 THEN 'Marec'
    WHEN 4 THEN 'Apríl'
    WHEN 5 THEN 'Máj'
    WHEN 6 THEN 'Jún'
    WHEN 7 THEN 'Júl'
    WHEN 8 THEN 'August'
    WHEN 9 THEN 'September'
    WHEN 10 THEN 'Október'
    WHEN 11 THEN 'November'
    WHEN 12 THEN 'December'
END;

select * from Kalendar where rok = '2026' and mesiac = '5'
--Tabuľka Sviatky
CREATE TABLE Sviatky (
    datum DATE NOT NULL PRIMARY KEY,
    nazov NVARCHAR(100) NOT NULL
CONSTRAINT FK_Sviatky_Kalendar
FOREIGN KEY (datum)
REFERENCES Kalendar(datum)
);

SET DATEFIRST 1;      -- 1 = Pondelok je prvý deň v týždni
SET LANGUAGE Slovak;  -- slovenské názvy dní

DECLARE @StartDate DATE = '2024-01-01';
DECLARE @EndDate DATE = '2030-12-31';

;WITH Dates AS (
    SELECT @StartDate AS datum
    UNION ALL
    SELECT DATEADD(DAY, 1, datum)
    FROM Dates
    WHERE datum < @EndDate
)

INSERT INTO Kalendar (datum, den, cislo_dna_v_tyzdni, mesiac, rok, vikend)
SELECT
    datum,
    DATENAME(WEEKDAY, datum) AS den,             -- slovenský názov dňa
    DATEPART(WEEKDAY, datum) AS cislo_dna_v_tyzdni, -- 1 = Pondelok
    MONTH(datum) AS mesiac,
    YEAR(datum) AS rok,
    CASE 
        WHEN DATEPART(WEEKDAY, datum) IN (6,7) THEN 1  -- Sobota, Nedeľa
        ELSE 0
    END AS vikend
FROM Dates
OPTION (MAXRECURSION 0);

select * from Kalendar where rok = '2026' AND mesiac = '8'
select * from Sviatky
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-01-01', 'Deň vzniku Slovenskej republiky');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-01-06', 'Zjavenie Pána (Traja králi)');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-04-03', 'Veľký piatok');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-04-06', 'Veľkonočný pondelok');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-05-01', 'Sviatok práce');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-05-08', 'Deň víťazstva nad fašizmom');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-07-05', 'Sviatok svätých Cyrila a Metoda');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-08-29', 'Výročie Slovenského národného povstania');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-09-01', 'Deň Ústavy Slovenskej republiky');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-09-15', 'Sedembolestná Panna Mária');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-11-01', 'Sviatok všetkých svätých');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-11-17', 'Deň boja za slobodu a demokraciu');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-12-24', 'Štedrý deň');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-12-25', 'Prvý sviatok vianočný');
INSERT INTO Sviatky (datum, nazov) VALUES ('2026-12-26', 'Druhý sviatok vianočný');

--Tabuľka Úväzok
CREATE TABLE Uvazok (
    ID_uvazok CHAR(1) NOT NULL,
    typ_uvazku NVARCHAR(50) NOT NULL,
    koeficient DECIMAL(4,2) NOT NULL,
    
    CONSTRAINT PK_Uvazok PRIMARY KEY (ID_uvazok),
    CONSTRAINT CHK_Uvazok_ID CHECK (ID_uvazok LIKE '[0-9]')
);

INSERT INTO Uvazok (ID_uvazok, typ_uvazku, koeficient)
VALUES 
('1', 'plný', 1.00),
('2', 'polovičný', 0.50),
('3', 'štvrtinový', 0.25);

--Tabuľka Pozícia
CREATE TABLE Pozicia (
    ID_pozicia CHAR(1) NOT NULL,
    nazovpozicie NVARCHAR(100) NOT NULL,
    
    CONSTRAINT PK_Pozicia PRIMARY KEY (ID_pozicia),
    CONSTRAINT CHK_Pozicia_ID CHECK (ID_pozicia LIKE '[0-9]')
);

INSERT INTO Pozicia (ID_pozicia, nazovpozicie)
VALUES 
('1', 'Sestra'),
('2', 'Praktická sestra'),
('4', 'Vrchná sestra'),
('3', 'Ošetrovateľ');

--Tabuľka Zamestnanec
CREATE TABLE Zamestnanec (
    ID_zamestnanec CHAR(6) NOT NULL,
    Meno NVARCHAR(50) NOT NULL,
    Priezvisko NVARCHAR(50) NOT NULL,
    ID_uvazok CHAR(1) NOT NULL,
    ID_pozicia CHAR(1) NOT NULL,
    
    CONSTRAINT PK_Zamestnanec PRIMARY KEY (ID_zamestnanec),
    
    CONSTRAINT FK_Zamestnanec_Uvazok 
        FOREIGN KEY (ID_uvazok) REFERENCES Uvazok(ID_uvazok),
        
    CONSTRAINT FK_Zamestnanec_Pozicia 
        FOREIGN KEY (ID_pozicia) REFERENCES Pozicia(ID_pozicia),
        
    CONSTRAINT CHK_Zamestnanec_ID CHECK (ID_zamestnanec LIKE '[0-9][0-9][0-9][0-9][0-9][0-9]')
);

INSERT INTO Zamestnanec (ID_zamestnanec, Meno, Priezvisko, ID_uvazok, ID_pozicia)
VALUES
('100001', 'Anna', 'Kováčová', '1', '1'),
('100002', 'Mária', 'Horvátová', '2', '1'),
('100003', 'Petra', 'Novakova', '1', '2'),
('100004', 'Lucia', 'Vargová', '3', '2'),
('100005', 'Jana', 'Tothová', '2', '3'),
('100006', 'Monika', 'Králova', '1', '3'),
('100007', 'Monika', 'Mokrá', '1', '4');


CREATE TABLE Poziadavok (
    ID_poziadavok INT IDENTITY(1,1) NOT NULL,
    ID_zamestnanec CHAR(6) NOT NULL,
    datum DATE NOT NULL,
    
    CONSTRAINT PK_Poziadavok PRIMARY KEY (ID_poziadavok),
    
    CONSTRAINT FK_Poziadavok_Zamestnanec
        FOREIGN KEY (ID_zamestnanec)
        REFERENCES Zamestnanec(ID_zamestnanec)
);

INSERT INTO Poziadavok (ID_zamestnanec, datum)
VALUES
('100001', '2026-02-03'),
('100002', '2026-02-05'),
('100003', '2026-02-10'),
('100004', '2026-02-12'),
('100005', '2026-02-15'),
('100006', '2026-02-18'),
('100001', '2026-02-20'),
('100002', '2026-02-22'),
('100003', '2026-02-24'),
('100004', '2026-02-26'),
('100001', '2026-02-26'); --test duplicitneho datumu 

-- Tabuľka služby
CREATE TABLE Sluzba (
    ID_sluzba INT IDENTITY(1,1) NOT NULL,
    datum DATE NOT NULL,
    typ_sluzby CHAR(1) NOT NULL,   -- D = denná, N = nočná
    ID_zamestnanec CHAR(6) NULL,
    
    CONSTRAINT PK_Sluzba PRIMARY KEY (ID_sluzba),

    CONSTRAINT FK_Sluzba_Zamestnanec
        FOREIGN KEY (ID_zamestnanec)
        REFERENCES Zamestnanec(ID_zamestnanec),

    CONSTRAINT CHK_typ_sluzby 
        CHECK (typ_sluzby IN ('D','N'))
);
--3 denné a 2 nočné služby 
DECLARE @StartDate2 DATE = '2026-01-01';
DECLARE @EndDate2 DATE = '2026-12-31';

;WITH Dates AS (
    SELECT @StartDate2 AS datum
    UNION ALL
    SELECT DATEADD(DAY, 1, datum)
    FROM Dates
    WHERE datum < @EndDate2
)

INSERT INTO Sluzba (datum, typ_sluzby)
SELECT datum, 'D'
FROM Dates
CROSS JOIN (VALUES (1),(2),(3)) AS D(n)

UNION ALL

SELECT datum, 'N'
FROM Dates
CROSS JOIN (VALUES (1),(2)) AS N(n)

OPTION (MAXRECURSION 366);

--Priradenie služby zamestnancovi

DECLARE @Datum_zmena DATE = '2026-01-01'; --pridanie sviatku
DECLARE @Zamestnanec_zmena VARCHAR(6) = '100005';
DECLARE @Typ_zmena VARCHAR(1) = 'N';
UPDATE Sluzba
SET ID_Zamestnanec = @Zamestnanec_zmena
WHERE ID_sluzba = (
    SELECT TOP 1 ID_sluzba
    FROM Sluzba
    WHERE datum = @Datum_zmena
      AND typ_sluzby = @Typ_zmena
      AND ID_Zamestnanec IS NULL
    ORDER BY ID_sluzba
);


--Úprava cudzích kľúčov
ALTER TABLE Poziadavok
DROP CONSTRAINT FK_Poziadavok_Zamestnanec;

ALTER TABLE Poziadavok
ADD CONSTRAINT FK_Poziadavok_Zamestnanec
FOREIGN KEY (ID_zamestnanec)
REFERENCES Zamestnanec(ID_zamestnanec)
ON DELETE CASCADE;

ALTER TABLE Sluzba
DROP CONSTRAINT FK_Sluzba_Zamestnanec;

ALTER TABLE Sluzba
ADD CONSTRAINT FK_Sluzba_Zamestnanec
FOREIGN KEY (ID_zamestnanec)
REFERENCES Zamestnanec(ID_zamestnanec)
ON DELETE SET NULL;
