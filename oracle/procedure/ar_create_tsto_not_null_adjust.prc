CREATE OR REPLACE PROCEDURE "AR_CREATE_TSTO_NOT_NULL_ADJUST" (
                                                  IN_START_DATE VARCHAR2,
                                                  IN_END_DATE VARCHAR2,
                                                  IN_CPNY_ID  VARCHAR2,
                                                  in_EMP_ID VARCHAR2)
-----------TSTO插入一条加班
AUTHID CURRENT_USER IS
  VAR_DATE_COUNT             INT := 0;
  VAR_TEMP_COUNT             INT := 0;
  VAR_TIME                   DATE := SYSDATE;
  VAR_INTIME                 DATE;
  VAR_OUTTIME                DATE;
  VAR_SHIFTNO                VARCHAR2(30); --当前班次
  VAR_NEXT_SHIFTNO           VARCHAR2(30); --次日班次
  VAR_SHIFTFROMTIME          DATE; --当前班次开始时间
  VAR_NEXT_SHIFTFROMTIME     DATE; --次日班次开始时间
  VAR_SHIFTFROMTIME_CAL      DATE; --当前班次开始时间 计算用
  VAR_NEXT_SHIFTFROMTIME_CAL DATE; --次日班次开始时间 计算用
  VAR_SHIFTFROMTIME_STR_CAL       VARCHAR2(50); --当前班次开始时间 计算用
  VAR_NEXT_SHIFTFROMTIME_STR_CAL  VARCHAR2(50); --次日班次开始时间 计算用
  VAR_TEMP                   VARCHAR2(50);
  VAR_IF_TIME                DATE; --判断时间
  VAR_INOUT_TYPE             VARCHAR2(20); --进出门判断
  VAR_YEBAN_FLAG             INT := 0;
  VAR_DATE_TYPE              VARCHAR(20);--日期类型
   VAR_STATUS_CODE              VARCHAR(1000);--当前状态
   VAR_UNIT                     VARCHAR(30);
   VAR_MAX_VALUE                NUMBER:=0;
    VAR_ITEM_NO              VARCHAR2(100);--明细项目N
      VAR_IN_STR             VARCHAR2(100);--明细项目No
      VAR_OUT_STR             VARCHAR2(100);--明细项目No
      VAR_ALLOWANCE           NUMBER;--中夜班津贴
      VAR_MONTH           VARCHAR2(10);--临时月
      VAR_ISHAVEYN           NUMBER;--判断是否存在ar_detail
      VAR_GROUP_ID       VARCHAR(20);
      VAR_FINAL_DATE     VARCHAR2(20);
  NO_PERMIT EXCEPTION;
-- 定义开始日期到结束日期间的日期游标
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
     AND HR_EMPLOYEE.EMPID NOT LIKE '11111%'
     AND ( (HR_EMPLOYEE.CPNY_ID = 'TSTO' AND HR_EMPLOYEE.SHIFT_NO IS NOT NULL)
         OR HR_EMPLOYEE.CPNY_ID = 'SST');

BEGIN
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';

     FOR DATE_ROW IN CUR_DATE LOOP
      BEGIN
         FOR EMP_ROW IN CUR_EMP(DATE_ROW.AR_DATE_STR) LOOP
          BEGIN
         --获取当天罪行的shift_no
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
        --TSTO要求夜班开始和结束日期同一天
        IF VAR_SHIFTNO IN ('14013824','14013832','14013826','14013834','14013825','14013833','14013831','14013839')THEN
             VAR_OUTTIME := TO_DATE(TO_CHAR(VAR_INTIME,'YYYY/MM/DD')||' '||TO_CHAR(VAR_OUTTIME,'HH24:MI:SS'),'YYYY/MM/DD HH24:MI:SS');
        END IF;

        --获取截止日期
        VAR_FINAL_DATE := LAST_DAY(ADD_MONTHS(TO_DATE(REPLACE(DATE_ROW.AR_DATE_STR,'/',''),'YYYYMMDD'),1));
               --加班
         if VAR_DATE_TYPE = '1440' then
        VAR_ITEM_NO :='141444';
        elsif VAR_DATE_TYPE = '1441' then
        VAR_ITEM_NO:='141445';
        elsif VAR_DATE_TYPE = '1442' then
        VAR_ITEM_NO:='141446';
        end if;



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
                        CONFIRM_FLAG,
                        POST_GRADE_NO,
                        ALLOWANCE,
                        Created_By,
                        Create_Date,
                        FINAL_DATE,
                        ADJUST_FLAG
                        )
                VALUES(  AR_DETAIL_TSTO_APPLY_SEQ.NEXTVAL,
                        EMP_ROW.PERSON_ID,
                         VAR_INTIME,
                        CASE WHEN VAR_DATE_TYPE = '1440' THEN VAR_OUTTIME ELSE VAR_INTIME END,
                        DATE_ROW.AR_DATE_STR,
                        TO_CHAR(ADD_MONTHS(TO_DATE(IN_START_DATE,'YYYY/MM/DD'),1),'YYYYMM'),
                        0,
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
                         14014306,
                         1,
                         0,
                         1,
                         0,
                         EMP_ROW.POST_GRADE_NO,
                         nvl(VAR_ALLOWANCE,0),
                         'SYS',SYSDATE,VAR_FINAL_DATE,0);
          END;
        END LOOP;
      END;
         VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
    END LOOP;
    COMMIT;
   --END IF ;


  /*INOUT_EMPID := IN_MONTH_STR||'月' || TO_CHAR(VAR_DATE_COUNT) || ' 天数据生成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';*/
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

