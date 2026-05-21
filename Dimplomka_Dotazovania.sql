--Pracovny fond podla uvazku 1 zamestnanca
DECLARE @Rok INT = 2026;
DECLARE @Mesiac INT = 5;
DECLARE @ID_zamestnanca CHAR(6) = '100001';
SELECT 
    z.ID_zamestnanec,
    z.Priezvisko,
    k.rok,
    k.mesiac,
    COUNT(*) AS pocet_pracovnych_dni,
    COUNT(*) * 6.7 AS pracovny_fond,
    COUNT(*) * 6.7 * u.koeficient AS pracovny_fond_podla_uvazku,
    (COUNT(*) *6.7 * u.koeficient) / 11.5 as pocet_sluzieb
FROM Zamestnanec z
JOIN Uvazok u ON z.ID_uvazok = u.ID_uvazok
JOIN Kalendar k ON k.rok = @Rok 
                --AND k.mesiac = @Mesiac
                AND k.vikend = 0
WHERE z.ID_zamestnanec = @ID_zamestnanca
GROUP BY 
    z.ID_zamestnanec,
    z.Priezvisko,
    k.rok,
    k.mesiac,
    u.koeficient
ORDER BY z.Priezvisko;

--Poziadavky zamestnancov na volne dni
DECLARE @Mesiac INT = 2;
SELECT
z.ID_zamestnanec, 
z.Priezvisko, 
p.datum 
FROM Zamestnanec z
LEFT JOIN Poziadavok p ON z.ID_zamestnanec=p.ID_zamestnanec
LEFT JOIN Kalendar k ON k.datum = p.datum
WHERE k.mesiac = @Mesiac


--Dotaz na sviatky v mesiaci
SELECT 
    k.datum,
    k.den,
    k.mesiac,
    k.rok,
    k.vikend,
    CASE 
        WHEN s.datum IS NOT NULL THEN 1 
        ELSE 0 
    END AS je_sviatok,
    s.nazov AS nazov_sviatku
FROM Kalendar k
LEFT JOIN Sviatky s 
    ON k.datum = s.datum 
    WHERE mesiac = '5' AND k.rok = '2026'
ORDER BY k.datum 

--rozdelenie sluzieb na konkretny den

select s.datum,s.typ_sluzby,s.ID_zamestnanec,z.Priezvisko,p.nazovpozicie
from Sluzba s
LEFT JOIN Zamestnanec z on s.ID_zamestnanec=z.ID_zamestnanec
LEFT JOIN Pozicia p on p.ID_pozicia=z.ID_pozicia
where datum = '2026-03-13'
ORDER BY typ_sluzby

INSERT INTO Sluzba (datum,typ_sluzby) VALUES ('2026-03-13','D')

--pocet sluzieb zamestnancov v mesiaci 
select k.mesiac,z.Priezvisko,COUNT(s.typ_sluzby)as pocet_sluzieb,s.typ_sluzby  from Sluzba s
JOIN Kalendar k ON k.datum=s.datum
JOIN Zamestnanec z ON z.ID_zamestnanec=s.ID_zamestnanec
where s.ID_zamestnanec = '100001' AND k.mesiac = '5'
GROUP BY z.Priezvisko, k.mesiac, s.typ_sluzby
--pocet odrobenych sviatkov zamestnancov 
SELECT 
    z.ID_zamestnanec,
    z.Priezvisko,
    COUNT(*) AS pocet_sluzieb_na_sviatok
FROM Sluzba s
JOIN Zamestnanec z 
    ON s.ID_zamestnanec = z.ID_zamestnanec
JOIN Sviatky sv 
    ON s.datum = sv.datum
GROUP BY 
    z.ID_zamestnanec,
    z.Priezvisko
ORDER BY 
    pocet_sluzieb_na_sviatok DESC;

