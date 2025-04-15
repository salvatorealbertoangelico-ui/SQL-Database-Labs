CREATE DATABASE IF NOT EXISTS vaccini1;

USE vaccini1;

CREATE TABLE IF NOT EXISTS persona(
cf CHAR(16) PRIMARY KEY,
nome VARCHAR(255),
cognome VARCHAR(255),
dataNascita DATE,
indirizzo VARCHAR(255),
n_vaccini INT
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
FOREIGN KEY (vaccino) REFERENCES vaccino(codice),
FOREIGN KEY (persona) REFERENCES persona(cf)
);


CREATE TABLE IF NOT EXISTS contagio(
persona CHAR(16),
malattia INT,
dataDiagonsi DATE,
PRIMARY KEY (persona,malattia),
FOREIGN KEY (persona) REFERENCES persona(cf),
FOREIGN KEY (malattia) REFERENCES malattia(codice)
);


/*2)	Scrivere una procedura per trovare le informazioni di una data persona (o più persone) date le prime 3 cifre del cognome */

DROP PROCEDURE IF EXISTS q2;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q2(IN 3cifre CHAR(3))
BEGIN 
		SELECT P.*
		FROM persona P 
		WHERE P.cognome LIKE CONCAT(3cifre,'%');
END //

DELIMITER ;

CALL q2 ('pol');

/*3)	Scrivere una procedura per reperire tutti i vaccini (tutti gli attributi) che sono stati introdotti a partire da un dato anno*/

DROP PROCEDURE IF EXISTS q3;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q3(IN anno_in INT)
BEGIN 
		SELECT V.*
		FROM vaccino V 
		WHERE V.annoIntroduzione >= anno_in;
END //

DELIMITER ;

CALL q3 (1985);

/*4)	Scrivere una procedura per reperire tutte le informazioni delle persone che non si sono vaccinate per una data malattia */

DROP PROCEDURE IF EXISTS q4;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q4(IN malattia_in INT)
BEGIN 
		SELECT P.*
		FROM persona P 
		WHERE P.cf NOT IN (
			SELECT VA.persona
			FROM vaccinazione VA
			JOIN vaccino V ON (V.codice = VA.vaccino)
			WHERE V.malattiaPrevenuta = malattia_in);
END //

DELIMITER ;

CALL q4 (4);

/*5)	Scrivere una procedura per calcolare, per ogni anno, quante persone 
si sono vaccinate con un dato vaccino a partire da un dato anno (incluso l’anno stesso) 
definiti come ingresso alla procedura. (Nota: non mostrare gli anni in cui nessuno si è vaccinato)*/

DROP PROCEDURE IF EXISTS q5;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q5(IN anno_in INT,IN vaccino_in INT)
BEGIN 
		SELECT YEAR(VA.DATA) AS anno,COUNT(VA.vaccino) AS numVaccini
		FROM vaccinazione VA
		JOIN vaccino V ON (V.codice = VA.vaccino)
		WHERE YEAR(VA.data) >= anno_in AND V.codice = vaccino_in
		GROUP BY YEAR(VA.data);
END //

DELIMITER ;

CALL q5 (1960,1);

/*6)	Calcolare il numero medio annuo di contagi */

DROP VIEW IF EXISTS contagiXAnno;

CREATE VIEW IF NOT EXISTS contagiXAnno AS
SELECT YEAR(C.dataDiagonsi) AS anni,COUNT(C.persona) AS numContaggi
FROM contagio C
GROUP BY YEAR(C.dataDiagonsi);


SELECT SUM(numContaggi)/(MAX(anni) - MIN(anni) +1) AS mediaAnnua
FROM contagiXAnno;

/*7)	Scrivere la procedura del punto 5 mostrando anche gli anni in cui non ci sono stati vaccinati */

DROP PROCEDURE IF EXISTS q7;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q7(IN anno_in INT,IN vaccino_in INT)
BEGIN 
		DROP TEMPORARY TABLE IF EXISTS temp;
	
		CREATE TEMPORARY TABLE IF NOT EXISTS temp AS
		SELECT YEAR(VA.DATA) AS anno,COUNT(VA.vaccino) AS numVaccini
		FROM vaccinazione VA
		JOIN vaccino V ON (V.codice = VA.vaccino)
		WHERE YEAR(VA.data) >= anno_in AND V.codice = vaccino_in
		GROUP BY YEAR(VA.data);
		
		DROP TEMPORARY TABLE IF EXISTS anni;
		CREATE TEMPORARY TABLE IF NOT EXISTS anni(
		anno INT PRIMARY KEY);
		
		WHILE anno_in < (SELECT MAX(YEAR(VA.`data`))
		FROM vaccinazione VA)
		DO 
		INSERT INTO anni VALUES (anno_in);
		SET anno_in = anno_in + 1;	
		END WHILE;
		
		SELECT A.anno, IF (numVaccini IS NULL,0,numVaccini) AS VacciniPerAnno
		FROM anni A
		LEFT JOIN temp TE ON (A.anno = TE.anno)
		ORDER BY A.anno;
		
