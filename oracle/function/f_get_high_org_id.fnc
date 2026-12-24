CREATE OR REPLACE FUNCTION "F_GET_HIGH_ORG_ID" (TEMSUBSD_CD IN VARCHAR2,SORG_ID IN VARCHAR2,NUM IN INTEGER) RETURN  VARCHAR2 IS
            ORG_ID3 VARCHAR2(100);
            i INTEGER:=0;
        BEGIN
        SELECT MAX(PATH) INTO ORG_ID3 FROM
              (
                 SELECT SYS_CONNECT_BY_PATH(DEPTNO, '/') PATH
                 FROM HR_DEPARTMENT
               WHERE CPNY_ID = TEMSUBSD_CD
               CONNECT BY PRIOR PARENT_DEPT_NO = DEPTNO
               START WITH DEPTNO = SORG_ID
            ) ;
          BEGIN
                LOOP
                    i := i + 1;
                    IF i = NUM THEN
                      EXIT ;
                    END IF ;
                    SELECT  SUBSTR(ORG_ID3,1,INSTR(ORG_ID3,'/',-1)-1) INTO ORG_ID3 FROM DUAL
                    ;
                END LOOP;
          END ;
          SELECT SUBSTR(ORG_ID3,DECODE(INSTR(ORG_ID3,'/',-1)+1,1,0,INSTR(ORG_ID3,'/',-1)+1))
                 INTO ORG_ID3
          FROM DUAL ;
          RETURN ORG_ID3;
        END F_GET_HIGH_ORG_ID;
/

