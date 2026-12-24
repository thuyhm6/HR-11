CREATE OR REPLACE PROCEDURE "AR_CREATE_DETAIL_NOTFIND141441" (IN_START_DATE VARCHAR2,
                                                  IN_END_DATE VARCHAR2,
                                                  IN_CPNY_ID  VARCHAR2,
                                                  in_EMP_ID VARCHAR2,
                                                  IN_TYPE VARCHAR2,
                                                  V_IN_TIME VARCHAR2,
                                                  V_OUT_TIME VARCHAR2)
-----------LGE 考勤读取 proc   考勤员别读取
AUTHID CURRENT_USER IS
  VAR_DATE_COUNT             INT := 0;
  VAR_TEMP_COUNT             INT := 0;
  VAR_LENGTH                 NUMBER(6,2) := 0;
  VAR_INTIME                 DATE;
  VAR_OUTTIME                DATE;
  VAR_SHIFTNO                VARCHAR2(30); --当前班次
  VAR_INTIME_L               DATE;
  VAR_OUTTIME_L              DATE;
  VAR_GROUP_ID               VARCHAR2(30);
  VAR_DATE_TYPE              VARCHAR(20);--日期类型
   VAR_STATUS_CODE              VARCHAR(1000);--当前状态
   VAR_UNIT                     VARCHAR(30);
   VAR_MAX_VALUE                NUMBER:=0;
    VAR_ITEM_NO              VARCHAR2(100);--明细项目N
      VAR_ALLOWANCE           NUMBER;--中夜班津贴

  NO_PERMIT EXCEPTION;
-- 定义开始日期到结束日期间的日期游标
 CURSOR CUR_DATE IS
    SELECT TO_CHAR(DDATE, 'YYYY/MM/DD') AR_DATE_STR,IWEEK,DDATE
      FROM AR_CALENDER T
     WHERE DDATE_STR BETWEEN IN_START_DATE AND IN_END_DATE
       AND CPNY_ID = IN_CPNY_ID
     ORDER BY DDATE;


   CURSOR CUR_EMP(CUR_IN_AR_DATE_STR VARCHAR2) IS
    SELECT HR_EMPLOYEE.EMPID, HR_EMPLOYEE.PERSON_ID,HR_EMPLOYEE.DEPTNO,
           HR_EMPLOYEE.SHIFT_NO,HR_EMPLOYEE.POST_GRADE_NO
      FROM HR_EMPLOYEE
     WHERE HR_EMPLOYEE.CPNY_ID = IN_CPNY_ID
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'))
       AND HR_EMPLOYEE.PERSON_ID LIKE '%'|| in_EMP_ID ||'%'
     AND HR_EMPLOYEE.SHIFT_NO IS NOT NULL;

BEGIN
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';

