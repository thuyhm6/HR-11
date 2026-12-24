CREATE OR REPLACE PROCEDURE "AR_CREATE_SHANGJI_SPC"(IN_CPNYID IN VARCHAR2) IS
  VAR_DEPTID        VARCHAR2(20);
  VAR_PARENT_DEPTID VARCHAR2(20);
  VAR_MANAGER       VARCHAR2(20);
  VAR_COUNT         NUMBER := 0;
  VAR_COUNT1        NUMBER := 0;
  
  CURSOR CUR_DEP IS
    SELECT H.DEPTID,
           H.CPNY_ID,
           H.MANAGER_EMP_ID MANAGER_EMP_ID,
           H.PARENT_DEPT_NO
      FROM HR_DEPARTMENT H
     WHERE H.CPNY_ID = IN_CPNYID
       AND H.ACTIVITY = 1;

  /*CURSOR CUR_EMP IS
    SELECT DISTINCT HR_DEPARTMENT.MANAGER_EMP_ID DEPTID,
                    TT.MANAGER_EMP_ID            MANAGER_EMP_ID,
                    TT.PARENT_DEPT_NO,
                    TT.CPNY_ID
      FROM HR_DEPARTMENT, HR_DEPARTMENT TT
     WHERE HR_DEPARTMENT.CPNY_ID = IN_CPNYID
       AND TT.CPNY_ID = IN_CPNYID
       AND GET_DEPT_NO(HR_DEPARTMENT.MANAGER_EMP_ID) = HR_DEPARTMENT.DEPTID
       AND TT.DEPTNO = HR_DEPARTMENT.PARENT_DEPT_NO
       AND HR_DEPARTMENT.DATE_ENDED IS NULL
       AND TT.DATE_ENDED IS NULL
       AND TT.ACTIVITY = 1
       AND HR_DEPARTMENT.ACTIVITY = 1
       AND HR_DEPARTMENT.UPDATE_DATE > SYSDATE - 1 / 24;*/

  CURSOR CUR_TYPE IS
    SELECT DISTINCT CODE_NO AS AFFIRM_TYPE_ID
      FROM SY_CODE
     WHERE PARENT_CODE_NO = '16413';
  --获取总经理的PERSONID
  /*CURSOR CUR_BOSS_PERSONID IS
  SELECT HRD.MANAGER_EMP_ID PERSONID
     FROM HR_DEPARTMENT HRD 
    WHERE HRD.CPNY_ID = IN_CPNYID
       AND HRD.DEPT_LEVEL = 1;*/

BEGIN

  DELETE FROM SY_AFFIRM_RELATION_TB T
       WHERE T.CPNY_ID = IN_CPNYID;
         
  DECLARE
    CUR_DEP_ROW CUR_DEP%ROWTYPE;
  
  BEGIN
  
    OPEN CUR_DEP;
  
    LOOP
      FETCH CUR_DEP
        INTO CUR_DEP_ROW;
      EXIT WHEN CUR_DEP%NOTFOUND;
    
      var_COUNT := 1;
    
      DECLARE
        CUR_TYPE_ROW CUR_TYPE%ROWTYPE;
      BEGIN
      
        OPEN CUR_TYPE;
      
        LOOP
          FETCH CUR_TYPE
            INTO CUR_TYPE_ROW;
          EXIT WHEN CUR_TYPE%NOTFOUND;
        
          INSERT INTO SY_AFFIRM_RELATION_TB
            (AFFIRM_RELATION_NO,
             CPNY_ID,
             AFFIRMOR_ID,
             AFFIRM_TYPE_ID,
             AFFIRM_LEVEL,
             AFFIRM_OBJECT,
             CREATE_DATE,
             CREATED_BY,
             ACTIVITY)
          VALUES
            (SY_AFFIRM_RELATION_NEW_SEQ.NEXTVAL,
             CUR_DEP_ROW.CPNY_ID,
             CUR_DEP_ROW.MANAGER_EMP_ID,
             CUR_TYPE_ROW.AFFIRM_TYPE_ID,
             VAR_COUNT,
             CUR_DEP_ROW.DEPTID,
             SYSDATE,
             'AUTO0',
             1);
        END LOOP;
        CLOSE CUR_TYPE;
      end;
    
      IF CUR_DEP_ROW.MANAGER_EMP_ID IS NULL THEN
        VAR_COUNT := 0;
      END IF;
      VAR_PARENT_DEPTID := CUR_DEP_ROW.PARENT_DEPT_NO;
      LOOP
        EXIT WHEN(VAR_PARENT_DEPTID IS NULL);
      
        BEGIN
          SELECT H.DEPTID, H.MANAGER_EMP_ID, H.PARENT_DEPT_NO
            INTO VAR_DEPTID, VAR_MANAGER, VAR_PARENT_DEPTID
            FROM hr_department H
           WHERE H.DEPTNO = VAR_PARENT_DEPTID
             AND h.cpny_id = IN_CPNYID;
        EXCEPTION
          WHEN OTHERS THEN
            VAR_DEPTID        := NULL;
            VAR_MANAGER       := NULL;
            VAR_PARENT_DEPTID := NULL;
          
        end;
      
        DECLARE
          CUR_TYPE_ROW CUR_TYPE%ROWTYPE;
        BEGIN
          OPEN CUR_TYPE;
          LOOP
            FETCH CUR_TYPE
              INTO CUR_TYPE_ROW;
            EXIT WHEN CUR_TYPE%NOTFOUND;
            if VAR_MANAGER is not null then
              INSERT INTO sy_affirm_relation_tb
                (affirm_relation_no,
                 cpny_id,
                 affirmor_id,
                 affirm_type_id,
                 affirm_level,
                 affirm_object,
                 create_date,
                 created_by,
                 Activity)
              VALUES
                (SY_AFFIRM_RELATION_NEW_SEQ.NEXTVAL,
                 CUR_DEP_ROW.cpny_id,
                 VAR_MANAGER,
                 CUR_TYPE_ROW.affirm_type_id,
                 var_COUNT + 1,
                 CUR_DEP_ROW.DEPTID,
                 SYSDATE,
                 'AUTO1',
                 1);
            end if;
          
          END LOOP;
          CLOSE CUR_TYPE;
        end;
      
        var_COUNT := var_COUNT + 1;
      
      END LOOP;
    
    END LOOP;
  
    CLOSE CUR_DEP;
  END;

  COMMIT;

END AR_CREATE_SHANGJI_SPC;
/

