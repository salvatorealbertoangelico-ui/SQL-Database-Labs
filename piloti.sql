CREATE DATABASE IF NOT EXISTS gare;

USE gare;


CREATE TABLE IF NOT EXISTS pilota(
cf CHAR(16) PRIMARY KEY,
nome VARCHAR(255),
cognome VARCHAR(255),
dataDiNascita DATE,
indirizzo VARCHAR(255),
nGare INT
);

CREATE TABLE IF NOT EXISTS campionato(
codice INT PRIMARY KEY,
nome VARCHAR(255),
tipo VARCHAR(255),
pilotiVincitori INT
);

CREATE TABLE IF NOT EXISTS gara(
codice INT PRIMARY KEY,
difficolta INT,
coefficente INT,
annoIntroduzione INT,
campionatoAppartenenza INT,
FOREIGN KEY (campionatoAppartenenza) REFERENCES campionato(codice)
);

CREATE TABLE IF NOT EXISTS vittorie(
pilota CHAR(16),
gara INT,
data DATE,
PRIMARY KEY (pilota,gara,data),
FOREIGN KEY (pilota) REFERENCES pilota(cf),
FOREIGN KEY (gara) REFERENCES gara(codice)
);

CREATE TABLE IF NOT EXISTS albo(
pilota CHAR(16),
campionato INT,
anno INT,
PRIMARY KEY(campionato,anno),
FOREIGN KEY (pilota) REFERENCES pilota(cf),
FOREIGN KEY (campionato) REFERENCES campionato(codice)
);

/*Scrivere una procedura per trovare tutti i piloti (CF, nome e cognome) che hanno vinto gare svolte in un dato anno
fornito come ingresso alla procedura*/

DROP PROCEDURE IF EXISTS q2;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q2(IN anno_in INT)
BEGIN 
		SELECT P.cf,P.nome,P.cognome
		FROM pilota P
		JOIN vittorie V ON(V.pilota = P.cf)
		WHERE YEAR(V.data) = anno_in;
END //

DELIMITER ;

CALL q2(2001);

/*Scrivere una procedura per trovare tutti i piloti (CF, nome e cognome) che non hanno vinto una gara in un anno dato
come ingresso alla procedura*/

DROP PROCEDURE IF EXISTS q3;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q3(IN anno_in INT)
BEGIN 
		SELECT P.cf,P.nome,P.cognome
		FROM pilota P
		JOIN vittorie V ON (P.cf = V.pilota)
		WHERE anno_in <> YEAR(V.data);
END //

DELIMITER ;

CALL q3(2001);


/*Scrivere una procedura per trovare tutti i campionati (tutte le informazioni) che ha vinto un pilota, il cui nome e cognome
sono dati come ingresso alla procedura */

DROP PROCEDURE IF EXISTS q4;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q4(IN nome_in VARCHAR(255), IN cognome_in VARCHAR(255))
BEGIN 
		SELECT C.*
		FROM pilota P
		JOIN albo A ON (A.pilota = P.cf)
		JOIN campionato C ON (C.codice = A.campionato)
		WHERE P.nome = nome_in AND P.cognome = cognome_in;
END //

DELIMITER ;

CALL q4('Davide','Mangoni');

/*Scrivere una procedura per trovare tutti i piloti (CF, nome e cognome) che hanno vinto gare nel loro anno di introduzione*/

DROP PROCEDURE IF EXISTS q5;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q5()
BEGIN 
		SELECT P.cf,P.nome,P.cognome
		FROM pilota P
		JOIN vittorie V ON (V.pilota = P.cf)
		JOIN gara G ON (G.codice = V.gara)
		WHERE G.annoIntroduzione = YEAR(V.data);	
END //

DELIMITER ;

CALL q5();

/*Scrivere una procedura per trovare il pilota (solo CF) che ha vinto più gare con un livello di difficoltà dato in ingresso
alla procedura*/

DROP PROCEDURE IF EXISTS q6;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q6(IN livelloDiff INT)
BEGIN 
		DROP TEMPORARY TABLE IF EXISTS gareDiff;
		
		CREATE TEMPORARY TABLE IF NOT EXISTS gareDiff AS
		SELECT P.cf AS cf, COUNT(*) AS gareVinte
		FROM pilota P
		JOIN vittorie V ON (V.pilota = P.cf)
		JOIN gara G ON (G.codice = V.gara)
		WHERE G.difficolta = livelloDiff
		GROUP BY P.cf;
		
		SELECT cf
		FROM gareDiff
		WHERE gareVinte = (
				SELECT MAX(gareVinte)
				FROM gareDiff);
END //

DELIMITER ;

CALL q6(3);

/*Scrivere una procedura per trovare il numero medio annuale di gare vinte per campionato da un pilota (solo CF),
fornito come ingresso alla procedura 
IN OGNI CAMPIONATO OGNI ANNO CI SONO TOT GARE, QUANTE NE HA VINTE MEDIAMENTE PER CAMPIONATO?? */

DROP PROCEDURE IF EXISTS q7;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q7(IN pilota_in CHAR(16))
BEGIN 

		CREATE TEMPORARY TABLE IF NOT EXISTS numGareCampionato AS
		SELECT 
		FROM pilota P 
		JOIN vittorie V ON (V.pilota = P.cf)
		JOIN gara G ON (G.codice = V.gara)
		JOIN campionato C ON (C.codice = G.campionatoAppartenenza) 
		
		SELECT P.cf, (COUNT(V.gara) / COUNT(C.codice) / 
		FROM pilota P 
		JOIN vittorie V ON (V.pilota = P.cf)
		JOIN gara G ON (G.codice = V.gara)
		JOIN campionato C ON (C.codice = G.campionatoAppartenenza)
		WHERE P.cf = pilota_in AND 
		GROUP BY P.cf
		
END //

DELIMITER ;

CALL q7();

/*Scrivere una vista per calcolare tutti i piloti (CF, nome e cognome) che hanno vinto solo gare con il minimo coefficiente
di importanza usando il binding*/

DROP VIEW IF EXISTS q8;



CREATE VIEW IF NOT EXISTS q8 AS
SELECT DISTINCT P.cf,P.nome,P.cognome
FROM pilota P
WHERE NOT EXISTS (
SELECT 1
FROM vittorie V
JOIN gara G ON (G.codice = V.gara)
WHERE V.pilota = P.cf AND G.coefficente <> (
	SELECT (MIN(G.coefficente))
	FROM gara G));
	
/* Implementare i trigger per mantenere allineati gli attributi N_Gare su PILOTI e PilotiVincitori su
campionato */

DROP TRIGGER IF EXISTS t9_1;

DELIMITER //

CREATE TRIGGER IF NOT EXISTS t9_1
AFTER INSERT ON vittorie
FOR EACH ROW
BEGIN
    UPDATE pilota P
    SET P.nGare = P.nGare + 1
    WHERE P.cf = NEW.pilota;
END //

DELIMITER ;


DROP TRIGGER IF EXISTS t9_2;

DELIMITER //

CREATE TRIGGER IF NOT EXISTS t9_2
AFTER INSERT ON vittorie
FOR EACH ROW
BEGIN
    DECLARE camp INT;
    
    SELECT C.codice INTO camp
    FROM campionato C
    JOIN gara G ON (G.campionatoAppartenenza = C.codice)
    WHERE NEW.gara = G.codice;
    
    UPDATE campionato C
    SET C.pilotiVincitori = C.pilotiVincitori + 1
    WHERE C.codice = camp;
END //

DELIMITER ;

		