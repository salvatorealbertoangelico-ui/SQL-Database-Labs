CREATE DATABASE IF NOT EXISTS simulazione;

USE simulazione;


CREATE TABLE IF NOT EXISTS biblioteca(
codice INT PRIMARY KEY,
nome VARCHAR(255),
indirizzo VARCHAR(255),
maxLibri INT
);


CREATE TABLE IF NOT EXISTS autore(
cf CHAR(16) PRIMARY KEY,
nome VARCHAR(255),
cognome VARCHAR(255),
dataNascita DATE,
luogoNascita VARCHAR(255),
numLibri INT
);

CREATE TABLE IF NOT EXISTS libro(
isbn VARCHAR(255) PRIMARY KEY,
titolo VARCHAR(255),
annoPubblicazione INT,
categoria VARCHAR(255),
autore CHAR(16),
FOREIGN KEY (autore) REFERENCES autore(cf)
);

CREATE TABLE IF NOT EXISTS utente(
cf CHAR(16) PRIMARY KEY,
nome VARCHAR(255),
cognome VARCHAR(255),
dataNascita DATE,
indirizzo VARCHAR(255),
telefono VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS prestito(
utente CHAR(16),
libro VARCHAR(255), 
biblioteca INT,
dataPrestito DATE,
dataPrevistaRestituzione DATE,
dataEffettivaRestituzione DATE,
PRIMARY KEY (utente,libro,biblioteca),
FOREIGN KEY (utente) REFERENCES utente(cf),
FOREIGN KEY (libro) REFERENCES libro(isbn),
FOREIGN KEY (biblioteca) REFERENCES biblioteca(codice)
);

DROP PROCEDURE IF EXISTS q2;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q2(IN anno_in INT)
BEGIN
		SELECT DISTINCT U.cf,U.nome,U.cognome
		FROM prestito P
		JOIN utente U ON (U.cf = P.utente)
		WHERE YEAR(P.dataPrestito) = anno_in;
END//

DELIMITER ;

CALL q2(2023);

-- q3 

DROP PROCEDURE IF EXISTS q3;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q3(IN anno_in INT)
BEGIN
    SELECT DISTINCT A.cf, A.nome, A.cognome
    FROM autore A
    WHERE A.cf NOT IN (
        SELECT DISTINCT A.cf
        FROM prestito P
        JOIN libro L ON L.isbn = P.libro
        JOIN autore A ON A.cf = L.autore
        WHERE YEAR(P.dataPrestito) = anno_in
    );
END //

DELIMITER ;

CALL q3(2023);

-- q4 tutte le biblioteche che hanno prestato almeno un libro per una data categoria

DROP PROCEDURE IF EXISTS q4;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q4(IN categoria_in VARCHAR(255))
BEGIN
		SELECT B.*
		FROM biblioteca B
		WHERE B.codice IN (
			SELECT B.codice
			FROM biblioteca B
			JOIN prestito P ON (P.biblioteca = B.codice)
			JOIN libro L ON (L.isbn = P.libro)
			WHERE L.categoria = categoria_in);
END //

DELIMITER ;

CALL q4('Fantasy');

-- q5 restituire tutti gli utenti che non hanno mai restituito un libro in ritardo


DROP PROCEDURE IF EXISTS q5;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q5()
BEGIN
		SELECT DISTINCT U.cf,U.nome,U.cognome
		FROM utente U
		WHERE U.cf NOT IN (
			SELECT P.utente
			FROM prestito P
			WHERE (IF (P.dataEffettivaRestituzione IS NULL,CURRENT_DATE,P.dataEffettivaRestituzione) - P.dataPrevistaRestituzione) > 0);
END //

DELIMITER ;

CALL q5();

DROP PROCEDURE IF EXISTS q6;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q6(IN categoria_in VARCHAR(255))
BEGIN
    -- Creazione della tabella temporanea
    DROP TEMPORARY TABLE IF EXISTS temp;
    CREATE TEMPORARY TABLE temp AS
        SELECT L.autore AS cf_autore, COUNT(*) AS libri_categoria
        FROM libro L
        WHERE L.categoria = categoria_in
        GROUP BY L.autore;

    -- Selezione dell'autore con il massimo numero di libri nella categoria
    SELECT cf_autore
    FROM temp
    WHERE libri_categoria = (
        SELECT MAX(libri_categoria) FROM temp
    );
END //

DELIMITER ;

CALL q6('Fantasy');

-- SCRIVERE UNA PROCEDURA PER TROVARE IL NUMERO MEDIO DI GIORNI DI RITARDO
-- PER UN CF DATO IN INGRESSO

DROP PROCEDURE IF EXISTS q7;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q7(IN cf_in CHAR(16))
BEGIN
		
		DROP TEMPORARY TABLE IF EXISTS giorniDiRitardo;
		CREATE TEMPORARY TABLE IF NOT EXISTS giorniDiRitardo AS
		SELECT (TIMESTAMPDIFF(DAY,IF(P.dataEffettivaRestituzione IS NULL,CURRENT_DATE,P.dataEffettivaRestituzione),P.dataPrevistaRestituzione)) AS giorni
		FROM prestito P
		WHERE P.utente = cf_in 
		AND (TIMESTAMPDIFF(DAY,IF(P.dataEffettivaRestituzione IS NULL,CURRENT_DATE,P.dataEffettivaRestituzione),P.dataPrevistaRestituzione)) < 0 ;
		
		
		SELECT cf_in,ABS(AVG(giorni))
		FROM giorniDiRitardo;
END //

DELIMITER ;

CALL q7('SMTGNN85D04M123T');

/*/* Scrivere una vista per calcolare tutti gli utenti (CF, nome e cognome) che hanno preso in
prestito almeno un libro della categoria meno rappresentata nel sistema. */

USE simulazione;
DROP VIEW IF EXISTS categorieRappresentate;
CREATE VIEW IF NOT EXISTS categorieRappresentate AS 
SELECT L.categoria AS categoria ,COUNT(*) AS num
FROM libro L
GROUP BY L.categoria;
		
DROP VIEW IF EXISTS categorieMenoRappresentate;
CREATE VIEW IF NOT EXISTS categorieMenoRappresentate AS 
SELECT categoria
FROM categorieRappresentate
WHERE categoria IN (
	SELECT MIN(num)
	FROM categorieRappresentate
	);
	
DROP VIEW IF EXISTS utentiSelezionati;
CREATE VIEW IF NOT EXISTS utentiSelezionati AS 
SELECT U.cf,U.nome,U.cognome
FROM utente U
JOIN prestito P ON (P.utente = U.cf)
JOIN libro L ON (L.isbn = P.libro)
JOIN categorieMenoRappresentate C ON (C.categoria = L.categoria);