END //

DELIMITER ;

CALL q7 (1960,1);

/*8)	Scrivere una vista per calcolare tutte le persone che si sono vaccinate
 con il vaccino che ha il livello massimo di rischio */
USE vaccini1;
DROP VIEW IF EXISTS q8;
 
CREATE VIEW IF NOT EXISTS q8 AS
SELECT P.*
FROM persona P
WHERE P.cf IN (
	SELECT VA.persona
	FROM vaccinazione VA 
	JOIN vaccino V ON (V.codice = VA.vaccino)
		WHERE V.rischio IN (
		SELECT MAX(V.rischio)
		FROM vaccino V));
 
/*9)	Scrivere una procedura per trovare, mostrando tutte le informazioni, il vaccino (o vaccini)
 più efficace, ovvero il vaccino che ha avuto il minor numero di contagi dopo la vaccinazione */
USE vaccini;
DROP PROCEDURE IF EXISTS q9;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q9()
BEGIN
		DROP TEMPORARY TABLE IF EXISTS contaggiatiTemp;
		CREATE TEMPORARY TABLE IF NOT EXISTS contaggiatiTemp AS
		SELECT COUNT(*) AS contaggiati,VA.vaccino AS vaccino
		FROM contagio C
		JOIN vaccinazione VA ON (VA.persona = C.persona)
		JOIN vaccino V ON (V.malattiaPrevenuta = C.malattia)
		WHERE VA.data < C.data_diagnosi
		GROUP BY VA.vaccino;
		
		SELECT V.*
		FROM vaccino V
		WHERE V.codice IN (
			SELECT vaccino
			FROM contaggiatiTemp
			WHERE contaggiati IN (
				SELECT MIN(contaggiati)
				FROM contaggiatiTemp));
END //

DELIMITER ;

CALL q9();

/*10)	Scrivere una procedura per calcolare il tempo medio trascorso 
tra il vaccino e il seguente contagio per una data malattia */
USE vaccini;
DROP PROCEDURE IF EXISTS q10;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q10()
BEGIN
    DROP TEMPORARY TABLE IF EXISTS tempoTrascorso;
    
    CREATE TEMPORARY TABLE IF NOT EXISTS tempoTrascorso AS
    SELECT 
        TIMESTAMPDIFF(DAY, VA.`data`, C.data_diagnosi) AS tempo,
        V.codice AS vaccino
    FROM vaccinazione VA
    JOIN contagio C ON C.persona = VA.persona
    JOIN vaccino V ON V.malattiaPrevenuta = C.malattia
    WHERE C.data_diagnosi > VA.`data`;

    SELECT vaccino, AVG(tempo) AS tempoTrascorsoMediamente
    FROM tempoTrascorso
    GROUP BY vaccino;
END //

DELIMITER ;

CALL q10();


/*11)	Implementare un trigger per impedire a) l’inserimento nella tabella
contagio nel caso in cui la data di diagnosi sia precedente a quella di vaccinazione,
b) inserire invece il contagio in una nuova tabella – 
da creare la prima volta che il trigger viene attivato - 
CONTAGIO_PRIMA_VACCINO (con gli stessi attributi di CONTAGIO).*/
		
DROP TRIGGER IF EXISTS t11;

DELIMITER //

CREATE TRIGGER t11
BEFORE INSERT ON contagio
FOR EACH ROW
BEGIN
    DECLARE data_vaccino DATE;

    -- Cerco la data della prima vaccinazione per quella malattia
    SELECT MIN(VAC.data) INTO data_vaccino
    FROM vaccinazione VAC
    JOIN vaccino V ON V.codice = VAC.vaccino
    WHERE VAC.persona = NEW.persona AND V.malattiaPrevenuta = NEW.malattia;

    -- Se il contagio è precedente alla vaccinazione, salvo in tabella alternativa
    IF data_vaccino IS NOT NULL AND NEW.dataDiagonsi < data_vaccino THEN

        -- Creo la tabella se non esiste
        CREATE TABLE IF NOT EXISTS CONTAGIO_PRIMA_VACCINO (
            persona CHAR(16),
            malattia INT,
            dataDiagonsi DATE,
            PRIMARY KEY (persona, malattia),
            FOREIGN KEY (persona) REFERENCES persona(cf),
            FOREIGN KEY (malattia) REFERENCES malattia(codice)
        );

        -- Inserisco nella tabella alternativa
        INSERT INTO CONTAGIO_PRIMA_VACCINO (persona, malattia, dataDiagonsi)
        VALUES (NEW.persona, NEW.malattia, NEW.dataDiagonsi);

        -- Blocco l'inserimento originale
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Contagio avvenuto prima della vaccinazione. Inserito in CONTAGIO_PRIMA_VACCINO.';
    END IF;
END;
//

DELIMITER ;

		

		
