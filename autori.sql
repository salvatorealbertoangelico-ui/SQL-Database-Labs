CREATE DATABASE IF NOT EXISTS riviste;

USE riviste;

CREATE TABLE IF NOT EXISTS rivista(
id INT PRIMARY KEY,
nome VARCHAR(255),
nazione VARCHAR(255),
impactFactor FLOAT
);

CREATE TABLE IF NOT EXISTS articolo(
id INT PRIMARY KEY,
titolo VARCHAR(255),
rivista INT,
anno INT,
FOREIGN KEY (rivista) REFERENCES rivista(id)
);

CREATE TABLE IF NOT EXISTS persona(
id INT PRIMARY KEY,
nome VARCHAR(255),
cognome VARCHAR(255),
istituzione VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS autore(
articolo INT,
persona INT,
posizione INT,
PRIMARY KEY (articolo,persona),
FOREIGN KEY (articolo) REFERENCES articolo(id),
FOREIGN KEY (persona) REFERENCES persona(id)
);


/*Creare una procedura che mostra gli autori (nome, cognome, istituzione) che hanno
pubblicato un articolo in un anno fornito come ingresso alla procedura. Ciascun
autore dovrebbe comparire solo una volta nel risultato. Provare la procedura con
l’anno 2019. */

DROP PROCEDURE IF EXISTS q2;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q2(IN anno_in INT)
BEGIN
		SELECT DISTINCT P.nome,P.cognome,P.istituzione
		FROM articolo A 
		JOIN autore AU ON (AU.articolo = A.id)
		JOIN persona P ON (P.id = AU.persona)
		WHERE A.anno = anno_in;
END //

DELIMITER ;

CALL q2(2019);

/*Creare una procedura per mostrare il primo autore (nome, cognome, istituzione)
degli articoli pubblicati sulle riviste con fattore di impatto superiore ad una soglia
fornita in ingresso alla procedura.*/

DROP PROCEDURE IF EXISTS q3;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q3(IN soglia FLOAT)
BEGIN
		SELECT P.nome,P.cognome,P.istituzione
		FROM rivista R
		JOIN articolo A ON (R.id = A.rivista)
		JOIN autore AU ON (AU.articolo = A.id)
		JOIN persona P ON (P.id = AU.persona)
		WHERE R.impactFactor > soglia
		LIMIT 1;
END //

DELIMITER ;

CALL q3(1.55);

/*Mostra il numero medio di autori negli articoli pubblicati da ciascuna rivista (nome,
paese). La query deve mostrare anche le riviste che non hanno pubblicato articoli. */


DROP VIEW IF EXISTS autoriPerRivista;

CREATE VIEW autoriPerRivista AS
SELECT 
    R.id AS rivista,
    A.id AS Articolo,
    COUNT(AU.persona) AS autori
FROM rivista R
LEFT JOIN articolo A ON A.rivista = R.id
LEFT JOIN autore AU ON AU.articolo = A.id
GROUP BY R.id, A.id;

SELECT 
    rivista,
    AVG(autori) AS numAutoriMedi
FROM autoriPerRivista
GROUP BY rivista;

