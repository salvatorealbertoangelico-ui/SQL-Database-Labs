CREATE DATABASE IF NOT EXISTS attori;

USE attori;

CREATE TABLE IF NOT EXISTS attori(
codAttore INT PRIMARY KEY,
nome VARCHAR(255),
annoNascita INT,
nazionalita CHAR(3)
);



CREATE TABLE IF NOT EXISTS film (
codFilm INT PRIMARY KEY,
titolo VARCHAR(255),
annoProduzione INT,
nazionalita CHAR(3),
regista VARCHAR(255),
genere VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS recita(
codAttore INT,
codFilm INT,
PRIMARY KEY (codAttore,CodFilm),
FOREIGN KEY (codAttore) REFERENCES attori(codAttore),
FOREIGN KEY (codFilm) REFERENCES film(codFilm)
);

CREATE TABLE IF NOT EXISTS sale(
codSala INT PRIMARY KEY,
posti INT,
nome VARCHAR(255),
citta VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS proiezioni (
codProiezione INT PRIMARY KEY,
codFilm INT,
codSala INT,
incasso INT,
dataProiezione DATE,
FOREIGN KEY (codFilm) REFERENCES film(codFilm),
FOREIGN KEY (codSala) REFERENCES sale(codSala)
);

/*Il nome di tutte le sale in una data città;*/


DROP PROCEDURE IF EXISTS q1;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q1(IN citta_in VARCHAR(255))
BEGIN
		SELECT S.nome
		FROM sale S
		WHERE S.citta = citta_in;
END //

DELIMITER ; 

CALL q1 ('Roma');

/*Il titolo ed il genere di film proiettati in un dato giorno;*/

DROP PROCEDURE IF EXISTS q2a;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q2a(IN giorno_in INT)
BEGIN
		SELECT F.titolo, F.genere
		FROM proiezioni P
		JOIN film F ON (F.codFilm = P.codFilm)
		WHERE DAY(P.dataProiezione) = giorno_in;
END //

DELIMITER ; 

CALL q2a (11);

/*Il titolo ed il genere di film proiettati in un dato giorno;*/

DROP PROCEDURE IF EXISTS q2b;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q2b(IN data_in DATE)
BEGIN
		SELECT F.titolo, F.genere
		FROM proiezioni P
		JOIN film F ON (F.codFilm = P.codFilm)
		WHERE data_in = P.dataProiezione;
END //

DELIMITER ; 

CALL q2b ('2017-12-11');

/*Il titolo dei film in cui recitano due specifici attori;*/

DROP PROCEDURE IF EXISTS q3;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q3(IN codAtt1 INT, IN codAtt2 INT)
BEGIN
    SELECT F.titolo
    FROM recita R
    JOIN recita R1 ON R.codFilm = R1.codFilm
    JOIN film F ON F.codFilm = R.codFilm
    WHERE R.codAttore = codAtt1 AND R1.codAttore = codAtt2;
END //

DELIMITER ;


CALL q3 (1,2);


/*Per ogni film di un dato regista, il titolo del film, il numero totale di proiezioni in una data
città e il relativo incasso;*/

DROP PROCEDURE IF EXISTS q4;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q4(IN regist VARCHAR(255),IN citt VARCHAR(255))
BEGIN
		SELECT F.titolo, COUNT(P.codProiezione) AS numProiezioni, SUM(P.incasso) AS incassi
		FROM film F
		JOIN proiezioni P ON (P.codFilm = F.codFilm)
		JOIN sale S ON (S.codSala = P.codSala)
		WHERE F.regista = regist AND S.citta = citt
		GROUP BY F.codFilm;
END //

DELIMITER ; 

CALL q4('Gabriele Muccino', 'Napoli');

/*I titoli dei film che non sono mai stati proiettati in una data città e quelli che sono stati proiettati
SOLO in quella città (le operazioni devono essere fatte entrambe o nessuna delle due);*/


DROP PROCEDURE IF EXISTS q5;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q5(IN citt VARCHAR(255))
BEGIN
    
    SELECT DISTINCT F.titolo
    FROM film F
    WHERE F.codFilm NOT IN (
        SELECT P.codFilm
        FROM proiezioni P
        JOIN sale S ON S.codSala = P.codSala
        WHERE S.citta = citt
    )

    UNION

    -- Film proiettati SOLO in quella città
    SELECT DISTINCT F.titolo
    FROM film F
    WHERE F.codFilm IN (
        SELECT P.codFilm
        FROM proiezioni P
        JOIN sale S ON S.codSala = P.codSala
        WHERE S.citta = citt
    )
    AND F.codFilm NOT IN (
        SELECT P.codFilm
        FROM proiezioni P
        JOIN sale S ON S.codSala = P.codSala
        WHERE S.citta <> citt
    );
END //

DELIMITER ;

CALL q5('Napoli');	

/*Il nome degli attori di una data nazionalità che non hanno mai recitato in film di un dato
regista*/

DROP PROCEDURE IF EXISTS q6;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q6(IN naz CHAR(3), IN regista_in VARCHAR(255))
BEGIN
    SELECT A.nome
    FROM attori A
    WHERE A.nazionalita = naz
    AND NOT EXISTS (
        SELECT 1
        FROM recita R
        JOIN film F ON F.codFilm = R.codFilm
        WHERE R.codAttore = A.codAttore
        AND F.regista = regista_in
    );
END //

DELIMITER ;

CALL q6('ITA','Steven Spielberg');


