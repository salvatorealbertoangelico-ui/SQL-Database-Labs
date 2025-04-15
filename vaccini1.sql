CREATE DATABASE  IF NOT EXISTS vaccini;

USE vaccini;

CREATE TABLE IF NOT EXISTS persona(
cf CHAR(16) PRIMARY KEY,
nome VARCHAR(255),
cognome VARCHAR(255),
dataNascita DATE,
indirizzo VARCHAR(255),
N_vaccini INT
);


CREATE TABLE IF NOT EXISTS malattia(
codice INT PRIMARY KEY,
nome VARCHAR(255),
tipo VARCHAR(255),
personeContagiate INT
);


CREATE TABLE IF NOT EXISTS vaccino(
codice INT PRIMARY KEY,
rischio INT,
importanza INT,
annoIntroduzione INT,
malattiaPrevenuta INT,
FOREIGN KEY (malattiaPrevenuta) REFERENCES malattia(codice)
);

CREATE TABLE IF NOT EXISTS vaccinazione(
persona CHAR(16),
vaccino INT,
data DATE,
PRIMARY KEY (persona,vaccino),
FOREIGN KEY (persona) REFERENCES persona(cf),
FOREIGN KEY (vaccino) REFERENCES vaccino(codice)
);


CREATE TABLE IF NOT EXISTS contagio(
persona CHAR(16),
malattia INT,
data_diagnosi DATE,
FOREIGN KEY (persona) REFERENCES persona(cf),
FOREIGN KEY (malattia) REFERENCES malattia(codice)
);


/*2)	Scrivere una procedura per trovare le informazioni di una data persona (o più persone) date le prime 3 cifre del codice fiscale*
*/

DROP PROCEDURE IF EXISTS q2;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q2(IN 3cifre CHAR(3))
BEGIN
		SELECT P.*
		FROM persona P
		WHERE P.cf LIKE CONCAT(3cifre,'%');
END //

DELIMITER ;

CALL q2('MFC');

/*3)	Scrivere una procedura per reperire tutti i vaccini (tutti gli attributi) che sono stati introdotti in un dato anno*/


DROP PROCEDURE IF EXISTS q3;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q3(IN anno_in int)
BEGIN
		SELECT V.*
		FROM vaccino V
		WHERE V.annoIntroduzione = anno_in;
END //

DELIMITER ;

CALL q3(1970);


/*4)	Scrivere una procedura per reperire tutte le informazioni di persone che si sono vaccinate per una data malattia*/

DROP PROCEDURE IF EXISTS q4;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q4(IN nome_in VARCHAR(255))
BEGIN
		SELECT DISTINCT P.*
		FROM vaccino V
		JOIN malattia M ON (M.codice = V.malattiaPrevenuta)
		JOIN vaccinazione Va ON (Va.vaccino = V.codice)
		JOIN persona P ON (P.cf = Va.persona)
		WHERE M.nome = nome_in;
END //

DELIMITER ;

CALL q4('Malaria');

/*5 Scrivere una procedura per calcolare quanti vaccini sono stati introdotti per 
ogni anno a partire da un certo anno (incluso l’anno stesso) dato come ingresso alla procedura. 
(Nota: non mostrare gli anni in cui non sono stati introdotti vaccini) */

DROP PROCEDURE IF EXISTS q5;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q5(IN anno_in INT)
BEGIN
		SELECT V.annoIntroduzione,count(*) AS numVacciniPerAnno
		FROM vaccino V
		WHERE V.annoIntroduzione >= anno_in
		GROUP BY V.annoIntroduzione;
		
END //

DELIMITER ;

CALL q5(1975);

/*6)	Calcolare il numero medio annuo di vaccinazioni effettuate */

DROP VIEW IF EXISTS vaccAnn;

CREATE VIEW IF NOT EXISTS vaccAnn AS
SELECT YEAR(Va.`data`) AS anno, COUNT(*) AS num
FROM vaccinazione Va
GROUP BY YEAR(Va.`data`);

