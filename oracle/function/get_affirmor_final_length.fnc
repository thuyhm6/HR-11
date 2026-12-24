CREATE OR REPLACE FUNCTION "GET_AFFIRMOR_FINAL_LENGTH" (IN_PERSONID      IN VARCHAR2,
                                                           IN_APPLYTYPECODE IN VARCHAR2,
                                                           IN_APPLYLENGTH   IN VARCHAR2)
  RETURN VARCHAR2 IS
  /******************************************************************************

     NAME    :    -- GET_AFFIRMORLIST_BY_PERSON_ID
     PURPOSE :    -- 获取最终确认的审批者长度
     IMPUT   :    --
     OUTPUT  :    -- DATE
     CREATEDATE : -- 2014-07-30
  ******************************************************************************/

  I                NUMBER := 0;
  V_AFFIRMLEVEL    VARCHAR2(10);
  V_PARAM_COUNT    NUMBER := 0;

  V_CPNY_ID       VARCHAR2(20);
  V_SQL_OUTSTR1   VARCHAR2(500);

  CURSOR CUS_ESSAPPLY_PARAMLIST IS
    SELECT REFERENCN_FLAG,
           REFERENCN_FROM_FLAG,
           REFERENCN_FROM_OFFSET,
           REFERENCN_FROM_RELATION,
           REFERENCN_TO_FLAG,
           REFERENCN_TO_OFFSET,
           REFERENCN_TO_RELATION,
           APPLY_TYPE,
           AFFIRM_LEVEL
      FROM ESS_LEAVE_APPLY_PARAM_FINAL ESS
     WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
       AND ESS.REFERENCN_FLAG = '1'
       AND ESS.CPNY_ID = V_CPNY_ID
     ORDER BY AFFIRM_LEVEL;

BEGIN
  DBMS_OUTPUT.ENABLE (buffer_size=>null) ;
  --获取法人代码
  BEGIN
    SELECT CPNY_ID
      INTO V_CPNY_ID
      FROM HR_EMPLOYEE
     WHERE PERSON_ID = IN_PERSONID;
  EXCEPTION
    WHEN OTHERS THEN
      V_CPNY_ID := '';
  END;

  BEGIN
    IF (IN_APPLYTYPECODE IS NOT NULL AND LENGTH(IN_APPLYTYPECODE) > 0) AND
       (IN_APPLYLENGTH IS NOT NULL AND LENGTH(IN_APPLYLENGTH) > 0) THEN

      SELECT COUNT(1) INTO V_PARAM_COUNT
      FROM ESS_LEAVE_APPLY_PARAM_FINAL ESS
     WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
       AND ESS.REFERENCN_FLAG = '1'
       AND ESS.CPNY_ID = V_CPNY_ID;

      IF V_PARAM_COUNT > 0 THEN

      V_SQL_OUTSTR1 := ' SELECT CASE  ';
      FOR CUS_EP_ROW IN CUS_ESSAPPLY_PARAMLIST LOOP

        IF (CUS_EP_ROW.REFERENCN_FROM_FLAG = '1' AND
           CUS_EP_ROW.REFERENCN_TO_FLAG = '1') THEN
          V_SQL_OUTSTR1 := V_SQL_OUTSTR1 || ' WHEN ' || IN_APPLYLENGTH ||
                           CUS_EP_ROW.REFERENCN_FROM_RELATION ||
                           CUS_EP_ROW.REFERENCN_FROM_OFFSET || ' AND ' ||
                           IN_APPLYLENGTH ||
                           CUS_EP_ROW.REFERENCN_TO_RELATION ||
                           CUS_EP_ROW.REFERENCN_TO_OFFSET || ' THEN ' ||
                           '''' || CUS_EP_ROW.AFFIRM_LEVEL ||  '''';
        ELSIF (CUS_EP_ROW.REFERENCN_FROM_FLAG = '1' AND
              CUS_EP_ROW.REFERENCN_TO_FLAG = '0') THEN
          V_SQL_OUTSTR1 := V_SQL_OUTSTR1 || ' WHEN ' || IN_APPLYLENGTH ||
                           CUS_EP_ROW.REFERENCN_FROM_RELATION ||
                           CUS_EP_ROW.REFERENCN_FROM_OFFSET || ' THEN ' ||
                           '''' || CUS_EP_ROW.AFFIRM_LEVEL || '''';
        ELSIF (CUS_EP_ROW.REFERENCN_FROM_FLAG = '0' AND
              CUS_EP_ROW.REFERENCN_TO_FLAG = '1') THEN
          V_SQL_OUTSTR1 := V_SQL_OUTSTR1 || ' WHEN ' || IN_APPLYLENGTH ||
                           CUS_EP_ROW.REFERENCN_TO_RELATION ||
                           CUS_EP_ROW.REFERENCN_TO_OFFSET || ' THEN ' ||
                           '''' || CUS_EP_ROW.AFFIRM_LEVEL ||  '''';
        END IF;
        I := I + 1;
      END LOOP;
      V_SQL_OUTSTR1 := V_SQL_OUTSTR1 ||
                       ' ELSE ''99'' END AS AFFIRMLEVEL  FROM DUAL ';
      ELSE
        I := 1;
        V_SQL_OUTSTR1 := 'SELECT ''99'' FROM DUAL';
      END IF;
    END IF;

    IF I > 0 THEN
      I := 0;
      WHILE I * 150 <= LENGTH(V_SQL_OUTSTR1) LOOP
        DBMS_OUTPUT.PUT_LINE(SUBSTR(V_SQL_OUTSTR1, I * 150, 150));
        I := I + 1;
      END LOOP;

      BEGIN
        EXECUTE IMMEDIATE V_SQL_OUTSTR1
          INTO V_AFFIRMLEVEL;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE_APPLICATION_ERROR(-20101,
                                  '[' || V_SQL_OUTSTR1 || ']');
         V_AFFIRMLEVEL := 99;
      END;
    END IF;
  END;

  RETURN V_AFFIRMLEVEL;
END;
/

