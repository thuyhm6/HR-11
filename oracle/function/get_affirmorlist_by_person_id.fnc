CREATE OR REPLACE FUNCTION "GET_AFFIRMORLIST_BY_PERSON_ID" (IN_APPLYTYPENO    IN VARCHAR2,
                                                           IN_PERSONID       IN VARCHAR2,
                                                           IN_APPLYTYPECODE1 IN VARCHAR2,
                                                           IN_APPLYLENGTH1   IN VARCHAR2)
  RETURN VARCHAR2 IS
  /******************************************************************************

     NAME    :    -- GET_AFFIRMORLIST_BY_PERSON_ID
     PURPOSE :    -- 取审批线
     IMPUT   :    --
     OUTPUT  :    -- DATE
     CREATEDATE : -- 2014-07-30
  ******************************************************************************/

  I                NUMBER := 0;
  V_AFFIRMLEVEL    VARCHAR2(10);
  V_AFFIRM_INFO    VARCHAR2(10) := '20';
  V_PERSONID_COUNT NUMBER := 0;
  V_PERSONID_CNT   NUMBER := 0;
  V_PARAM_COUNT    NUMBER := 0;
  V_AFFIRM_LEVEL   VARCHAR2(10);
  V_LOW_LEVEL      VARCHAR2(10);
  V_HIGH_LEVEL     VARCHAR2(10);
  V_LANGAGE     VARCHAR2(10) := 'zh';
  
  V_CPNY_ID               VARCHAR2(20);
  V_DEPTNO                VARCHAR2(20);
  V_BRANCH                VARCHAR2(20);
  V_EMP_TYPE_CODE         VARCHAR2(20);
  V_AFFIRM_OBJECT         VARCHAR2(20);
  V_AFFIRM_OBJECT_SPECIAL VARCHAR2(20);
  V_SQL_OUTSTR1           VARCHAR2(500);
  V_SQL_OUTSTR2           VARCHAR2(2000);

  IN_APPLYTYPECODE VARCHAR2(20);
  IN_APPLYLENGTH   VARCHAR2(20);

  CURSOR CUS_ESSAPPLY_PARAMLIST IS
    SELECT REFERENCN_FLAG,
           REFERENCN_FROM_FLAG,
           REFERENCN_FROM_OFFSET,
           REFERENCN_FROM_RELATION,
           REFERENCN_TO_FLAG,
           REFERENCN_TO_OFFSET,
           REFERENCN_TO_RELATION,
           APPLY_TYPE,
           AFFIRM_LEVEL,
           LOW_LEVEL,
           HIGH_LEVEL
      FROM ESS_LEAVE_APPLY_PARAM ESS
     WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
       AND ESS.REFERENCN_FLAG = '1'
       AND ESS.CPNY_ID = V_CPNY_ID
     ORDER BY AFFIRM_LEVEL;

