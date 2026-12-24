CREATE OR REPLACE PROCEDURE "AR_DETAIL_CUXIAOYUAN_CAL" (IN_CPNY_ID VARCHAR2 ,IN_PERSON_ID   VARCHAR2,IN_AR_DATE_STR VARCHAR2)

AUTHID CURRENT_USER IS
   VAR_JOB_TYPE_GROUP_NO         varchar2(100); --人员类型组名称
   VAR_DAQU_NO                   varchar2(100); --大区NO
   VAR_IWEEK_NO                  varchar2(10);--星期几


begin

 /******************************************************************************
     NAME    :    -- AR_DETAIL_CUXIAOYUAN_CAL
     PURPOSE :    -- 促销员 CH法人特殊计算逻辑
     NOTES:
     IMPUT   :    --IN_CPNY_ID 法人号 IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
     Author  :    -- roby
     CreateDate : -- 2014-8-12 13:38:08
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
/*

  VAR_FINAL_ITEM_NORMAL        INT := 141439; -- 常量，"正常出勤"的考勤项目号 16381
  VAR_FINAL_ITEM_ABSENT        INT := 141443; -- 常量，"旷工"的考勤项目号 16385
  VAR_FINAL_ITEM_HOLIDAY       INT := 141440; -- 常量，"休息"的考勤项目号 16382
  VAR_FINAL_ITEM_TARDINESS     INT := 141441; -- 常量，"迟到"的考勤项目号 16383
  VAR_FINAL_ITEM_TRUANCY       INT := 141442; -- 常量，"早退"的考勤项目号 16384


*/
 ----   促销员 CH法人
            ----  华北大区 促销员周6一天为周末加班（付薪） 时常 8小时
           ---非华北大区 促销员 周1-6 为正常出勤 8小时 周6日期类型改为’平日‘ (通过排班解决 不在这里修改)
    SELECT T.IWEEK INTO VAR_IWEEK_NO FROM AR_CALENDER T WHERE T.DDATE_STR = TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'YYYY/MM/DD') AND T.CPNY_ID = IN_CPNY_ID;
 --- DBMS_OUTPUT.PUT_LINE('VAR_IWEEK_NO' ||VAR_IWEEK_NO);
          IF   VAR_IWEEK_NO ='6' THEN
               VAR_JOB_TYPE_GROUP_NO :=   GET_EMPTYPE_GROUP(IN_CPNY_ID,GET_JOB_TYPE_CODE_DAILY(IN_AR_DATE_STR,IN_PERSON_ID))  ;
             IF VAR_JOB_TYPE_GROUP_NO ='211814' THEN ----   促销员
                  SELECT    GET_DIVCODE_BY_DEPTNO(H.DEPTNO) INTO VAR_DAQU_NO FROM HR_EMPLOYEE H WHERE H.PERSON_ID=IN_PERSON_ID;
                     IF VAR_DAQU_NO ='212738' THEN ----  华北大区
                      ----  华北大区 促销员周6一天为周末加班（付薪） 时常 8小时
                       UPDATE  AR_DETAIL_TEMP P SET P.ITEM_NO ='141445', P.Quantity='8',P.Unit='HOUR' --周末加班（付薪）
                         WHERE P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                         AND P.ITEM_NO ='141440' ;--休息
                /*      ELSE
                         UPDATE  AR_DETAIL_TEMP P SET P.ITEM_NO ='141439', P.Quantity='8',P.Unit='HOUR',P.date_type='1440',P.shift_no='147745' --正常出勤
                         WHERE P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                         AND P.ITEM_NO ='141440' ;----休息
                         ---非华北大区 促销员 周1-6 为正常出勤 8小时 周6日期类型改为’平日'
                */
                    END IF ;

              END IF ;
          END IF ;
     end AR_DETAIL_CUXIAOYUAN_CAL;
/

