CREATE OR REPLACE PROCEDURE "AUTO_PROC_LOG_PROC" (IN_PROC_NAME    VARCHAR2,
                                                 IN_INFO    VARCHAR2
                                               ) IS

BEGIN
 INSERT INTO AUTO_PROC_LOG ( PROC_NAME, INFO ,CREATE_DATE  )
 VALUES(IN_PROC_NAME,IN_INFO,SYSDATE);
 COMMIT;
END;
/

