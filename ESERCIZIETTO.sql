CREATE DATABASE IF NOT EXISTS banca;

USE banca;

CREATE TABLE IF NOT EXISTS persona(
id INT PRIMARY KEY,
nome VARCHAR(255),
nazionalita VARCHAR(255),
dataNascita DATE
);

CREATE TABLE IF NOT EXISTS account(
id INT PRIMARY KEY,
persona INT,
data_creazione DATE,
saldo INT,
FOREIGN KEY (persona) REFERENCES persona(id)
);

CREATE TABLE IF NOT EXISTS carta(
id INT PRIMARY KEY,
ACCOUNT INT,
numero VARCHAR(255),
circuito VARCHAR(255),
credito BOOL,
FOREIGN KEY (ACCOUNT) REFERENCES ACCOUNT(id)
);

CREATE TABLE IF NOT EXISTS transazione(
id INT PRIMARY KEY,
accountSorgente INT,
accountDestinazione INT,
importo INT,
DATA DATE,
FOREIGN KEY (accountSorgente) REFERENCES ACCOUNT(id),
FOREIGN KEY (accountDestinazione) REFERENCES ACCOUNT(id)
);

/*Eseguire un trasferimento di fondi da una persona ad un’altra (quindi scrivere la transazione
e aggiornare i relativi account) in modo atomico (i.e., tramite una transazione SQL, da non
confondere con la transazione del testo che si riferisce a quelle economiche)*/

START TRANSACTION;

INSERT INTO transazione VALUES (6,3,4,100,'CURRENT_DATE');

UPDATE ACCOUNT A
SET A.saldo = A.saldo + 100
WHERE A.id = 3;

UPDATE ACCOUNT A
SET A.saldo = A.saldo - 100
WHERE A.id = 4;

COMMIT;

/*Creare una procedura per mostrare le persone (nome) di una data nazionalità (passata come
input alla procedura) e che hanno creato un account dopo un dato anno (anche questo
passato come input alla procedura). Ogni persona dovrebbe apparire solo una volta nel
risultato. */

DROP PROCEDURE IF EXISTS q3;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q3(IN naz_in VARCHAR(255), IN anno_in YEAR)
BEGIN
		SELECT DISTINCT P.nome
		FROM persona P
		JOIN account A ON (A.persona = P.id)
		WHERE P.nazionalita = naz_in AND YEAR(A.data_creazione) > anno_in;
END //

DELIMITER ;

CALL q3('Italy','2017');

/*Creare una procedura per mostra le persone (nome, paese) che possiedono carte di debito il
cui numero inizia con tre cifre passate come input alla procedura. Ogni persona dovrebbe
apparire solo una volta nel risultato.*/

DROP PROCEDURE IF EXISTS q4;

DELIMITER //

CREATE PROCEDURE IF NOT EXISTS q4(IN 3cifre CHAR(3))
BEGIN
		SELECT DISTINCT P.nome,P.nazionalita
		FROM persona P
		JOIN account A ON (A.persona = P.id)
		JOIN carta C ON (C.ACCOUNT = A.id)
		WHERE C.credito = FALSE AND C.numero LIKE CONCAT(3cifre,'%');
END //

DELIMITER ;

CALL q4(456);

/*Per tutte le persone (nome, paese), mostra l'importo medio di denaro che hanno inviato tramite
trasferimenti. Il risultato dovrebbe includere le persone che non hanno trasferito alcun denaro
(mostrando 0 come importo medio).*/

SELECT P.nome,P.nazionalita, AVG (T.importo) AS denaroMedioInvitato
FROM persona P
JOIN account A ON (A.persona = P.id)
JOIN transazione T ON (T.accountSorgente = A.id)
GROUP BY P.id; -- CONTROLLA

/*Creare una procedura per mostrare la persona (solo id) che possiede il maggior numero di
carte di un determinato tipo (provare la procedura con “VISA”)*/

DROP PROCEDURE IF EXISTS q5;

DELIMITER //

CREATE PROCEDURE q5(IN circuito VARCHAR(255))
BEGIN
    
    CREATE TEMPORARY TABLE maggioreCircuito AS
    SELECT P.id, COUNT(*) AS massimo
    FROM persona P
    JOIN account A ON A.persona = P.id
    JOIN carta C ON C.account = A.id
    WHERE C.circuito = circuito
    GROUP BY P.id;

    SELECT id
    FROM maggioreCircuito
    WHERE massimo = (
        SELECT MAX(massimo)
        FROM maggioreCircuito
    );
END //

DELIMITER ;

CALL q5 ('VISA');
/*Creare un trigger che aggiorni il saldo negli account coinvolti in una transazione. */

DROP TRIGGER IF EXISTS q6;

DELIMITER //

CREATE TRIGGER IF NOT EXISTS q6
AFTER INSERT ON transazione
FOR EACH ROW

BEGIN
		UPDATE account A
		SET A.saldo = A.saldo + NEW.importo
		WHERE A.id = NEW.accountDestinazione;
		
		UPDATE account A
		SET A.saldo = A.saldo - NEW.importo
		WHERE A.id = NEW.accountSorgente;
END //

DELIMITER ;

INSERT INTO transazione VALUES (10,2,5,1000,'CURRENT_DATE');


/*Per tutti gli account (nome del proprietario, ID dell'account), verifica la congruenza del loro
saldo, ovvero verificare che il valore di saldo nella tabella ACCOUNT corrisponda
effettivamente alla differenza tra l'importo totale di denaro ricevuto e l'importo totale di denaro
inviato presente in TRANSAZIONE. Il risultato dovrebbe includere gli account che non
hanno mai ricevuto né inviato denaro (mostrando 0 come saldo).*/

CREATE VIEW IF NOT EXISTS denaroInviato AS
SELECT accountSorgente AS id, SUM(importo) AS inviato
FROM transazione
GROUP BY accountSorgente;

CREATE VIEW IF NOT EXISTS denaroRicevuto AS 
SELECT accountDestinazione AS id, SUM(importo) AS ricevuto
FROM transazione
GROUP BY accountDestinazione;

SELECT P.nome, A.id, A.saldo, (R.ricevuto - I.inviato) AS risultatoTransazioni
FROM account A
JOIN persona P ON P.id = A.persona
LEFT JOIN denaroInviato I ON I.id = A.id	
LEFT JOIN denaroRicevuto R ON R.id = A.id;