IF IN_CPNY_ID =  'TSTO' THEN

     FOR DATE_ROW IN CUR_DATE LOOP
      BEGIN
         FOR EMP_ROW IN CUR_EMP(DATE_ROW.AR_DATE_STR) LOOP
          BEGIN

           ---当天班次no
            VAR_SHIFTNO := get_ar_from_ar_detail_shiftno(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
            --获取最新的DATE_TYPE日期类型
           VAR_DATE_TYPE := get_ar_from_ar_detail_datetype(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
            --获取最新的GROUP_ID
           VAR_GROUP_ID :=  get_ar_from_ar_detail_groupid(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
            --当前状态
            VAR_STATUS_CODE := GET_STATUS_CODE_DAILY(DATE_ROW.AR_DATE_STR,EMP_ROW.PERSON_ID);

            --获取中夜班津贴
            SELECT AST.OT_ALLOWANCE INTO VAR_ALLOWANCE
            FROM AR_SHIFT010 AST
            WHERE AST.SHIFT_NO = VAR_SHIFTNO;

            --班次对应的开始结束时间
       SELECT MIN(BEGIN_DAY_OFFSET -- 班次可能存在多条班次信息
                  + TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                            TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                            'YYYY/MM/DD HH24:mi:ss')) FROM_TIME,
              MAX(END_DAY_OFFSET +
                  TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                          TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                          'YYYY/MM/DD HH24:mi:ss')) TO_TIME
         INTO VAR_INTIME, VAR_OUTTIME
         FROM AR_SHIFT020
        WHERE SHIFT_NO = VAR_SHIFTNO;
        --参数:单位,最大数
        IF IN_TYPE = 'CHIDAO' THEN
           VAR_OUTTIME_L := TO_DATE(TO_CHAR(VAR_INTIME,'YYYY/MM/DD')||' '||TO_CHAR(VAR_OUTTIME,'HH24:MI:SS'),'YYYY/MM/DD HH24:MI:SS');
           IF VAR_SHIFTNO IN ('14013824','14013826','14013825','14013831') THEN
             VAR_INTIME_L := TO_DATE(TO_CHAR(VAR_INTIME,'YYYY/MM/DD')||' '||V_OUT_TIME,'YYYY/MM/DD HH24:MI:SS');
           ELSE
             VAR_INTIME_L := TO_DATE(TO_CHAR(VAR_OUTTIME,'YYYY/MM/DD')||' '||V_OUT_TIME,'YYYY/MM/DD HH24:MI:SS');
           END IF;
           VAR_ITEM_NO:='141441';
           VAR_LENGTH := GET_AR_LEAVE_LENGTH(EMP_ROW.PERSON_ID,'TSTO',
                                             VAR_INTIME_L,
                                             VAR_OUTTIME_L,
                                             '141441'
                                          );
        ELSE
          VAR_OUTTIME_L := TO_DATE(TO_CHAR(VAR_INTIME,'YYYY/MM/DD')||' '||V_IN_TIME,'YYYY/MM/DD HH24:MI:SS');
           IF VAR_SHIFTNO IN ('14013824','14013826','14013825','14013831') THEN
             VAR_INTIME_L := TO_DATE(TO_CHAR(VAR_INTIME,'YYYY/MM/DD')||' '||TO_CHAR(VAR_INTIME,'HH24:MI:SS'),'YYYY/MM/DD HH24:MI:SS');
           ELSE
             VAR_INTIME_L := TO_DATE(TO_CHAR(VAR_OUTTIME,'YYYY/MM/DD')||' '||TO_CHAR(VAR_INTIME,'HH24:MI:SS'),'YYYY/MM/DD HH24:MI:SS');
           END IF;
           VAR_ITEM_NO:='141442';
            VAR_LENGTH := GET_AR_LEAVE_LENGTH(EMP_ROW.PERSON_ID,'TSTO',
                                             VAR_INTIME_L,
                                             VAR_OUTTIME_L,
                                             '141442'
                                          );
        END IF;
        --正常出勤/休息
        SELECT AR_ITEM_PARAM.UNIT,AR_ITEM_PARAM.MAX_VALUE INTO VAR_UNIT,VAR_MAX_VALUE
          FROM AR_ITEM, AR_ITEM_PARAM
         WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
           AND AR_ITEM_PARAM.CPNY_ID = 'TSTO'
           AND AR_ITEM.ITEM_NO =VAR_ITEM_NO
           AND GROUP_NO ='constant';
            INSERT INTO AR_DETAIL_TSTO_APPLY (PK_NO,
                        PERSON_ID,
                        FROM_TIME,
                        TO_TIME,
                        AR_DATE_STR,
                        AR_MONTH_STR,
                        QUANTITY,
                        LOCK_YN,
                        DATE_TYPE,
                        UNIT,
                        ITEM_NO,
                        SHIFT_NO,
                        STATUS_CODE,
                        STATUS_NAME,
                        GROUP_ID,
                        DEPT_NO,
                        IWEEK,
                        AFFIRM_FLAG,
                        DELETE_FLAG,
                        ACTIVITY,
                        INPUT_FLAG,
                        NULL_FLAG,
                        CONFIRM_FLAG,
                        POST_GRADE_NO,
                        ALLOWANCE,
                        Created_By,
                        Create_Date
                        )
                VALUES(  AR_DETAIL_TSTO_APPLY_SEQ.NEXTVAL,
                        EMP_ROW.PERSON_ID,
                        VAR_INTIME_L,
                        VAR_OUTTIME_L,
                        DATE_ROW.AR_DATE_STR,
                        TO_CHAR(ADD_MONTHS(DATE_ROW.DDATE,1),'YYYYMM'),
                        VAR_LENGTH,
                        'N',
                        VAR_DATE_TYPE,
                        VAR_UNIT,
                        VAR_ITEM_NO,
                        VAR_SHIFTNO,
                        VAR_STATUS_CODE,
                        get_global_name(VAR_STATUS_CODE,'zh'),
                        VAR_GROUP_ID,
                         EMP_ROW.DEPTNO,
                         DATE_ROW.IWEEK,
                         14014307,
                         1,
                         0,
                         1,
                         1,
                         0,
                         EMP_ROW.POST_GRADE_NO,
                         nvl(VAR_ALLOWANCE,0),
                         'SYS',SYSDATE);


          END;
        END LOOP;
      END;
    END LOOP;
    COMMIT;
ELSE

   IF VAR_TEMP_COUNT = 0 THEN

     FOR DATE_ROW IN CUR_DATE LOOP
      BEGIN
         FOR EMP_ROW IN CUR_EMP(DATE_ROW.AR_DATE_STR) LOOP
          BEGIN

           ---当天班次no
            VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
           --班次对应的日期类型
            SELECT T.DATATYPE INTO VAR_DATE_TYPE FROM  AR_SHIFT010 T WHERE T.SHIFT_NO= VAR_SHIFTNO AND T.CPNY_ID=IN_CPNY_ID;
            --当前状态
            VAR_STATUS_CODE := GET_STATUS_CODE_DAILY(DATE_ROW.AR_DATE_STR,EMP_ROW.PERSON_ID);

            --班次对应的开始结束时间
       SELECT MIN(BEGIN_DAY_OFFSET -- 班次可能存在多条班次信息
                  + TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                            TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                            'YYYY/MM/DD HH24:mi:ss')) FROM_TIME,
              MAX(END_DAY_OFFSET +
                  TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                          TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                          'YYYY/MM/DD HH24:mi:ss')) TO_TIME
         INTO VAR_INTIME, VAR_OUTTIME
         FROM AR_SHIFT020
        WHERE SHIFT_NO = VAR_SHIFTNO;
        --参数:单位,最大数
         if VAR_DATE_TYPE = '1440' then
            VAR_ITEM_NO :='141439';
            elsif VAR_DATE_TYPE = '1441' then
            VAR_ITEM_NO:='141440';
            elsif VAR_DATE_TYPE = '1442' then
            VAR_ITEM_NO:='141440';
            end if;
        --正常出勤/休息
        SELECT AR_ITEM_PARAM.UNIT,AR_ITEM_PARAM.MAX_VALUE INTO VAR_UNIT,VAR_MAX_VALUE
          FROM AR_ITEM, AR_ITEM_PARAM
         WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
           AND AR_ITEM_PARAM.CPNY_ID = 'SST'
           AND AR_ITEM.ITEM_NO =VAR_ITEM_NO
           AND GROUP_NO ='constant';
            INSERT INTO AR_DETAIL_SST_APPLY (PK_NO,
                        PERSON_ID,
                        FROM_TIME,
                        TO_TIME,
                        AR_DATE_STR,
                        AR_MONTH_STR,
                        QUANTITY,
                        LOCK_YN,
                        DATE_TYPE,
                        UNIT,
                        ITEM_NO,
                        SHIFT_NO,
                        STATUS_CODE,
                        STATUS_NAME,
                        GROUP_ID,
                        DEPT_NO,
                        IWEEK,
                        AFFIRM_FLAG,
                        DELETE_FLAG,
                        ACTIVITY,
                        INPUT_FLAG,
                        NULL_FLAG,
                        CONFIRM_FLAG,
                        POST_GRADE_NO,
                        Created_By,
                        Create_Date
                        )
                VALUES(  AR_DETAIL_SST_APPLY_SEQ.NEXTVAL,
                        EMP_ROW.PERSON_ID,
                        VAR_INTIME,
                        VAR_OUTTIME,
                        DATE_ROW.AR_DATE_STR,
                        TO_CHAR(ADD_MONTHS(DATE_ROW.DDATE,1),'YYYYMM'),
                        VAR_MAX_VALUE,
                        'N',
                        VAR_DATE_TYPE,
                        VAR_UNIT,
                        VAR_ITEM_NO,
                        VAR_SHIFTNO,
                        VAR_STATUS_CODE,
                        get_global_name(VAR_STATUS_CODE,'zh'),
                        EMP_ROW.SHIFT_NO,
                         EMP_ROW.DEPTNO,
                         DATE_ROW.IWEEK,
                         14014306,
                         1,
                         1,
                         1,
                         1,
                         0,
                         EMP_ROW.POST_GRADE_NO,
                         'SYS',SYSDATE);

          END;
        END LOOP;
      END;
         VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
    END LOOP;
    COMMIT;
   END IF ;
END IF;


  /*INOUT_EMPID := IN_MONTH_STR||'月' || TO_CHAR(VAR_DATE_COUNT) || ' 天数据生成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';*/
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