BEGIN
  DBMS_OUTPUT.ENABLE(buffer_size => null);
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
    SELECT DEPTNO, EMP_TYPE_CODE
      INTO V_DEPTNO, V_EMP_TYPE_CODE
      FROM HR_EMPLOYEE
     WHERE PERSON_ID = IN_PERSONID;
  EXCEPTION
    WHEN OTHERS THEN
      V_DEPTNO := '';
  END;
  
  --特殊处理
  IF V_DEPTNO = 'TJ' THEN
    V_SQL_OUTSTR2 := 'SELECT EMPID,
                       LOCAL_NAME,
                       POSITION_NO,
                       get_dept_name(DEPTNO, ''zh'') DEPTNAME,
                       get_global_name(POST_GRADE_NO, ''zh'') POSTIONNAME,
                       PERSON_ID AFFIRMOR_ID,
                       ROWNUM AS AFFIRM_LEVEL
                  FROM HR_EMPLOYEE
                 WHERE PERSON_ID = ''11111111''';
  RETURN V_SQL_OUTSTR2;
  END IF;
  
  IF IN_APPLYTYPECODE1 IS NULL OR LENGTH(IN_APPLYTYPECODE1) = 0 THEN
    IN_APPLYTYPECODE := IN_APPLYTYPENO;
  ELSE
    IN_APPLYTYPECODE := IN_APPLYTYPECODE1;
  END IF;
  IF IN_APPLYLENGTH1 IS NULL OR LENGTH(IN_APPLYLENGTH1) = 0 THEN
    IN_APPLYLENGTH := '0';
  ELSE
    IN_APPLYLENGTH := IN_APPLYLENGTH1;
  END IF;
  BEGIN
    IF (IN_APPLYTYPECODE IS NOT NULL AND LENGTH(IN_APPLYTYPECODE) > 0) AND
       (IN_APPLYLENGTH IS NOT NULL AND LENGTH(IN_APPLYLENGTH) > 0) THEN

      SELECT COUNT(1)
        INTO V_PARAM_COUNT
        FROM ESS_LEAVE_APPLY_PARAM ESS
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
                             CUS_EP_ROW.REFERENCN_TO_OFFSET || ' THEN ' || '''' ||
                             CUS_EP_ROW.AFFIRM_LEVEL || ',' ||
                             CUS_EP_ROW.LOW_LEVEL || ',' ||
                             CUS_EP_ROW.HIGH_LEVEL || '''';
          ELSIF (CUS_EP_ROW.REFERENCN_FROM_FLAG = '1' AND
                CUS_EP_ROW.REFERENCN_TO_FLAG = '0') THEN
            V_SQL_OUTSTR1 := V_SQL_OUTSTR1 || ' WHEN ' || IN_APPLYLENGTH ||
                             CUS_EP_ROW.REFERENCN_FROM_RELATION ||
                             CUS_EP_ROW.REFERENCN_FROM_OFFSET || ' THEN ' || '''' ||
                             CUS_EP_ROW.AFFIRM_LEVEL || ',' ||
                             CUS_EP_ROW.LOW_LEVEL || ',' ||
                             CUS_EP_ROW.HIGH_LEVEL || '''';
          ELSIF (CUS_EP_ROW.REFERENCN_FROM_FLAG = '0' AND
                CUS_EP_ROW.REFERENCN_TO_FLAG = '1') THEN
            V_SQL_OUTSTR1 := V_SQL_OUTSTR1 || ' WHEN ' || IN_APPLYLENGTH ||
                             CUS_EP_ROW.REFERENCN_TO_RELATION ||
                             CUS_EP_ROW.REFERENCN_TO_OFFSET || ' THEN ' || '''' ||
                             CUS_EP_ROW.AFFIRM_LEVEL || ',' ||
                             CUS_EP_ROW.LOW_LEVEL || ',' ||
                             CUS_EP_ROW.HIGH_LEVEL || '''';
          END IF;
          I := I + 1;
        END LOOP;
        V_SQL_OUTSTR1 := V_SQL_OUTSTR1 ||
                         ' ELSE '',,'' END AS AFFIRMLEVEL  FROM DUAL ';
      ELSE
        I             := 1;
        V_SQL_OUTSTR1 := 'SELECT ''99,,'' FROM DUAL';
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
        V_AFFIRM_INFO  := V_AFFIRMLEVEL;
        V_AFFIRM_LEVEL := SUBSTR(V_AFFIRM_INFO,
                                 1,
                                 INSTR(V_AFFIRM_INFO, ',') - 1);
        V_AFFIRM_INFO  := SUBSTR(V_AFFIRM_INFO,
                                 INSTR(V_AFFIRM_INFO, ',') + 1);
        V_LOW_LEVEL    := SUBSTR(V_AFFIRM_INFO,
                                 1,
                                 INSTR(V_AFFIRM_INFO, ',') - 1);
        V_HIGH_LEVEL   := SUBSTR(V_AFFIRM_INFO,
                                 INSTR(V_AFFIRM_INFO, ',') + 1);
      EXCEPTION
        WHEN OTHERS THEN
          RAISE_APPLICATION_ERROR(-20101,
                                  '????????: [' || V_SQL_OUTSTR1 || ']');
      END;
    END IF;
  END;

  BEGIN
    --先查找特殊设置表里面的决裁线设置
    SELECT COUNT(*)
      INTO V_PERSONID_CNT
      FROM SY_AFFIRM_RELATION_SPECIAL YT
     WHERE YT.AFFIRM_TYPE_ID = IN_APPLYTYPECODE
       AND YT.AFFIRM_OBJECT = IN_PERSONID
       AND YT.CPNY_ID = V_CPNY_ID
       AND YT.ACTIVITY = '1';

    IF (V_PERSONID_CNT > 0) THEN
      V_AFFIRM_OBJECT_SPECIAL := IN_PERSONID;
    elsif V_PERSONID_CNT <= 0 then
      SELECT COUNT(*)
        INTO V_PERSONID_CNT
        FROM SY_AFFIRM_RELATION_SPECIAL YYT
       WHERE YYT.AFFIRM_TYPE_ID = IN_APPLYTYPECODE
         AND YYT.AFFIRM_OBJECT = V_DEPTNO
         AND YYT.CPNY_ID = V_CPNY_ID
         AND YYT.ACTIVITY = '1';
      IF (V_PERSONID_CNT > 0) THEN
        V_AFFIRM_OBJECT_SPECIAL := V_DEPTNO;
      elsif V_PERSONID_CNT <= 0 then
        SELECT COUNT(*)
          INTO V_PERSONID_COUNT
          FROM SY_AFFIRM_RELATION_TB T
         WHERE T.AFFIRM_TYPE_ID = IN_APPLYTYPENO
           AND T.AFFIRM_OBJECT = IN_PERSONID
           AND T.CPNY_ID = V_CPNY_ID
           AND T.ACTIVITY = '1';
        IF (V_PERSONID_COUNT > 0) THEN
          V_AFFIRM_OBJECT := IN_PERSONID;
        ELSE
          V_AFFIRM_OBJECT := V_DEPTNO;
        END IF;
      end if;
    end if;
  END;

  BEGIN

    IF (V_AFFIRM_OBJECT_SPECIAL IS NOT NULL AND
       LENGTH(V_AFFIRM_OBJECT_SPECIAL) > 0) THEN
      V_SQL_OUTSTR2 := ' SELECT EMPID, LOCAL_NAME, POSITION_NO,get_dept_name(DEPTNO,'''||V_LANGAGE||''') DEPTNAME,
                         get_global_name(POST_GRADE_NO,'''||V_LANGAGE||''') POSTIONNAME, AFFIRMOR_ID, ROWNUM AS AFFIRM_LEVEL' ||
                       ' FROM (SELECT * FROM (SELECT TEMP.*,' ||
                       ' ROW_NUMBER() OVER(PARTITION BY AFFIRMOR_ID ORDER BY AFFIRM_LEVEL DESC) CN' ||
                       ' FROM ( SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.DEPTNO, HR.POST_GRADE_NO,TB.AFFIRMOR_ID, TB.AFFIRM_LEVEL' ||
                       ' FROM SY_AFFIRM_RELATION_SPECIAL TB, HR_EMPLOYEE HR' ||
                       ' WHERE TB.AFFIRMOR_ID = HR.PERSON_ID' ||
                       ' AND TB.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPECODE || '''' ||
                       ' AND TB.AFFIRM_OBJECT = ''' ||
                       V_AFFIRM_OBJECT_SPECIAL || '''' ||
                       ' AND TB.CPNY_ID = ''' || V_CPNY_ID || '''' ||
                       ' AND TB.ACTIVITY = ''1''';
      V_SQL_OUTSTR2 := V_SQL_OUTSTR2 ||
                       ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)';
      V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' UNION ALL' ||
                       ' SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.DEPTNO, HR.POST_GRADE_NO,FB.AFFIRMOR_ID, FB.AFFIRM_LEVEL + 20' ||
                       ' FROM SY_AFFIRM_RELATION_FINAL FB, HR_EMPLOYEE HR' ||
                       ' WHERE FB.AFFIRMOR_ID = HR.PERSON_ID' ||
                       ' AND FB.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPECODE || '''' ||
                       ' AND FB.AFFIRM_OBJECT = ''' || V_DEPTNO || '''' ||
                       ' AND FB.CPNY_ID = ''' || V_CPNY_ID || '''' ||
                       ' AND FB.ACTIVITY = ''1''' ||
                       ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)' ||
                       ' WHERE ROWNUM <= GET_AFFIRMOR_FINAL_LENGTH(''' ||
                       IN_PERSONID || ''',''' || IN_APPLYTYPECODE ||
                       ''',''' || IN_APPLYLENGTH || ''')) TEMP)' ||
                       ' WHERE CN = 1 ORDER BY AFFIRM_LEVEL)';

    END IF;
    DBMS_OUTPUT.PUT_LINE('===========');
    I := 0;
    WHILE I * 150 <= LENGTH(V_SQL_OUTSTR2) LOOP
      DBMS_OUTPUT.PUT_LINE(SUBSTR(V_SQL_OUTSTR2, I * 150 + 1, 150));
      I := I + 1;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('===========');
  END;

  BEGIN

    IF (V_AFFIRM_OBJECT IS NOT NULL AND LENGTH(V_AFFIRM_OBJECT) > 0) THEN
      V_SQL_OUTSTR2 := ' SELECT EMPID, LOCAL_NAME, POSITION_NO,    get_dept_name(DEPTNO,'''||V_LANGAGE||''') DEPTNAME,
                       get_global_name(POST_GRADE_NO,'''||V_LANGAGE||''') POSTIONNAME, AFFIRMOR_ID, ROWNUM AS AFFIRM_LEVEL' ||
                       ' FROM (SELECT * FROM (SELECT TEMP.*,' ||
                       ' ROW_NUMBER() OVER(PARTITION BY AFFIRMOR_ID ORDER BY AFFIRM_LEVEL DESC) CN' ||
                       ' FROM ( SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.DEPTNO, HR.POST_GRADE_NO,T.AFFIRMOR_ID, T.AFFIRM_LEVEL' ||
                       ' FROM SY_AFFIRM_RELATION_TB T, HR_EMPLOYEE HR' ||
                       ' WHERE T.AFFIRMOR_ID = HR.PERSON_ID' ||
                       ' AND T.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPENO || '''' ||
                       ' AND T.AFFIRM_OBJECT = ''' || V_AFFIRM_OBJECT || '''' ||
                       ' AND T.CPNY_ID = ''' || V_CPNY_ID || '''';

      /* 促销员审批线最高到本支社的支社长 */
      IF V_CPNY_ID = 'LGECH' AND V_EMP_TYPE_CODE IN ('211804', '300000') THEN
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 ||
				                /* ' AND HR.POSITION_NO IN (''Part Leader'',''Shil Leader'') ' || */
				                 ' AND EXISTS  ' ||
												 '    (SELECT ''X''' ||
												 '	    FROM HR_DEPARTMENT PT ' ||
												 '			 WHERE CPNY_ID = ''LGECH''' ||
												 '		   AND PT.MANAGER_EMP_ID = HR.PERSON_ID ' ||
				                 '       AND PT.DEPTNO IN ' ||
                         '   (SELECT P.DEPTNO ' ||
                         '     FROM HR_DEPARTMENT P ' ||
                         '    WHERE P.CPNY_ID = ''LGECH''' ||
                         '      START WITH P.DEPTNO =''' || V_BRANCH || '''' ||
                         '      CONNECT BY PRIOR P.DEPTNO = P.PARENT_DEPT_NO ' ||
                         '     )) ';
      END IF;

      V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND T.ACTIVITY = ''1''';

      IF V_LOW_LEVEL IS NOT NULL AND V_HIGH_LEVEL IS NOT NULL AND V_CPNY_ID <> 'LGEQH' THEN
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND EXISTS ( ' ||
                         ' SELECT 1 FROM SY_AFFIRM_LEVEL_SETUP A WHERE A.DUTY = HR.POSITION_NO AND A.CPNY_ID = HR.CPNY_ID ' ||
                         ' AND A.AFFIRM_LEVEL >= ' || V_LOW_LEVEL ||
                         ' AND A.AFFIRM_LEVEL <= ' || V_HIGH_LEVEL || ')';
      END IF;

      --YT法人 审批黑名单
      IF V_CPNY_ID = 'LGEYT' THEN
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND HR.PERSON_ID NOT IN (SELECT PERSON_ID FROM AFFIRM_BLACK_LIST)';
      END IF;

      --KS法人职责单独处理
      IF V_CPNY_ID = 'LGEQH' THEN
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND ( HR.POSITION_NO NOT IN ( ''Sub-section Leader-C'',''Section Leader-C'',''Unit Leader-C'')  OR HR.POSITION_NO IS NULL )';
      END IF;

      V_SQL_OUTSTR2 := V_SQL_OUTSTR2 ||
                       ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)';
      IF V_AFFIRM_LEVEL IS NOT NULL THEN
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' WHERE ROWNUM <= ''' ||
                         V_AFFIRM_LEVEL || '''';
      END IF;
      V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' UNION ALL' ||
                       ' SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO,HR.DEPTNO,HR.POST_GRADE_NO, F.AFFIRMOR_ID, F.AFFIRM_LEVEL + 20' ||
                       ' FROM SY_AFFIRM_RELATION_FINAL F, HR_EMPLOYEE HR' ||
                       ' WHERE F.AFFIRMOR_ID = HR.PERSON_ID' ||
                       ' AND F.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPECODE || '''' ||
                       ' AND F.AFFIRM_OBJECT = ''' || V_DEPTNO || '''' ||
                       ' AND F.CPNY_ID = ''' || V_CPNY_ID || '''' ||
                       ' AND F.ACTIVITY = ''1''' ||
                       ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)' ||
                       ' WHERE ROWNUM <= GET_AFFIRMOR_FINAL_LENGTH(''' ||
                       IN_PERSONID || ''',''' || IN_APPLYTYPECODE ||
                       ''',''' || IN_APPLYLENGTH || ''')) TEMP)' ||
                       ' WHERE CN = 1 ORDER BY AFFIRM_LEVEL)';

    END IF;
    /* HZ事务职周末加班小时超过8小时时，决裁线自动追加到HR   Team长HZ050151决裁，在自动追加给管理担当HZ107313决裁 */
      IF V_CPNY_ID = 'LGEHZ' AND V_EMP_TYPE_CODE IN ('210854','211792') AND IN_APPLYTYPECODE = '33' AND IN_APPLYLENGTH > 8 THEN
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 ||
				                 ' UNION ALL' ||
                         ' SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.PERSON_ID,HR.DEPTNO,HR.POST_GRADE_NO, 50 AS AFFIRM_LEVEL'||
                         ' FROM HR_DEPARTMENT D, HR_EMPLOYEE HR'||
                         ' WHERE D.MANAGER_EMP_ID = HR.PERSON_ID'||
                         ' AND D.CPNY_ID = HR.CPNY_ID'||
                         ' AND D.DEPTNO = ''122915'''||
                         ' UNION ALL'||
                         ' SELECT DHR.EMPID, DHR.LOCAL_NAME, DHR.POSITION_NO, DHR.PERSON_ID, 51 AS AFFIRM_LEVEL'||
                         ' FROM HR_DEPARTMENT DD, HR_EMPLOYEE DHR'||
                         ' WHERE DD.MANAGER_EMP_ID = DHR.PERSON_ID'||
                         ' AND DD.CPNY_ID = DHR.CPNY_ID'||
                         ' AND DD.DEPTNO = ''108153'')'||
                         ' WHERE 1 = 1 ORDER BY AFFIRM_LEVEL';
      END IF;
    DBMS_OUTPUT.PUT_LINE('===========');
    I := 0;
    WHILE I * 150 <= LENGTH(V_SQL_OUTSTR2) LOOP
      DBMS_OUTPUT.PUT_LINE(SUBSTR(V_SQL_OUTSTR2, I * 150 + 1, 150));
      I := I + 1;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('===========');
  END;

  RETURN V_SQL_OUTSTR2;
END;
/