SELECT SUM(num)/(MAX(anno)-MIN(anno)+1)  AS mediaVaccinazioniPerAnno
FROM vaccAnn;


/*7)	Scrivere la procedura del punto 5 mostrando anche gli anni in cui non sono stati introdotti vaccini */

DROP PROCEDURE IF EXISTS Es7;

DELIMITER //

CREATE PROCEDURE Es7(IN minimoAnno INT)
BEGIN
    DROP TEMPORARY TABLE IF EXISTS anni;
    CREATE TEMPORARY TABLE anni(
	 anno INT);

    -- Inserisci tutti gli anni da minimoAnno fino al massimo presente in VACCINO
    WHILE minimoAnno <= (SELECT MAX(AnnoIntroduzione) FROM VACCINO) 
	     DO
        INSERT INTO anni(anno) VALUES (minimoAnno);
        SET minimoAnno = minimoAnno + 1;
    END WHILE;

    -- Mostra ogni anno con il numero di vaccini introdotti, anche se 0
    SELECT A.anno, COUNT(V.Codice) AS NumeroVaccini
    FROM anni A
    LEFT JOIN VACCINO V ON V.AnnoIntroduzione = A.anno
    GROUP BY A.anno
    ORDER BY A.anno;
END //

DELIMITER ;

CALL Es7(1950);

/*8)	Scrivere una vista per calcolare tutte le persone che non si 
sono vaccinate con il vaccino che ha il livello massimo di importanza */

DROP VIEW IF EXISTS q8;

CREATE VIEW IF NOT EXISTS q8 AS
SELECT P.*
FROM persona P
WHERE P.cf NOT IN (
	SELECT Va.persona
	FROM vaccino V
	JOIN vaccinazione Va ON (V.codice = Va.vaccino)
	WHERE V.importanza = (
	SELECT MAX(V.importanza)
	FROM vaccino V)
	)
;

SELECT * FROM q8;

/*9)	Scrivere una vista per trovare tutte le persone che nonostante si 
siano vaccinate per un data malattia hanno poi contratto la malattia stessa */

DROP VIEW IF EXISTS q9;
CREATE VIEW IF NOT EXISTS q9 AS 
SELECT DISTINCT P.*
FROM persona P 
JOIN vaccinazione Va ON (Va.persona = P.cf)
JOIN vaccino V ON (V.codice = Va.vaccino)
JOIN contagio C ON (C.malattia = V.malattiaPrevenuta)
WHERE C.persona = P.cf AND Va.persona = P.cf;

/*10)	Calcolare il tempo medio trascorso tra il vaccino e il seguente contagio per tutte le persone di cui al punto 9 */

SELECT P.cf, P.nome, P.cognome,AVG(TIMESTAMPDIFF(DAY, V.data, C.data_diagnosi)) AS giorni_medi
FROM q9 P
JOIN vaccinazione V ON (V.persona = P.cf)
JOIN vaccino Va ON (Va.codice = V.vaccino)
JOIN contagio C ON (C.persona = P.cf)
GROUP BY P.cf, P.nome, P.cognome;

/*11)	Implementare i trigger per mantenere allineati gli attributi  N_Vaccini su PERSONA e PersoneContagiate su MALATTIA */


DROP TRIGGER IF EXISTS t11b;

DELIMITER //

CREATE TRIGGER IF NOT EXISTS t11b
AFTER INSERT ON contagio
FOR EACH ROW
BEGIN
		UPDATE malattia M
		SET M.personeContagiate = M.personeContagiate + 1
		WHERE M.codice = NEW.malattia;
END //

DELIMITER ;

DROP TRIGGER IF EXISTS t11a;

DELIMITER //

CREATE TRIGGER IF NOT EXISTS t11a
AFTER INSERT ON vaccinazione
FOR EACH ROW
BEGIN
		UPDATE persona P
		SET P.N_vaccini = P.N_vaccini + 1
		WHERE P.cf = NEW.persona;
END //

DELIMITER ;