--vsetky sluzby zamestnanca
SELECT z.Priezvisko,s.datum,k.cislo_dna_v_tyzdni,sv.nazov FROM Zamestnanec z 
JOIN Sluzba s ON s.ID_zamestnanec=z.ID_zamestnanec
JOIN Kalendar k ON k.datum=s.datum
LEFT JOIN Sviatky sv ON sv.datum = k.datum
WHERE z.ID_zamestnanec = '100004'

select * from Zamestnanec

--pocet vikendov 
SELECT 
    z.ID_zamestnanec,
    z.Priezvisko,
    COUNT(*) AS pocet_sluzieb_na_vikend
FROM Sluzba s
JOIN Zamestnanec z 
    ON s.ID_zamestnanec = z.ID_zamestnanec
JOIN Kalendar k 
    ON s.datum = k.datum
WHERE k.vikend= '1' AND k.mesiac = '5'
GROUP BY 
    z.ID_zamestnanec,
    z.Priezvisko
ORDER BY 
    pocet_sluzieb_na_vikend DESC;

--pocet odrobenych hodin
WITH pocet_hodin AS (
    SELECT z.Priezvisko,s.datum,k.cislo_dna_v_tyzdni,sv.nazov FROM Zamestnanec z 
JOIN Sluzba s ON s.ID_zamestnanec=z.ID_zamestnanec
JOIN Kalendar k ON k.datum=s.datum
LEFT JOIN Sviatky sv ON sv.datum = k.datum
WHERE k.mesiac='5' 
)
SELECT Priezvisko,COUNT(*) * 11.5 AS hodiny
FROM pocet_hodin
GROUP BY Priezvisko


select * from Zamestnanec

--pocet odpracovanych sviatkov vsetkych zamestnancov

SELECT z.ID_zamestnanec,z.Priezvisko, COUNT(*) AS 'Pocet odrobenych sviatkov' FROM Zamestnanec z
JOIN Sluzba s ON z.ID_zamestnanec = s.ID_zamestnanec
JOIN Sviatky sv ON s.datum = sv.datum
WHERE MONTH(s.datum) = '1'
GROUP BY Priezvisko, z.ID_zamestnanec


--pocet odpracovanych vikendov vsetkych zamestnancov

SELECT z.ID_zamestnanec,z.Priezvisko, COUNT(*) AS 'Počet odpracovaných víkendov' FROM Zamestnanec z
JOIN Sluzba s ON z.ID_zamestnanec = s.ID_zamestnanec
JOIN Kalendar k ON s.datum = k.datum
WHERE MONTH(s.datum) = '5' AND k.vikend = '1'
GROUP BY Priezvisko, z.ID_zamestnanec


--nadcasy
WITH odpracovane AS (
    SELECT 
        z.ID_zamestnanec,
        z.Priezvisko,
        COUNT(*) * 11.5 AS odpracovane_hodiny
    FROM Zamestnanec z
    JOIN Sluzba s ON s.ID_zamestnanec = z.ID_zamestnanec
    JOIN Kalendar k ON k.datum = s.datum
    WHERE k.rok = 2026
      AND k.mesiac = 5
    GROUP BY z.ID_zamestnanec, z.Priezvisko
),

fond AS (
    SELECT 
        z.ID_zamestnanec,
        z.Priezvisko,
        COUNT(*) * 6.7 * u.koeficient AS pracovny_fond
    FROM Zamestnanec z
    JOIN Uvazok u ON z.ID_uvazok = u.ID_uvazok
    JOIN Kalendar k ON k.rok = 2026
                    AND k.mesiac = 5
                    AND k.vikend = 0
    GROUP BY z.ID_zamestnanec, z.Priezvisko, u.koeficient
)

SELECT 
    f.ID_zamestnanec,
    f.Priezvisko,
    o.odpracovane_hodiny,
    f.pracovny_fond,
    o.odpracovane_hodiny - f.pracovny_fond AS nadcasy
FROM fond f
LEFT JOIN odpracovane o 
    ON f.ID_zamestnanec = o.ID_zamestnanec;