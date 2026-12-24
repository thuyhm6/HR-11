CREATE OR REPLACE PROCEDURE "AR_DETAIL_LASTMONTH_CALCULATE" (IN_PERSON_ID   VARCHAR2,
                                                    IN_AR_DATE_STR VARCHAR2,
                                                    OUT_STR        OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  VAR_CPNY_ID          HR_COMPANY.CPNY_ID%TYPE;
  VAR_COUNT            INT; --记数
  VAR_DATETYPE         AR_CALENDER.TYPEID%TYPE; --当日日期类型
  VAR_SHIFTNO          AR_SHIFT010.SHIFT_NO%TYPE; --员工当日班次号
  VAR_PREVIOUS_SHIFTNO AR_SHIFT010.SHIFT_NO%TYPE; --员工前日班次号
  VAR_NEXT_SHIFTNO     AR_SHIFT010.SHIFT_NO%TYPE; --员工次日班次号
  VAR_GROUPNO          VARCHAR2(10); --员工组号,如未分组则值为'constant'
  VAR_DAtest_data_ssHr2ARTED      DATE; --员工入社日期
  VAR_DATELEFT         DATE; --员工退社日期
  VAR_STAT_NO          VARCHAR2(30); --考勤区间
  VAR_EMP_TYPE_CODE     VARCHAR2(30); -- EMP_TYPE_CODE

  VAR_GROUPNO_PARAM_CNT      NUMBER;
  VAR_ITEM_UNIT              AR_ITEM_PARAM.UNIT%TYPE; --考勤项目单位
  VAR_ITEM_UNITVALUE         AR_ITEM_PARAM.UNIT_VALUE%TYPE; --考勤项目最小单位值
  VAR_ITEM_MINVALUE          AR_ITEM_PARAM.MIN_VALUE%TYPE; --项目最小值
  VAR_ITEM_MAXVALUE          AR_ITEM_PARAM.MAX_VALUE%TYPE; --项目最大值
  VAR_ITEM_DEPENDITEM        AR_ITEM_PARAM.DEPEND_ITEM%TYPE; --依赖项目
  VAR_ITEM_REPLACEITEM       AR_ITEM_PARAM.REPLACE_ITEM%TYPE; --替换项目
  VAR_ITEM_CARDFLAG          AR_ITEM_PARAM.CARD_FLAG%TYPE; --是否参考打卡
  VAR_ITEM_CARDFROMFLAG      AR_ITEM_PARAM.CARD_FROM_FLAG%TYPE; --是否参考进厂卡
  VAR_ITEM_CARDFROMOFFSET    AR_ITEM_PARAM.CARD_FROM_OFFSET%TYPE; --与进厂卡差异值
  VAR_ITEM_CARDFROMRELATION  AR_ITEM_PARAM.CARD_FROM_RELATION%TYPE; --与进厂卡关系
  VAR_ITEM_CARDTOFLAG        AR_ITEM_PARAM.CARD_TO_FLAG%TYPE; --是否参考出厂卡
  VAR_ITEM_CARDTOOFFSET      AR_ITEM_PARAM.CARD_TO_OFFSET%TYPE; --与出厂卡差异值
  VAR_ITEM_CARDTORELATION    AR_ITEM_PARAM.CARD_TO_RELATION%TYPE; --与出厂卡关系
  VAR_ITEM_APPLYFLAG         AR_ITEM_PARAM.APPLY_FLAG%TYPE; --是否参考申请
  VAR_ITEM_APPLYTYPE         AR_ITEM_PARAM.APPLY_TYPE%TYPE; --参考申请类型
  VAR_ITEM_APPLYFULLDAYVALUE AR_ITEM_PARAM.APPLY_FULLDAY_VALUE%TYPE; --申请满一日数值
  VAR_ITEM_APPLYCARDPRIORITY AR_ITEM_PARAM.APPLY_CARD_PRIORITY%TYPE; --刷卡与申请优先级
 VAR_TIME       DATE := SYSDATE;

  VAR_ITEM_DATETYPE          AR_ITEM_PARAM.DATE_TYPE%TYPE; --项目有效日期类型
  VAR_INTIME                 DATE; --入厂刷卡时间
  VAR_OUTTIME                DATE; --出厂刷卡时间
  VAR_OT_DEDUCT_TIME         NUMBER:=0; --加班扣除时间
  VAR_FROMTIME_ALLOWED       DATE; --允许入厂时间
  VAR_TOTIME_ALLOWED         DATE; --允许出厂时间
  VAR_QUANTITY               NUMBER; --考勤项目数值
  VAR_SHIFTFROMTIME          DATE; --当天应工作开始时间
  VAR_SHIFTTOTIME            DATE; --当天应工作结束时间
  VAR_PERVIOUS_SHIFTFROMTIME DATE; --前日班次开始时间
  VAR_PREVIOUS_SHIFTTOTIME   DATE; --前日班次结束时间
  VAR_NEXT_SHIFTFROMTIME     DATE; --次日班次开始时间
  VAR_NEXT_SHIFTTOTIME       DATE; --次日班次结束时间
  VAR_SHIFTHOUR              NUMBER; --当天应出勤小时数
  VAR_AR_MONTH_STR           VARCHAR2(10);
  VAR_OT_INTIME                 DATE; --加班用--入厂刷卡时间
  VAR_OT_OUTTIME                DATE; --加班用--出厂刷卡时间
  VAR_OT_TEMP_INTIME            DATE; --临时
  VAR_OT_TEMP_OUTTIME            DATE; -- 临时

  VAR_OT_JJ_INTIME            DATE; -- 显示加班打卡和申请交集的时间
  VAR_OT_JJ_OUTTIME            DATE; -- 显示加班打卡和申请交集的时间
  VAR_CR_QUANTITY               NUMBER;
  VAR_OT_QUANTITY               NUMBER;
  VAR_LOG_LEVEL INT := 0 ;
  --   VAR_FINAL_ITEM_NORMAL        INT                     := 15; -- 常量，"正常出勤"的考勤项目号15
  --   VAR_FINAL_ITEM_ABSENT        INT                     := 8;  -- 常量，"旷工"的考勤项目号8
  --   VAR_FINAL_ITEM_HOLIDAY        INT                     := 30;  -- 常量，"休息"的考勤项目号30
  --   VAR_FINAL_ITEM_TARDINESS      INT                     := 1;  -- 常量，"迟到"的考勤项目号1
  --   VAR_FINAL_ITEM_TRUANCY        INT                     := 2;  -- 常量，"早退"的考勤项目号2

  VAR_FINAL_ITEM_NORMAL        INT := 141439; -- 常量，"正常出勤"的考勤项目号 16381
  VAR_FINAL_ITEM_ABSENT        INT := 141443; -- 常量，"旷工"的考勤项目号 16385
  VAR_FINAL_ITEM_HOLIDAY       INT := 141440; -- 常量，"休息"的考勤项目号 16382
  VAR_FINAL_ITEM_TARDINESS     INT := 141441; -- 常量，"迟到"的考勤项目号 16383
  VAR_FINAL_ITEM_TRUANCY       INT := 141442; -- 常量，"早退"的考勤项目号 16384
  VAR_FINAL_ITEM_LOUSHUAKA     INT := 16412; -- 常量，"漏刷卡"的考勤项目号 16412
  VAR_FINAL_ITEM_LOUSHUAKA_TWO INT := 122290; -- 常量，"漏刷卡"的考勤项目号 122290
--  VAR_FINAL_ITEM_LOUSHUAKA_IN  INT := 123576; -- 常量，"进门漏刷卡"的考勤项目号 123576
-- VAR_FINAL_ITEM_LOUSHUAKA_OUT INT := 123577; -- 常量，"出门漏刷卡"的考勤项目号 123577
  V_test_data_ssHr2                       VARCHAR2(100);
  VAR_OT_REAL_INTIME                 DATE; --加班真实打卡时间
  VAR_OT_REAL_OUTTIME                DATE; --加班真实打卡时间
  VAR_OT_DEDUCT                      NUMBER:=0; -- 加班扣除时间
  VAR_WORKSHIFTNO                    VARCHAR2(100);
  VAR_PURUJIA_QUANTITY                    INT:=1; -- 哺乳假时长(倍数)
   VAR_PURUJIA_CNT                    NUMBER:=0; -- 哺乳假计数
     VAR_DETAIL_TYPE                   VARCHAR2(30); -- 申请细项类型
  VAR_XIUJIA_FROMTIME DATE;
  VAR_XIUJIA_TOTIME DATE;
  VAR_WUXIU_FROMTIME DATE;
  VAR_WUXIU_TOTIME DATE;
  VAR_QH_QUANTITY  NUMBER ;
  VAR_DEBUG VARCHAR2(100);
  /******************************************************************************
     NAME    :    --
     PURPOSE :    -- 计算考勤明细
     NOTES:
       1.清除 AR_DETAIL 表中未锁定记录
       2.处理班次项目:基于不同的班次项目生成记录
       3.处理申请项目:基于不同的休假项目生成记录
       4.处理班次项目数据和申请项目数据的时间，保留真实的班次和休假的开始结束时间
       5.如果有迟到早退情况，添加迟到早退项目
       6.汇总 AR_DETAIL_LASTMONTH_TEMP 表中记录,写进 AR_DETAIL, 并对数值进行格式化
       7.删除 AR_DETAIL 表中数值不符合上下限的记录

     MARK：
        1.ESS验证中，加班与加班不能重叠申请
     2.ESS验证中，加班与休假不能重叠申请
     3.ESS验证中，加班申请必须符合当日班次信息

     IMPUT   :    -- IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
     OUTPUT  :    -- OUT_STR 计算完成之后的信息
     Author  :    -- system
     CreateDate : -- 2011-12-29 15:38:08
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
 --- DBMS_OUTPUT.PUT_LINE('---------IN_PERSON_ID---------: ' || IN_PERSON_ID);
  BEGIN

    /*取员工入退社日期*/
    --      SELECT DATE_STARTED, DATE_LEFT, CPNY_ID, HR_EMPLOYEE.STAT_NO
    /*如司日期为准*/
    SELECT DATE_STARTED ,
           DATE_LEFT,
           CPNY_ID,
           --HR_EMPLOYEE.STAT_NO
           --GET_AR_STATNO(PERSON_ID, CPNY_ID) STAT_NO
           GET_AR_STATNO_DAILY(PERSON_ID, CPNY_ID,IN_AR_DATE_STR) STAT_NO,
           GET_JOB_TYPE_CODE_DAILY(IN_AR_DATE_STR,PERSON_ID)
      INTO VAR_DAtest_data_ssHr2ARTED, VAR_DATELEFT, VAR_CPNY_ID, VAR_STAT_NO,VAR_EMP_TYPE_CODE
      FROM HR_EMPLOYEE
     WHERE PERSON_ID = IN_PERSON_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_STR := '员工不存在';
      RETURN;
  END;

  IF VAR_LOG_LEVEL > 0 THEN
    DBMS_OUTPUT.PUT_LINE('---------IN_PERSON_ID---------: ' || IN_PERSON_ID);
    DBMS_OUTPUT.PUT_LINE('---------VAR_CPNY_ID---------: ' || VAR_CPNY_ID);
    DBMS_OUTPUT.PUT_LINE('---------VAR_STAT_NO---------: ' || VAR_STAT_NO);
    DBMS_OUTPUT.PUT_LINE('---------VAR_DAtest_data_ssHr2ARTED---------: ' || TO_CHAR(VAR_DAtest_data_ssHr2ARTED, 'YYYY-MM-DD'));
    DBMS_OUTPUT.PUT_LINE('---------VAR_DATELEFT---------: ' || TO_CHAR(VAR_DATELEFT, 'YYYY-MM-DD'));
  END IF;

  /*判断员工是否入社*/
  IF VAR_DAtest_data_ssHr2ARTED > TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD') THEN
    OUT_STR := '员工尚未入社';
    RETURN;
  END IF;


  --验证表AR_DETAIL_CPNYID是否存在
  /*SELECT COUNT(*)
    INTO VAR_COUNT
    FROM USER_TABLES
   WHERE TABLE_NAME = 'AR_DETAIL_LASTMONTH_' || VAR_CPNY_ID ;*/

	 VAR_COUNT := 1;

  IF VAR_COUNT > 0 THEN
      VAR_COUNT:=0;
       /*判断员工是否退社*/
      IF VAR_DATELEFT < TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD') THEN
        EXECUTE IMMEDIATE ' DELETE FROM AR_DETAIL_LASTMONTH_' || VAR_CPNY_ID ||
                          ' WHERE  PERSON_ID = :PERSON_ID ' ||
                          ' AND AR_DATE_STR = :AR_DATE_STR '
          USING IN_PERSON_ID, IN_AR_DATE_STR;
        COMMIT;
        OUT_STR := '员工已退社';
        RETURN;
      END IF;

      /*如果 AR_DETAIL 表中已有当日锁定记录,则跳出计算*/
      EXECUTE IMMEDIATE 'SELECT COUNT (*) FROM AR_DETAIL_LASTMONTH_' || VAR_CPNY_ID ||
                        ' WHERE PERSON_ID = :PERSON_ID ' ||
                        ' AND AR_DATE_STR = :AR_DATE_STR ' ||
                        ' AND LOCK_YN = ''Y'' '
        INTO VAR_COUNT
        USING IN_PERSON_ID, IN_AR_DATE_STR;

      IF VAR_COUNT > 0 THEN
        OUT_STR := '当天记录已锁定';
        RETURN;
      END IF;

      /*清除 AR_DETAIL 表中未上锁记录*/
      EXECUTE IMMEDIATE 'DELETE FROM AR_DETAIL_LASTMONTH_' || VAR_CPNY_ID ||
                        ' WHERE PERSON_ID = :PERSON_ID ' ||
                        ' AND AR_DATE_STR = :AR_DATE_STR '
        USING IN_PERSON_ID, IN_AR_DATE_STR;
      COMMIT;

 END IF;
  /*取得该员工在某天的班次和数据类型，数据类型：平时，周末，法定假*/
  VAR_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID, IN_AR_DATE_STR, VAR_CPNY_ID);

  VAR_PREVIOUS_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID,
                                         TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY-MM-DD') - 1,'YYYY/MM/DD'),
                                         VAR_CPNY_ID);
  VAR_NEXT_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID,
                                     TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY-MM-DD') + 1,'YYYY/MM/DD'),
                                     VAR_CPNY_ID);
  IF VAR_LOG_LEVEL > 0 THEN
      DBMS_OUTPUT.PUT_LINE('IN_PERSON_ID ' || IN_PERSON_ID);
       DBMS_OUTPUT.PUT_LINE('IN_AR_DATE_STR ' || IN_AR_DATE_STR);
        DBMS_OUTPUT.PUT_LINE('VAR_CPNY_ID ' || VAR_CPNY_ID);
         DBMS_OUTPUT.PUT_LINE('VAR_STAT_NO ' || VAR_STAT_NO);
         END IF;


  VAR_DATETYPE     := GET_AR_DATETYPE(IN_PERSON_ID,IN_AR_DATE_STR, VAR_CPNY_ID);
  if INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') > 0 and VAR_DATETYPE ='1440'and VAR_DATETYPE <>'1442' then
           VAR_DATETYPE :='1441';
      end if;
       if INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0 and VAR_DATETYPE in ('1441','1442') then
           VAR_DATETYPE :='1440';
      end if;

  --- DBMS_OUTPUT.PUT_LINE('VAR_DATETYPE ' || VAR_DATETYPE);
 -- VAR_AR_MONTH_STR := GET_AR_MONTH(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'),VAR_CPNY_ID,VAR_STAT_NO);
 IF VAR_STAT_NO IS NOT NULL THEN ---按照员工jobtype判断区间取出考勤月 若无区间按照当前月为考勤月
  VAR_AR_MONTH_STR := GET_AR_MONTH_LGE(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'),VAR_CPNY_ID,VAR_STAT_NO);
 ELSE
  SELECT to_char(to_date(IN_AR_DATE_STR,'YYYY/MM/DD'),'YYYYMM') INTO  VAR_AR_MONTH_STR  from dual;
 END IF ;

          --   DBMS_OUTPUT.PUT_LINE('---1--- '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 * 1000 + 0.005, 2) ||  ' 秒. ');

  IF VAR_LOG_LEVEL > 0 THEN
     DBMS_OUTPUT.PUT_LINE('VAR_AR_MONTH_STR ' || VAR_AR_MONTH_STR);
     DBMS_OUTPUT.PUT_LINE('---------VAR_SHIFTNO-----------: ' || VAR_SHIFTNO);
     DBMS_OUTPUT.PUT_LINE('---------VAR_PREVIOUS_SHIFTNO-----------: ' || VAR_PREVIOUS_SHIFTNO);
     DBMS_OUTPUT.PUT_LINE('---------VAR_NEXT_SHIFTNO1-----------: ' || VAR_NEXT_SHIFTNO);
  END IF;

  BEGIN
    /*取员工所在组号,若无组信息则为'constant'*/
    SELECT GROUP_NO
      INTO VAR_GROUPNO
      FROM AR_EMP_GROUP
     WHERE PERSON_ID = IN_PERSON_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_GROUPNO := 'constant';
    WHEN OTHERS THEN
      OUT_STR := '取员工分组信息错误,请检查设置';
      RETURN;
  END;

  BEGIN
    /*取出前日班次标准开始、结束时间*/
    SELECT MIN(BEGIN_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'), 'YYYY/MM/DD HH24:mi:ss') - 1),
           MAX(END_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss') - 1)
      INTO VAR_PERVIOUS_SHIFTFROMTIME, VAR_PREVIOUS_SHIFTTOTIME
      FROM AR_SHIFT020
     WHERE SHIFT_NO = VAR_PREVIOUS_SHIFTNO;
   ---  DBMS_OUTPUT.PUT_LINE('---------VAR_SHIFTNO-----------: ' || VAR_PERVIOUS_SHIFTFROMTIME || VAR_PREVIOUS_SHIFTTOTIME );
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_PREVIOUS_SHIFTTOTIME := TO_DATE(IN_AR_DATE_STR || ' 00:00:00','YYYY/MM/DD HH24:MI:SS') - 1;
  END;

  BEGIN
    /*取出次日班次标准开始、结束时间*/
    SELECT MIN(BEGIN_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss') + 1),
           MAX(END_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss') + 1)
      INTO VAR_NEXT_SHIFTFROMTIME, VAR_NEXT_SHIFTTOTIME
      FROM AR_SHIFT020
     WHERE SHIFT_NO = VAR_NEXT_SHIFTNO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_NEXT_SHIFTFROMTIME := TO_DATE(IN_AR_DATE_STR || ' 23:59:00',
                                       'YYYY/MM/DD HH24:MI:SS') + 1;
  END;
---DBMS_OUTPUT.PUT_LINE('---2--- '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 * 1000 + 0.005, 2) ||  ' 秒. ');


  IF VAR_LOG_LEVEL > 0 THEN
    DBMS_OUTPUT.PUT_LINE('---------var_shiftno---------:' || TO_CHAR(VAR_SHIFTNO));
    DBMS_OUTPUT.PUT_LINE('---------var_groupno---------:' || TO_CHAR(VAR_GROUPNO));
    DBMS_OUTPUT.PUT_LINE('---------var_datetype---------:' || TO_CHAR(VAR_DATETYPE));
  END IF;

  /***************************************班次项目循环开始************************************/
  DECLARE
    /*针对不同的项目取出当天标准开始结束时间*/
    CURSOR CUR_AR_SHIFT IS
      SELECT MIN(BEGIN_DAY_OFFSET -- 班次可能存在多条班次信息
                 + TO_DATE(IN_AR_DATE_STR || ' ' ||
                           TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                           'YYYY/MM/DD HH24:mi:ss')) FROM_TIME,
             MAX(END_DAY_OFFSET +
                 TO_DATE(IN_AR_DATE_STR || ' ' ||
                         TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss')) TO_TIME,
             ITEM_NO
        FROM AR_SHIFT020
       WHERE SHIFT_NO = VAR_SHIFTNO
       GROUP BY ITEM_NO;

    AR_SHIFT_ROW CUR_AR_SHIFT%ROWTYPE;
  BEGIN
    OPEN CUR_AR_SHIFT;

    /*循环班次CURSOR*/
    LOOP
      FETCH CUR_AR_SHIFT
        INTO AR_SHIFT_ROW;

      EXIT WHEN CUR_AR_SHIFT%NOTFOUND;

      /*日志输出：班次对应的项目，开始结束时间*/
      IF VAR_LOG_LEVEL > 0 THEN
        DBMS_OUTPUT.PUT_LINE('=====班次项目=====' || TO_CHAR(AR_SHIFT_ROW.ITEM_NO));
        DBMS_OUTPUT.PUT_LINE('---------from_time---------');
        DBMS_OUTPUT.PUT_LINE('---------:' || TO_CHAR(AR_SHIFT_ROW.FROM_TIME,'YYYY-MM-DD HH24:MI:SS'));
        DBMS_OUTPUT.PUT_LINE('---------to_time---------');
        DBMS_OUTPUT.PUT_LINE('---------:' || TO_CHAR(AR_SHIFT_ROW.TO_TIME, 'YYYY-MM-DD HH24:MI:SS'));
      END IF;

      BEGIN
        /*取当前班次对应的考勤项目的参数*/
        -- 班次
        SELECT COUNT(*)
          INTO VAR_GROUPNO_PARAM_CNT
          FROM AR_ITEM_PARAM AIP
         WHERE AIP.ITEM_NO = AR_SHIFT_ROW.ITEM_NO
           AND AIP.GROUP_NO = VAR_GROUPNO
           AND AIP.CPNY_ID = VAR_CPNY_ID;

        SELECT AR_ITEM_PARAM.UNIT,
               UNIT_VALUE,
               MIN_VALUE,
               MAX_VALUE,
               DEPEND_ITEM,
               REPLACE_ITEM,
               CARD_FLAG,
               CARD_FROM_FLAG,
               CARD_FROM_OFFSET,
               CARD_FROM_RELATION,
               CARD_TO_FLAG,
               CARD_TO_OFFSET,
               CARD_TO_RELATION,
               APPLY_FLAG,
               APPLY_TYPE,
               APPLY_FULLDAY_VALUE,
               APPLY_CARD_PRIORITY,
               DATE_TYPE
          INTO VAR_ITEM_UNIT,
               VAR_ITEM_UNITVALUE,
               VAR_ITEM_MINVALUE,
               VAR_ITEM_MAXVALUE,
               VAR_ITEM_DEPENDITEM,
               VAR_ITEM_REPLACEITEM,
               VAR_ITEM_CARDFLAG,
               VAR_ITEM_CARDFROMFLAG,
               VAR_ITEM_CARDFROMOFFSET,
               VAR_ITEM_CARDFROMRELATION,
               VAR_ITEM_CARDTOFLAG,
               VAR_ITEM_CARDTOOFFSET,
               VAR_ITEM_CARDTORELATION,
               VAR_ITEM_APPLYFLAG,
               VAR_ITEM_APPLYTYPE,
               VAR_ITEM_APPLYFULLDAYVALUE,
               VAR_ITEM_APPLYCARDPRIORITY,
               VAR_ITEM_DATETYPE
          FROM AR_ITEM, AR_ITEM_PARAM
         WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
           AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID
           --AND AR_ITEM_PARAM.ITEM_NO = AR_SHIFT_ROW.ITEM_NO
           AND AR_ITEM.ITEM_NO = AR_SHIFT_ROW.ITEM_NO
            /*
            AND GROUP_NO = -- 如果该员工隶属动态组，并且该组对应某项目有设置，优先取动态组对应项目
                   CASE (VAR_GROUPNO_PARAM_CNT)
                      WHEN 1
                         THEN VAR_GROUPNO
                      ELSE 'constant'
                   END;
            */
           AND GROUP_NO =
               (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                  FROM AR_ITEM_PARAM AIP
                 WHERE AIP.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                   AND AIP.GROUP_NO = VAR_GROUPNO
                   AND AIP.CPNY_ID = VAR_CPNY_ID);
      EXCEPTION
        WHEN NO_DATA_FOUND -- 考勤项目没有对应的参数，退出procedure
         THEN
          OUT_STR := '考勤项目 (' || TO_CHAR(AR_SHIFT_ROW.ITEM_NO) || ') 设置错误,请检查设置';

          IF VAR_LOG_LEVEL > 0 THEN
            --DBMS_OUTPUT.PUT_LINE (OUT_STR);
            RETURN;
          END IF;
      END;

      /********************************判断是否参考打卡********************************/
      IF VAR_LOG_LEVEL > 0 THEN
        DBMS_OUTPUT.PUT_LINE('--------判断是否参考打卡---------' || VAR_ITEM_CARDFLAG);
      END IF;
      /*****-------------------参考打卡---------------------*****/
      IF VAR_ITEM_CARDFLAG = 1 THEN
        -- 根据考勤项目单位，统一将打卡的开始和结束位移时间换算成“天”的单位
        CASE VAR_ITEM_UNIT
          WHEN 'MINUTE' THEN
            BEGIN
              VAR_ITEM_CARDFROMOFFSET := VAR_ITEM_CARDFROMOFFSET / 24 / 60;
              VAR_ITEM_CARDTOOFFSET   := VAR_ITEM_CARDTOOFFSET / 24 / 60;
            END;
          WHEN 'HOUR' THEN
            BEGIN
              VAR_ITEM_CARDFROMOFFSET := VAR_ITEM_CARDFROMOFFSET / 24;
              VAR_ITEM_CARDTOOFFSET   := VAR_ITEM_CARDTOOFFSET / 24;
            END;
          WHEN 'DAY' THEN
            BEGIN
              VAR_ITEM_CARDFROMOFFSET := VAR_ITEM_CARDFROMOFFSET;
              VAR_ITEM_CARDTOOFFSET   := VAR_ITEM_CARDTOOFFSET;
            END;
          ELSE
            BEGIN
              OUT_STR := '考勤项目 (' || TO_CHAR(AR_SHIFT_ROW.ITEM_NO) || ') 单位设置错误,请检查设置';
              RETURN;
            END;
        END CASE;

        /*根据考勤项目的打卡开始时间的偏移方向，取得最终入厂的允许时间*/
        CASE VAR_ITEM_CARDFROMRELATION
          WHEN '＞' THEN
            VAR_FROMTIME_ALLOWED := AR_SHIFT_ROW.FROM_TIME + VAR_ITEM_CARDFROMOFFSET;
          WHEN '＜' THEN
            VAR_FROMTIME_ALLOWED := AR_SHIFT_ROW.FROM_TIME - VAR_ITEM_CARDFROMOFFSET;
          ELSE
            VAR_FROMTIME_ALLOWED := AR_SHIFT_ROW.FROM_TIME;
        END CASE;

        /*根据考勤项目的打卡结束时间的偏移方向，取得最终出厂的允许时间*/
        CASE VAR_ITEM_CARDTORELATION
          WHEN '＞' THEN
            VAR_TOTIME_ALLOWED := AR_SHIFT_ROW.TO_TIME + VAR_ITEM_CARDTOOFFSET;
          WHEN '＜' THEN
            VAR_TOTIME_ALLOWED := AR_SHIFT_ROW.TO_TIME - VAR_ITEM_CARDTOOFFSET;
          ELSE
            VAR_TOTIME_ALLOWED := AR_SHIFT_ROW.TO_TIME;
        END CASE;

        /*判断是否参考入厂打卡数据*/
        IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('--------判断是否参考入厂打卡---------' || VAR_ITEM_CARDFROMFLAG);
        END IF;
        /*参考入厂打卡数据*/
        IF VAR_ITEM_CARDFROMFLAG = 1 THEN
          BEGIN


     /*      DBMS_OUTPUT.PUT_LINE('VAR_FROMTIME_ALLOWED'|| to_char(VAR_FROMTIME_ALLOWED, 'YYYY-MM-DD HH24:MI:SS'));
           DBMS_OUTPUT.PUT_LINE('VAR_PREVIOUS_SHIFTTOTIME'|| to_char(VAR_PREVIOUS_SHIFTTOTIME, 'YYYY-MM-DD HH24:MI:SS'));
            DBMS_OUTPUT.PUT_LINE('VAR_FROMTIME_ALLOWED'|| to_char(VAR_FROMTIME_ALLOWED, 'YYYY-MM-DD HH24:MI:SS'));
             DBMS_OUTPUT.PUT_LINE('VAR_PERVIOUS_SHIFTFROMTIME'|| to_char(VAR_PERVIOUS_SHIFTFROMTIME, 'YYYY-MM-DD HH24:MI:SS'));
     DBMS_OUTPUT.PUT_LINE('SELECT R_TIME FROM (SELECT A.R_TIME ' ||
                              ' FROM AR_MAC_RECORDS_' || VAR_CPNY_ID ||
                              ' A WHERE A.PERSON_ID = :PERSON_ID ' ||
                              ' AND A.ACTIVITY = 1 ' ||
                              ' AND A.DOOR_TYPE = ''IN'' ' ||
                              ' AND A.R_TIME <= :VAR_FROMTIME_ALLOWED ' ||
                             -- 如果前日下班时间大于等于当日上班时间
                              ' AND A.R_TIME >= CASE WHEN (:VAR_PREVIOUS_SHIFTTOTIME >= :VAR_FROMTIME_ALLOWED) ' ||
                              ' THEN :VAR_PERVIOUS_SHIFTFROMTIME ELSE :VAR_PREVIOUS_SHIFTTOTIME END ' ||
                              ' ORDER BY A.R_TIME DESC) WHERE ROWNUM = 1');

        */

            /*取前日标准下班时间之后，当日标准上班时间之前的最后一次入厂卡*/
            EXECUTE IMMEDIATE 'SELECT R_TIME FROM (SELECT A.R_TIME ' ||
                              ' FROM AR_MAC_RECORDS_' || VAR_CPNY_ID ||
                              ' A WHERE A.PERSON_ID = :PERSON_ID ' ||
                              ' AND A.ACTIVITY = 1 ' ||
                              ' AND A.DOOR_TYPE = ''IN'' ' ||
                              ' AND A.R_TIME <= :VAR_FROMTIME_ALLOWED ' ||
                             -- 如果前日下班时间大于等于当日上班时间  取当天上班前3小时的in卡
                              ' AND A.R_TIME >= CASE WHEN (:VAR_PREVIOUS_SHIFTTOTIME >= :VAR_FROMTIME_ALLOWED) ' ||
                              ' THEN :VAR_PERVIOUS_SHIFTFROMTIME ELSE :VAR_FROMTIME_ALLOWED - 1/8 END ' ||
                              ' ORDER BY A.R_TIME DESC) WHERE ROWNUM = 1'
              INTO VAR_INTIME
              USING IN_PERSON_ID, VAR_FROMTIME_ALLOWED, VAR_PREVIOUS_SHIFTTOTIME, VAR_FROMTIME_ALLOWED, VAR_PERVIOUS_SHIFTFROMTIME, VAR_FROMTIME_ALLOWED;
             /*SELECT R_TIME
              INTO VAR_INTIME
              FROM (SELECT A.R_TIME
              FROM AR_MAC_RECORDS A
             WHERE A.PERSON_ID = IN_PERSON_ID
               AND A.activity = 1
               AND A.DOOR_TYPE = 'IN'
               AND A.R_TIME <= VAR_FROMTIME_ALLOWED
               AND A.R_TIME >= CASE WHEN (VAR_PREVIOUS_SHIFTTOTIME >= VAR_FROMTIME_ALLOWED) -- 如果前日下班时间大于等于当日上班时间
                                THEN VAR_PERVIOUS_SHIFTFROMTIME
                    ELSE VAR_PREVIOUS_SHIFTTOTIME
                    END
               ORDER BY A.R_TIME DESC)
             WHERE ROWNUM = 1;*/
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              VAR_INTIME := TO_DATE(NULL);
          END;

          /*如果进门时间没有取到，取标准上班时间之后，标准下班时间之前的第一次入厂卡*/
          IF VAR_INTIME IS NULL THEN
            BEGIN
          /*    DBMS_OUTPUT.PUT_LINE('VAR_FROMTIME_ALLOWED'|| to_char(VAR_FROMTIME_ALLOWED, 'YYYY-MM-DD HH24:MI:SS'));
              DBMS_OUTPUT.PUT_LINE('AR_SHIFT_ROW.TO_TIME'|| to_char(AR_SHIFT_ROW.TO_TIME, 'YYYY-MM-DD HH24:MI:SS'));
           */

              EXECUTE IMMEDIATE 'SELECT R_TIME FROM (SELECT A.R_TIME FROM AR_MAC_RECORDS_' ||
                                VAR_CPNY_ID || ' A ' ||
                                ' WHERE A.Person_Id = :PERSON_ID AND A.ACTIVITY = 1 ' ||
                                '   AND A.DOOR_TYPE = ''IN'' ' ||
                                '   AND A.R_TIME > :VAR_FROMTIME_ALLOWED ' ||
                                '   AND A.R_TIME < :TO_TIME ORDER BY R_TIME) WHERE ROWNUM = 1 '
                INTO VAR_INTIME
                USING IN_PERSON_ID, VAR_FROMTIME_ALLOWED, AR_SHIFT_ROW.TO_TIME;
              /*SELECT R_TIME
                INTO VAR_INTIME
                FROM (SELECT A.R_TIME
                   FROM AR_MAC_RECORDS A
                  WHERE A.Person_Id = IN_PERSON_ID
                      AND A.ACTIVITY = 1
                      AND A.DOOR_TYPE = 'IN'
                      AND A.R_TIME > VAR_FROMTIME_ALLOWED
                      AND A.R_TIME < AR_SHIFT_ROW.TO_TIME
                      ORDER BY R_TIME)
               WHERE ROWNUM = 1;*/
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_INTIME := TO_DATE(NULL);
            END;
          END IF;
          VAR_OT_INTIME:= VAR_INTIME; --取出当天打卡数据（ 加班计算参数）
        /*不参考入厂打卡数据*/
        ELSE
          /*如果不参考入厂卡,则取班次开始时间为入厂时间*/
          VAR_INTIME := AR_SHIFT_ROW.FROM_TIME;
        END IF;

        IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('入厂时间: ' || TO_CHAR(VAR_INTIME, 'YYYY-MM-DD HH24:MI:SS'));
        END IF;

        /*参考出厂打卡数据*/
        IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('--------判断是否参考出厂打卡---------' || VAR_ITEM_CARDTOFLAG);
        END IF;
        IF VAR_ITEM_CARDTOFLAG = 1 THEN
          /*取标准下班时间之后，次日上班时间之前的最后一个出厂卡*/
         BEGIN
         /*        DBMS_OUTPUT.PUT_LINE(' SELECT R_TIME FROM (SELECT A.R_TIME FROM AR_MAC_RECORDS_' ||
                              VAR_CPNY_ID || ' A ' ||
                              ' WHERE A.PERSON_ID = :PERSON_ID AND A.ACTIVITY = 1 ' ||
                              ' AND A.DOOR_TYPE = ''OUT'' ' ||
                              ' AND A.R_TIME >= :VAR_TOTIME_ALLOWED ' ||
                             -- 如果当日下班时间大于等于次日下班时间
                              ' AND A.R_TIME < CASE WHEN (:VAR_TOTIME_ALLOWED >= :VAR_NEXT_SHIFTFROMTIME) ' ||
                              ' THEN :VAR_NEXT_SHIFTTOTIME ELSE :VAR_NEXT_SHIFTFROMTIME END ORDER BY R_TIME DESC) ' ||
                              ' WHERE ROWNUM = 1 ');
           DBMS_OUTPUT.PUT_LINE( IN_PERSON_ID);
            DBMS_OUTPUT.PUT_LINE( to_char(VAR_TOTIME_ALLOWED, 'YYYY-MM-DD HH24:MI:SS'));
           DBMS_OUTPUT.PUT_LINE( to_char(VAR_NEXT_SHIFTFROMTIME, 'YYYY-MM-DD HH24:MI:SS'));
            DBMS_OUTPUT.PUT_LINE( to_char(VAR_NEXT_SHIFTTOTIME, 'YYYY-MM-DD HH24:MI:SS'));
       */

           EXECUTE IMMEDIATE ' SELECT R_TIME FROM (SELECT A.R_TIME FROM AR_MAC_RECORDS_' ||
                              VAR_CPNY_ID || ' A ' ||
                              ' WHERE A.PERSON_ID = :PERSON_ID AND A.ACTIVITY = 1 ' ||
                              ' AND A.DOOR_TYPE = ''OUT'' ' ||
                              ' AND A.R_TIME >= :VAR_TOTIME_ALLOWED ' ||
                             -- 如果当日下班时间大于等于次日下班时间
                              ' AND A.R_TIME < CASE WHEN (:VAR_TOTIME_ALLOWED >= :VAR_NEXT_SHIFTFROMTIME     ) ' ||
                              ' THEN :VAR_NEXT_SHIFTTOTIME ELSE :VAR_NEXT_SHIFTFROMTIME  - 1/8  END ORDER BY R_TIME DESC) ' ||
                              ' WHERE ROWNUM = 1 '
              INTO VAR_OUTTIME
              USING IN_PERSON_ID, VAR_TOTIME_ALLOWED, VAR_TOTIME_ALLOWED, VAR_NEXT_SHIFTFROMTIME, VAR_NEXT_SHIFTTOTIME, VAR_NEXT_SHIFTFROMTIME;
              /*SELECT R_TIME
                INTO VAR_OUTTIME
                FROM (SELECT A.R_TIME
                        FROM AR_MAC_RECORDS A
                       WHERE A.PERSON_ID = IN_PERSON_ID
                         AND A.ACTIVITY = 1
                         AND A.DOOR_TYPE = 'OUT'
                         AND A.R_TIME >= VAR_TOTIME_ALLOWED
                         AND A.R_TIME < CASE
                               WHEN (VAR_TOTIME_ALLOWED >= VAR_NEXT_SHIFTFROMTIME) -- 如果当日下班时间大于等于次日下班时间
                                THEN
                                VAR_NEXT_SHIFTTOTIME
                               ELSE
                                VAR_NEXT_SHIFTFROMTIME
                             END
                       ORDER BY R_TIME DESC)
               WHERE ROWNUM = 1;*/
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              VAR_OUTTIME := TO_DATE(NULL);
          END;
          VAR_OT_OUTTIME :=VAR_OUTTIME;--取出当天打卡数据（ 加班计算参数）

          IF VAR_LOG_LEVEL > 0 THEN
            DBMS_OUTPUT.PUT_LINE('---标准出厂时间---: ' || TO_CHAR(VAR_TOTIME_ALLOWED, 'YYYY-MM-DD HH24:MI:SS'));
            DBMS_OUTPUT.PUT_LINE('---次日进厂时间---: ' || TO_CHAR(VAR_NEXT_SHIFTFROMTIME, 'YYYY-MM-DD HH24:MI:SS'));
          END IF;
          /*如果出门时间没有取到，取标准上班时间之后，标准下班时间之前的最后一个出厂卡*/
          IF VAR_OUTTIME IS NULL THEN
            BEGIN
              EXECUTE IMMEDIATE ' SELECT R_TIME FROM (SELECT A.R_TIME FROM AR_MAC_RECORDS_' ||
                                VAR_CPNY_ID || ' A ' ||
                                ' WHERE A.PERSON_ID = :PERSON_ID AND A.ACTIVITY = 1 ' ||
                                ' AND A.DOOR_TYPE = ''OUT'' ' ||
                                ' AND A.R_TIME > :VAR_FROMTIME_ALLOWED AND A.R_TIME < :VAR_TOTIME_ALLOWED ' ||
                                ' ORDER BY R_TIME DESC) WHERE ROWNUM = 1 '
                INTO VAR_OUTTIME
                USING IN_PERSON_ID, VAR_FROMTIME_ALLOWED, VAR_TOTIME_ALLOWED;
                /*SELECT R_TIME
                    INTO VAR_OUTTIME
                    FROM (SELECT A.R_TIME
                         FROM AR_MAC_RECORDS A
                     WHERE A.PERSON_ID = IN_PERSON_ID
                             AND A.ACTIVITY = 1
                             AND A.DOOR_TYPE = 'OUT'
                             AND A.R_TIME > VAR_FROMTIME_ALLOWED
                             AND A.R_TIME < VAR_TOTIME_ALLOWED
                          ORDER BY R_TIME DESC)
                   WHERE ROWNUM = 1;*/
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_OUTTIME := TO_DATE(NULL);
            END;
          END IF;
          VAR_OT_OUTTIME :=VAR_OUTTIME;--取出当天打卡数据（ 加班计算参数）
          /*不参考出厂打卡数据*/
        ELSE
          /*如果不参考出厂卡,则取班次结束时间为出厂时间*/
          VAR_OUTTIME := AR_SHIFT_ROW.TO_TIME;
        END IF;

        IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('---------出厂时间---------' || TO_CHAR(VAR_OUTTIME, 'YYYY-MM-DD HH24:MI:SS'));
        END IF;
      /*****-------------------不参考打卡---------------------*****/
      ELSE
        /*如果不参考打卡,则取班次始末时间为入出厂时间*/
        VAR_INTIME  := AR_SHIFT_ROW.FROM_TIME;
        VAR_OUTTIME := AR_SHIFT_ROW.TO_TIME;
      END IF;
      /*******************************判断是否参考打卡结束*************************************/
     IF VAR_LOG_LEVEL > 0 THEN
      DBMS_OUTPUT.PUT_LINE('---------最终获取到的入厂时间-----VAR_INTIME----' || TO_CHAR(VAR_INTIME, 'YYYY-MM-DD HH24:MI:SS'));
      DBMS_OUTPUT.PUT_LINE('---------最终获取到的出厂时间-----VAR_OUTTIME----' || TO_CHAR(VAR_OUTTIME, 'YYYY-MM-DD HH24:MI:SS'));
     END IF;
      /*当前项目记录置于临时表中*/
      INSERT INTO AR_DETAIL_LASTMONTH_TEMP
        (NO,
         PERSON_ID,
         ITEM_NO,
         FROM_TIME,
         TO_TIME,
         SHIFT_NO,
         AR_DATE_STR,
         AR_MONTH_STR,
         QUANTITY,
         LOCK_YN,
         DATE_TYPE,
         CREATE_DATE,
         UNIT,
         ITEM_TYPE)
      VALUES
        (AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
         IN_PERSON_ID,
         AR_SHIFT_ROW.ITEM_NO,
         VAR_INTIME,
         VAR_OUTTIME,
         VAR_SHIFTNO,
         IN_AR_DATE_STR,
         VAR_AR_MONTH_STR,
         0,
         'N',
         VAR_DATETYPE,
         SYSDATE,
         VAR_ITEM_UNIT,
         3);

    END LOOP;
          -----   DBMS_OUTPUT.PUT_LINE('---3--- '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 * 1000 + 0.005, 2) ||  ' 秒. ');

    CLOSE CUR_AR_SHIFT;
  END;

  /***************************************班次项目循环结束************************************/

  /***************************************申请项目循环开始************************************/
  BEGIN
    /*取出当天标准上下班时间以及应工作时间*/
    /*SELECT MIN(BEGIN_DAY_OFFSET -- 对于“常白班”等班次可能存在多条班次信息
               + TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss')),
           MAX(END_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss')),
           SUM(((END_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss'))
               -
               (BEGIN_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss'))) * 24)
      INTO VAR_SHIFTFROMTIME, VAR_SHIFTTOTIME, VAR_SHIFTHOUR
      FROM AR_SHIFT020
     WHERE SHIFT_NO = VAR_SHIFTNO
          --AND ITEM_NO = DECODE(VAR_DATETYPE,1440,VAR_FINAL_ITEM_NORMAL,ITEM_NO)
       AND ITEM_NO IN
           (SELECT T.ITEM_NO FROM AR_ITEM T WHERE T.ITEM_GROUP_CODE = '1432');*/
    --2013-12-09----lufeng update--------------------------------------------------------
    SELECT MIN(BEGIN_DAY_OFFSET -- 对于“常白班”等班次可能存在多条班次信息
           + TO_DATE(IN_AR_DATE_STR || ' ' ||
                     TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                     'YYYY/MM/DD HH24:mi:ss')),
       MAX(END_DAY_OFFSET +
           TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                   'YYYY/MM/DD HH24:mi:ss')),
       (SUM(((END_DAY_OFFSET +
           TO_DATE(IN_AR_DATE_STR || ' ' ||
                     TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                     'YYYY/MM/DD HH24:mi:ss')) -
           (BEGIN_DAY_OFFSET +
           TO_DATE(IN_AR_DATE_STR || ' ' ||
                     TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                     'YYYY/MM/DD HH24:mi:ss')) ) * 24) - MAX(A1.DEDUCT_TIME))
    INTO VAR_SHIFTFROMTIME, VAR_SHIFTTOTIME, VAR_SHIFTHOUR
    FROM AR_SHIFT020 A2, AR_SHIFT010 A1
   WHERE A2.SHIFT_NO = A1.SHIFT_NO
     AND A2.SHIFT_NO = VAR_SHIFTNO
     --AND ITEM_NO = DECODE(VAR_DATETYPE,1440,VAR_FINAL_ITEM_NORMAL,ITEM_NO)
     AND ITEM_NO IN
         (SELECT T.ITEM_NO FROM AR_ITEM T WHERE T.ITEM_GROUP_CODE = '1432');
    -- 对于数据类型为"平时"，需要加上考勤项目为"正常出勤"的条件,班次有可能对应其他的考勤项目，
    --  例如：有默认加班时，会对应考勤项目"平时加班"，计算应工作时间不应该包含这部分时间
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      /*如果取不出当天应工作时间(休息的班次),则取一整天做为始末时间, 取0作为当日应出勤小时*/
      VAR_SHIFTFROMTIME := TO_DATE(IN_AR_DATE_STR || ' 00:00:00', 'YYYY/MM/DD HH24:MI:SS');
      VAR_SHIFTTOTIME   := VAR_SHIFTFROMTIME + 1;
      VAR_SHIFTHOUR     := 0;
  END;
----DBMS_OUTPUT.PUT_LINE('---4--- '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 * 1000 + 0.005, 2) ||  ' 秒. ');

  /*如果应工作时间段始末相等,则取一整天做为始末时间*/
  IF VAR_SHIFTFROMTIME = VAR_SHIFTTOTIME THEN
    VAR_SHIFTFROMTIME := TO_DATE(IN_AR_DATE_STR || ' 00:00:00', 'YYYY/MM/DD HH24:MI:SS');
    VAR_SHIFTTOTIME   := VAR_SHIFTFROMTIME + 1;
  END IF;

  IF VAR_LOG_LEVEL > 0 THEN
    DBMS_OUTPUT.PUT_LINE('------班次应工作开始时间------: ' || TO_CHAR(VAR_SHIFTFROMTIME,'YYYY-MM-DD HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('------班次应工作结束时间------: ' || TO_CHAR(VAR_SHIFTTOTIME, 'YYYY-MM-DD HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('------班次应工作小时数------: ' || TO_CHAR(VAR_SHIFTHOUR));
    DBMS_OUTPUT.PUT_LINE('------申请项目循环---开始------');
  END IF;

  /*申请项目条件:1.申请标志, 2.活跃性, 3.组号(有组号时取组号项,无组号时取constant项)*/

  /*取得所有的考勤项目以及项目对应的申请类型，条件："有效日期类型"包含员工当天对应的数据类型*/
  DECLARE
    CURSOR CUR_AR_APPLY IS
      /*SELECT AR_ITEM_PARAM.ITEM_NO AS ITEM_NO,AR_ITEM_PARAM.APPLY_TYPE
        FROM AR_ITEM_PARAM
       WHERE AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID
         AND AR_ITEM_PARAM.APPLY_FLAG = 1 -- 参考申请标志为"是"
         AND AR_ITEM_PARAM.ACTIVITY = 1
         AND INSTR(AR_ITEM_PARAM.DATE_TYPE, VAR_DATETYPE) <> 0 -- 该考勤项目的有效日期类型里是否包含员工当天的数据类型
         AND AR_ITEM_PARAM.GROUP_NO =
             (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                FROM AR_ITEM_PARAM AIP
               WHERE AIP.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                 AND AIP.GROUP_NO = VAR_GROUPNO
                 AND AIP.CPNY_ID = VAR_CPNY_ID);*/
      --------测试时用---------
      SELECT AR_ITEM_PARAM.ITEM_NO AS ITEM_NO,
             ITEM.CONTENT ITEM_NAME,
             AR_ITEM_PARAM.APPLY_TYPE,
             APP.CONTENT APPLY_TYPE_NAME
        FROM AR_ITEM_PARAM,SY_GLOBAL_NAME ITEM,SY_GLOBAL_NAME APP
       WHERE AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID
         AND AR_ITEM_PARAM.APPLY_FLAG = 1 -- 参考申请标志为"是"
         AND AR_ITEM_PARAM.ACTIVITY = 1
         AND AR_ITEM_PARAM.ITEM_NO = ITEM.NO(+)
         AND ITEM.LANGUAGE(+) = 'zh'
         AND AR_ITEM_PARAM.APPLY_TYPE = APP.NO(+)
         AND APP.LANGUAGE(+) = 'zh'
         AND INSTR(AR_ITEM_PARAM.DATE_TYPE, VAR_DATETYPE) <> 0 -- 该考勤项目的有效日期类型里是否包含员工当天的数据类型
         AND AR_ITEM_PARAM.GROUP_NO =
             (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                FROM AR_ITEM_PARAM AIP
               WHERE AIP.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                 AND AIP.GROUP_NO = VAR_GROUPNO
                 AND AIP.CPNY_ID = VAR_CPNY_ID);
                 /****
                       CASE (SELECT COUNT (*)
                               FROM AR_ITEM_PARAM AIP
                              WHERE AIP.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                                AND AIP.GROUP_NO = VAR_GROUPNO
                                AND AIP.CPNY_ID = VAR_CPNY_ID)
                          WHEN 1
                             THEN VAR_GROUPNO
                          ELSE 'constant'
                       END;
                 ****/
    AR_APPLY_ROW CUR_AR_APPLY%ROWTYPE;

  BEGIN
    OPEN CUR_AR_APPLY;
    LOOP
      FETCH CUR_AR_APPLY
        INTO AR_APPLY_ROW;
      EXIT WHEN CUR_AR_APPLY%NOTFOUND;
      BEGIN
        /*取项目参数*/
        -- 班次
        SELECT COUNT(*)
          INTO VAR_GROUPNO_PARAM_CNT
          FROM AR_ITEM_PARAM AIP
         WHERE AIP.ITEM_NO = AR_APPLY_ROW.ITEM_NO
           AND AIP.GROUP_NO = VAR_GROUPNO
           AND AIP.CPNY_ID = VAR_CPNY_ID;

        SELECT AR_ITEM_PARAM.UNIT,
               UNIT_VALUE,
               MIN_VALUE,
               MAX_VALUE,
               DEPEND_ITEM,
               REPLACE_ITEM,
               CARD_FLAG,
               CARD_FROM_FLAG,
               CARD_FROM_OFFSET,
               CARD_FROM_RELATION,
               CARD_TO_FLAG,
               CARD_TO_OFFSET,
               CARD_TO_RELATION,
               APPLY_FLAG,
               APPLY_TYPE,
               APPLY_FULLDAY_VALUE,
               APPLY_CARD_PRIORITY,
               DATE_TYPE
          INTO VAR_ITEM_UNIT,
               VAR_ITEM_UNITVALUE,
               VAR_ITEM_MINVALUE,
               VAR_ITEM_MAXVALUE,
               VAR_ITEM_DEPENDITEM,
               VAR_ITEM_REPLACEITEM,
               VAR_ITEM_CARDFLAG,
               VAR_ITEM_CARDFROMFLAG,
               VAR_ITEM_CARDFROMOFFSET,
               VAR_ITEM_CARDFROMRELATION,
               VAR_ITEM_CARDTOFLAG,
               VAR_ITEM_CARDTOOFFSET,
               VAR_ITEM_CARDTORELATION,
               VAR_ITEM_APPLYFLAG,
               VAR_ITEM_APPLYTYPE,
               VAR_ITEM_APPLYFULLDAYVALUE,
               VAR_ITEM_APPLYCARDPRIORITY,
               VAR_ITEM_DATETYPE
          FROM AR_ITEM, AR_ITEM_PARAM
         WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
           AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID
           AND AR_ITEM.ITEM_NO = AR_APPLY_ROW.ITEM_NO
           /*AND GROUP_NO =
                     CASE (VAR_GROUPNO_PARAM_CNT)
                        WHEN 1
                           THEN VAR_GROUPNO
                        ELSE 'constant'
                     END;*/
           AND GROUP_NO =
               (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                  FROM AR_ITEM_PARAM AIP
                 WHERE AIP.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                   AND AIP.GROUP_NO = VAR_GROUPNO
                   AND AIP.CPNY_ID = VAR_CPNY_ID);
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          OUT_STR := '考勤项目 (' || TO_CHAR(AR_APPLY_ROW.ITEM_NO) ||') 设置错误,请检查设置';

          RETURN;
      END;
----DBMS_OUTPUT.PUT_LINE('---6--- '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 * 1000 + 0.005, 2) ||  ' 秒. ');

      /*IF VAR_LOG_LEVEL > 0 THEN
        DBMS_OUTPUT.PUT_LINE('---班次--VAR_SHIFTFROMTIME' ||TO_CHAR(VAR_SHIFTFROMTIME,'yyyy-mm-dd hh24:mi:ss'));
        DBMS_OUTPUT.PUT_LINE('---班次--VAR_SHIFTTOTIME_bbb' ||TO_CHAR(VAR_SHIFTTOTIME,'yyyy-mm-dd hh24:mi:ss'));
        DBMS_OUTPUT.PUT_LINE('---申请项目-----' ||AR_APPLY_ROW.ITEM_NO||'------'||AR_APPLY_ROW.ITEM_NAME);
        DBMS_OUTPUT.PUT_LINE('---申请类型-----' ||AR_APPLY_ROW.APPLY_TYPE||'------'||AR_APPLY_ROW.APPLY_TYPE_NAME);
      END IF;*/

      /*循环 AR_APPLY_RESULT 表中记录*/
      if VAR_CPNY_ID ='LGECH' then

      DECLARE
        CURSOR CUR_ES_CH_APPLY IS

   SELECT
      MAX(RE.APPLY_DATE) APPLY_DATE,
      MAX(RE.FROM_TIME) FROM_TIME,
      MAX(RE.TO_TIME) TO_TIME,
      MAX(RE.APPLY_DEDUCT) APPLY_DEDUCT,
      MAX(RE.APPLY_TYPE) APPLY_TYPE,
      MAX(RE.TEMP_QUANTITY) TEMP_QUANTITY,
      MAX(RE.DETAIL_TYPE)  DETAIL_TYPE
     FROM (
        SELECT APP.APPLY_DATE,
               nvl(APP.FROM_TIME,VAR_INTIME) FROM_TIME,  --如果申请时间为空 插入实际刷卡时间
               nvl(APP.TO_TIME,VAR_OUTTIME) TO_TIME,  --如果申请时间为空 插入实际刷卡时间
               nvl(APP.APPLY_DEDUCT, 0) APPLY_DEDUCT,
               APP.APPLY_TYPE,
               nvl(APP.QUANTITY,0) TEMP_QUANTITY,
              ( CASE
               WHEN APP.APPLY_TYPE = '16415' THEN  nvl(APP.Detail_Type ,218111)
               ELSE APP.Detail_Type END )  Detail_Type

          FROM AR_APPLY_RESULT_LASTMONTH APP, AR_ITEM AI, AR_ITEM_PARAM AIP
         WHERE APP.APPLY_TYPE = AIP.APPLY_TYPE
           AND AIP.ITEM_NO = AI.ITEM_NO
           AND APP.PERSON_ID = IN_PERSON_ID
           AND AIP.CPNY_ID = VAR_CPNY_ID
           AND AIP.APPLY_TYPE = AR_APPLY_ROW.APPLY_TYPE
           AND AIP.ITEM_NO = AR_APPLY_ROW.ITEM_NO
           AND APP.Activity = 1
           AND (
               (  AI.ITEM_GROUP_CODE = '1433' and  APP.APPLY_DATE = TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'))
                 OR
               (  AI.ITEM_GROUP_CODE <> '1433' and    TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD') BETWEEN  APP.FROM_TIME  AND   APP.TO_TIME )
                 OR
                (  AI.ITEM_GROUP_CODE <> '1433' and   TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')=  TO_DATE( to_char(APP.FROM_TIME,'YYYY/MM/DD'),'YYYY/MM/DD') )
                OR
                 ( AI.ITEM_GROUP_CODE <> '1433' and ( ( APP.FROM_TIME between   VAR_SHIFTFROMTIME
                                                       and VAR_SHIFTTOTIME )
                                                       or
                                                        ( APP.TO_TIME  between  VAR_SHIFTFROMTIME
                                                       and VAR_SHIFTTOTIME
                                                       ) )
                  )

                )
           AND  AIP.GROUP_NO =
               (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                  FROM AR_ITEM_PARAM AP
                 WHERE AP.ITEM_NO =  AR_APPLY_ROW.ITEM_NO
                   AND AP.GROUP_NO = VAR_GROUPNO
                   AND AP.CPNY_ID =  VAR_CPNY_ID )
          union all
           SELECT APR.APPLY_DATE,
               nvl(APR.FROM_TIME,VAR_INTIME) FROM_TIME,  --如果申请时间为空 插入实际刷卡时间
               nvl(APR.TO_TIME,VAR_OUTTIME) TO_TIME,  --如果申请时间为空 插入实际刷卡时间
               nvl(APR.APPLY_DEDUCT, 0) APPLY_DEDUCT,
               APR.APPLY_TYPE,
               nvl(APR.QUANTITY,0) TEMP_QUANTITY,
              ( CASE
               WHEN APR.APPLY_TYPE = '16415' THEN  nvl(APR.Detail_Type ,218111)
               ELSE APR.Detail_Type END )  Detail_Type

          FROM AR_APPLY_RESULT APR, AR_ITEM AI2, AR_ITEM_PARAM AIP2
         WHERE APR.APPLY_TYPE = AIP2.APPLY_TYPE
           AND AIP2.ITEM_NO = AI2.ITEM_NO
           AND APR.PERSON_ID = IN_PERSON_ID
           AND AIP2.CPNY_ID = VAR_CPNY_ID
           AND AIP2.APPLY_TYPE = AR_APPLY_ROW.APPLY_TYPE
           AND AIP2.ITEM_NO = AR_APPLY_ROW.ITEM_NO
           AND APR.Activity = 1
           AND (
                 (  AI2.ITEM_GROUP_CODE = '1433' and    APR.APPLY_DATE = TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'))
                 OR
                 (  AI2.ITEM_GROUP_CODE <> '1433' and  TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD') BETWEEN  APR.FROM_TIME  AND   APR.TO_TIME )
                 OR
                 (  AI2.ITEM_GROUP_CODE <> '1433' and  TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')=  TO_DATE( to_char(APR.FROM_TIME,'YYYY/MM/DD'),'YYYY/MM/DD') )
                    OR
                 ( AI2.ITEM_GROUP_CODE <> '1433' and ( ( APR.FROM_TIME between   VAR_SHIFTFROMTIME
                                                       and VAR_SHIFTTOTIME )
                                                       or
                                                        ( APR.TO_TIME  between  VAR_SHIFTFROMTIME
                                                       and VAR_SHIFTTOTIME
                                                       ) )
                  )

            )
           AND  AIP2.GROUP_NO =
               (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                  FROM AR_ITEM_PARAM AP
                 WHERE AP.ITEM_NO =  AR_APPLY_ROW.ITEM_NO
                   AND AP.GROUP_NO = VAR_GROUPNO
                   AND AP.CPNY_ID =  VAR_CPNY_ID )
               )  RE  GROUP BY  RE.APPLY_TYPE  ;

        ES_CH_APPLY_ROW CUR_ES_CH_APPLY%ROWTYPE;


        BEGIN
        OPEN CUR_ES_CH_APPLY;
        /***********************************循环适用于当天的考勤申请数据******************************/
        LOOP
          FETCH CUR_ES_CH_APPLY
            INTO ES_CH_APPLY_ROW;

          EXIT WHEN CUR_ES_CH_APPLY%NOTFOUND;

          IF VAR_LOG_LEVEL > 0 THEN
            DBMS_OUTPUT.PUT_LINE('=====申请项目=====' || TO_CHAR(AR_APPLY_ROW.ITEM_NO));
          END IF;

          /* 直接取申请始末时间作为进出门时间 */
          VAR_INTIME  := ES_CH_APPLY_ROW.FROM_TIME;
          VAR_OUTTIME := ES_CH_APPLY_ROW.TO_TIME;
          VAR_OT_DEDUCT_TIME := ES_CH_APPLY_ROW.APPLY_DEDUCT;
          IF VAR_LOG_LEVEL > 0 THEN
            DBMS_OUTPUT.PUT_LINE('-----申请项目---开始时间-----' || TO_CHAR(VAR_INTIME, 'YYYY-MM-DD HH24:MI:SS'));
            DBMS_OUTPUT.PUT_LINE('-----申请项目---结束时间-----' || TO_CHAR(VAR_OUTTIME, 'YYYY-MM-DD HH24:MI:SS'));
            DBMS_OUTPUT.PUT_LINE('-----申请项目---扣除时间-----' || VAR_OT_DEDUCT_TIME);
          END IF;

          /*申请日期为空(休假申请).-----休假申请:取申请的时间与班次时间的交集; 加班申请:取申请的进出门时间*/
          IF ES_CH_APPLY_ROW.APPLY_DATE IS NULL THEN
            IF VAR_INTIME < VAR_SHIFTFROMTIME THEN
              VAR_INTIME := VAR_SHIFTFROMTIME;
            END IF;

            IF VAR_OUTTIME > VAR_SHIFTTOTIME THEN
              VAR_OUTTIME := VAR_SHIFTTOTIME;
            END IF;
          END IF;
         IF  VAR_CPNY_ID  in ( 'LGECH','LGETR','LGEHN','LGEHZ','LGEQA','LGEKS') AND ES_CH_APPLY_ROW.APPLY_TYPE = '16415'  THEN
                /*
                     218111           早晚总共不超过1小时
                     218109           早晚总共不超过2小时
                     218110           早晚总共不超过3小时
                 */
             -----   ( 'LGECH','LGETR','LGEHN','LGEHZ','LGEQA','LGEKS')
             ---     法人  哺乳假 每天1小时
                  VAR_INTIME:=to_date(IN_AR_DATE_STR,'YYYY-MM-DD');
                  VAR_OUTTIME:=to_date(IN_AR_DATE_STR,'YYYY-MM-DD');
               --   ES_CH_APPLY_ROW.APPLY_DEDUCT:=ES_CH_APPLY_ROW.Detail_Type ;  --//哺乳假类型放入deduct


         END IF;



          IF VAR_LOG_LEVEL > 0 THEN
            DBMS_OUTPUT.PUT_LINE('--申请项目开始时间交集--' ||TO_CHAR(VAR_INTIME,'YYYY-MM-DD HH24:MI:SS'));
            DBMS_OUTPUT.PUT_LINE('--申请项目结束时间交集--' ||TO_CHAR(VAR_OUTTIME,'YYYY-MM-DD HH24:MI:SS'));
          END IF;

          /*当前项目记录置于临时表中*/
          INSERT INTO AR_DETAIL_LASTMONTH_TEMP
            (NO,
             PERSON_ID,
             ITEM_NO,
             FROM_TIME,
             TO_TIME,
             SHIFT_NO,
             AR_DATE_STR,
             AR_MONTH_STR,
             QUANTITY,
             LOCK_YN,
             DATE_TYPE,
             CREATE_DATE,
             UNIT,
             ITEM_TYPE,TEMP_QUANTITY ,DETAIL_TYPE )
          VALUES
            (AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
             IN_PERSON_ID,
             AR_APPLY_ROW.ITEM_NO,
             VAR_INTIME,
             VAR_OUTTIME,
             VAR_SHIFTNO,
             IN_AR_DATE_STR,
             VAR_AR_MONTH_STR,
             --((VAR_OUTTIME - VAR_INTIME)*24 - NVL(ES_CH_APPLY_ROW.APPLY_DEDUCT,0)),
             --注：这里插入的是申请时的扣除时间，在后面的处理中会用（申请结束时间-申请开始时间-此处的QUANTITY=时间长度）
             NVL(ES_CH_APPLY_ROW.APPLY_DEDUCT * 60, 0),
             'N',
             VAR_DATETYPE,
             SYSDATE,
             VAR_ITEM_UNIT,
             1,
             ES_CH_APPLY_ROW.TEMP_QUANTITY,
             ES_CH_APPLY_ROW.Detail_Type
             );
          IF VAR_LOG_LEVEL > 0 THEN
             DBMS_OUTPUT.PUT_LINE('----申请的考勤项目---' || AR_APPLY_ROW.ITEM_NO);
             DBMS_OUTPUT.PUT_LINE('----申请的考勤项目---' || AR_APPLY_ROW.ITEM_NAME);
          END IF;
          /********************************循环适用于当天的考勤申请数据**************************/
        END LOOP;

        CLOSE CUR_ES_CH_APPLY;
      END;

     else
        DECLARE
        CURSOR CUR_ES_APPLY IS

        SELECT APP.APPLY_DATE,
               nvl(APP.FROM_TIME,VAR_INTIME) FROM_TIME,  --如果申请时间为空 插入实际刷卡时间
               nvl(APP.TO_TIME,VAR_OUTTIME) TO_TIME,  --如果申请时间为空 插入实际刷卡时间
               nvl(APP.APPLY_DEDUCT, 0) APPLY_DEDUCT,
               APP.APPLY_TYPE,
               nvl(APP.QUANTITY,0) TEMP_QUANTITY,
              ( CASE
               WHEN APP.APPLY_TYPE = '16415' THEN  nvl(APP.Detail_Type ,218111)
               ELSE APP.Detail_Type END )  Detail_Type

          FROM AR_APPLY_RESULT_LASTMONTH APP, AR_ITEM AI, AR_ITEM_PARAM AIP
         WHERE APP.APPLY_TYPE = AIP.APPLY_TYPE
           AND AIP.ITEM_NO = AI.ITEM_NO
           AND APP.PERSON_ID = IN_PERSON_ID
           AND AIP.CPNY_ID = VAR_CPNY_ID
           AND AIP.APPLY_TYPE = AR_APPLY_ROW.APPLY_TYPE
           AND AIP.ITEM_NO = AR_APPLY_ROW.ITEM_NO
           AND APP.Activity = 1
           AND (
               (  AI.ITEM_GROUP_CODE = '1433' and  APP.APPLY_DATE = TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'))
                 OR
               (  AI.ITEM_GROUP_CODE = '1433' and    TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD') BETWEEN  APP.FROM_TIME  AND   APP.TO_TIME )
                 OR
                (  AI.ITEM_GROUP_CODE = '1433' and   TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')=  TO_DATE( to_char(APP.FROM_TIME,'YYYY/MM/DD'),'YYYY/MM/DD') )
                )
           AND  AIP.GROUP_NO =
               (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                  FROM AR_ITEM_PARAM AP
                 WHERE AP.ITEM_NO =  AR_APPLY_ROW.ITEM_NO
                   AND AP.GROUP_NO = VAR_GROUPNO
                   AND AP.CPNY_ID =  VAR_CPNY_ID )
          union all
           SELECT APR.APPLY_DATE,
               nvl(APR.FROM_TIME,VAR_INTIME) FROM_TIME,  --如果申请时间为空 插入实际刷卡时间
               nvl(APR.TO_TIME,VAR_OUTTIME) TO_TIME,  --如果申请时间为空 插入实际刷卡时间
               nvl(APR.APPLY_DEDUCT, 0) APPLY_DEDUCT,
               APR.APPLY_TYPE,
               nvl(APR.QUANTITY,0) TEMP_QUANTITY,
              ( CASE
               WHEN APR.APPLY_TYPE = '16415' THEN  nvl(APR.Detail_Type ,218111)
               ELSE APR.Detail_Type END )  Detail_Type

          FROM AR_APPLY_RESULT APR, AR_ITEM AI2, AR_ITEM_PARAM AIP2
         WHERE APR.APPLY_TYPE = AIP2.APPLY_TYPE
           AND AIP2.ITEM_NO = AI2.ITEM_NO
           AND APR.PERSON_ID = IN_PERSON_ID
           AND AIP2.CPNY_ID = VAR_CPNY_ID
           AND AIP2.APPLY_TYPE = AR_APPLY_ROW.APPLY_TYPE
           AND AIP2.ITEM_NO = AR_APPLY_ROW.ITEM_NO
           AND APR.Activity = 1
           AND (
                 (  AI2.ITEM_GROUP_CODE = '1433' and    APR.APPLY_DATE = TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'))
                 OR
                 (  AI2.ITEM_GROUP_CODE = '1433' and  TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD') BETWEEN  APR.FROM_TIME  AND   APR.TO_TIME )
                 OR
                 (  AI2.ITEM_GROUP_CODE = '1433' and  TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')=  TO_DATE( to_char(APR.FROM_TIME,'YYYY/MM/DD'),'YYYY/MM/DD') )
                )
           AND  AIP2.GROUP_NO =
               (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                  FROM AR_ITEM_PARAM AP
                 WHERE AP.ITEM_NO =  AR_APPLY_ROW.ITEM_NO
                   AND AP.GROUP_NO = VAR_GROUPNO
                   AND AP.CPNY_ID =  VAR_CPNY_ID )
             AND  AI2.ITEM_GROUP_CODE <> '1433'     ;

        ES_APPLY_ROW CUR_ES_APPLY%ROWTYPE;


      BEGIN
        OPEN CUR_ES_APPLY;
        /***********************************循环适用于当天的考勤申请数据******************************/
        LOOP
          FETCH CUR_ES_APPLY
            INTO ES_APPLY_ROW;

          EXIT WHEN CUR_ES_APPLY%NOTFOUND;

          IF VAR_LOG_LEVEL > 0 THEN
            DBMS_OUTPUT.PUT_LINE('=====申请项目=====' || TO_CHAR(AR_APPLY_ROW.ITEM_NO));
          END IF;

          /* 直接取申请始末时间作为进出门时间 */
          VAR_INTIME  := ES_APPLY_ROW.FROM_TIME;
          VAR_OUTTIME := ES_APPLY_ROW.TO_TIME;
          VAR_OT_DEDUCT_TIME := ES_APPLY_ROW.APPLY_DEDUCT;
          IF VAR_LOG_LEVEL > 0 THEN
            DBMS_OUTPUT.PUT_LINE('-----申请项目---开始时间-----' || TO_CHAR(VAR_INTIME, 'YYYY-MM-DD HH24:MI:SS'));
            DBMS_OUTPUT.PUT_LINE('-----申请项目---结束时间-----' || TO_CHAR(VAR_OUTTIME, 'YYYY-MM-DD HH24:MI:SS'));
            DBMS_OUTPUT.PUT_LINE('-----申请项目---扣除时间-----' || VAR_OT_DEDUCT_TIME);
          END IF;

          /*申请日期为空(休假申请).-----休假申请:取申请的时间与班次时间的交集; 加班申请:取申请的进出门时间*/
          IF ES_APPLY_ROW.APPLY_DATE IS NULL THEN
            IF VAR_INTIME < VAR_SHIFTFROMTIME THEN
              VAR_INTIME := VAR_SHIFTFROMTIME;
            END IF;

            IF VAR_OUTTIME > VAR_SHIFTTOTIME THEN
              VAR_OUTTIME := VAR_SHIFTTOTIME;
            END IF;
          END IF;
         IF  VAR_CPNY_ID  in ( 'LGECH','LGETR','LGEHN','LGEHZ','LGEQA','LGEKS') AND ES_APPLY_ROW.APPLY_TYPE = '16415'  THEN
                /*
                     218111           早晚总共不超过1小时
                     218109           早晚总共不超过2小时
                     218110           早晚总共不超过3小时
                 */
             -----   ( 'LGECH','LGETR','LGEHN','LGEHZ','LGEQA','LGEKS')
             ---     法人  哺乳假 每天1小时
                  VAR_INTIME:=to_date(IN_AR_DATE_STR,'YYYY-MM-DD');
                  VAR_OUTTIME:=to_date(IN_AR_DATE_STR,'YYYY-MM-DD');
               --   ES_APPLY_ROW.APPLY_DEDUCT:=ES_APPLY_ROW.Detail_Type ;  --//哺乳假类型放入deduct


         END IF;



          IF VAR_LOG_LEVEL > 0 THEN
            DBMS_OUTPUT.PUT_LINE('--申请项目开始时间交集--' ||TO_CHAR(VAR_INTIME,'YYYY-MM-DD HH24:MI:SS'));
            DBMS_OUTPUT.PUT_LINE('--申请项目结束时间交集--' ||TO_CHAR(VAR_OUTTIME,'YYYY-MM-DD HH24:MI:SS'));
          END IF;

          /*当前项目记录置于临时表中*/
          INSERT INTO AR_DETAIL_LASTMONTH_TEMP
            (NO,
             PERSON_ID,
             ITEM_NO,
             FROM_TIME,
             TO_TIME,
             SHIFT_NO,
             AR_DATE_STR,
             AR_MONTH_STR,
             QUANTITY,
             LOCK_YN,
             DATE_TYPE,
             CREATE_DATE,
             UNIT,
             ITEM_TYPE,TEMP_QUANTITY ,DETAIL_TYPE )
          VALUES
            (AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
             IN_PERSON_ID,
             AR_APPLY_ROW.ITEM_NO,
             VAR_INTIME,
             VAR_OUTTIME,
             VAR_SHIFTNO,
             IN_AR_DATE_STR,
             VAR_AR_MONTH_STR,
             --((VAR_OUTTIME - VAR_INTIME)*24 - NVL(ES_APPLY_ROW.APPLY_DEDUCT,0)),
             --注：这里插入的是申请时的扣除时间，在后面的处理中会用（申请结束时间-申请开始时间-此处的QUANTITY=时间长度）
             NVL(ES_APPLY_ROW.APPLY_DEDUCT * 60, 0),
             'N',
             VAR_DATETYPE,
             SYSDATE,
             VAR_ITEM_UNIT,
             1,
             ES_APPLY_ROW.TEMP_QUANTITY,
             ES_APPLY_ROW.Detail_Type
             );
          IF VAR_LOG_LEVEL > 0 THEN
             DBMS_OUTPUT.PUT_LINE('----申请的考勤项目---' || AR_APPLY_ROW.ITEM_NO);
             DBMS_OUTPUT.PUT_LINE('----申请的考勤项目---' || AR_APPLY_ROW.ITEM_NAME);
          END IF;
          /********************************循环适用于当天的考勤申请数据**************************/
        END LOOP;

        CLOSE CUR_ES_APPLY;
        END;
     end if ;
    END LOOP;
----DBMS_OUTPUT.PUT_LINE('---7--- '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 * 1000 + 0.005, 2) ||  ' 秒. ');

    CLOSE CUR_AR_APPLY;
  END;
  IF VAR_LOG_LEVEL > 0 THEN
    DBMS_OUTPUT.PUT_LINE('------申请项目循环---结束------');
  END IF;
  /***************************************申请项目循环结束************************************/

  /***************************************处理临时表中记录开始****************************/

  /*取得当前员工在记录处理前临时表中的记录数*/
  SELECT COUNT(*)
    INTO VAR_COUNT
    FROM AR_DETAIL_LASTMONTH_TEMP
   WHERE PERSON_ID = IN_PERSON_ID
     AND AR_DATE_STR = IN_AR_DATE_STR;



  IF VAR_LOG_LEVEL > 0 THEN
    DBMS_OUTPUT.PUT_LINE('处理前临时记录数: ' || TO_CHAR(VAR_COUNT));
  END IF;

  /*分别取出不同类型组的数据*/
  DECLARE

    VAR_TEMP_INTIME   DATE; --进门时间
    VAR_TEMP_OUTTIME  DATE; --出门时间
    VAR_TEMP_QUANTITY NUMBER; --考勤项目数值

    CURSOR CUR_AR_TEMP_NORMAL IS
    /*取得临时表中的考勤项目为常规项目组的记录*/
      SELECT A.NO,
             A.ITEM_NO,
             A.FROM_TIME,
             A.TO_TIME,
             A.SHIFT_NO,
             A.AR_DATE_STR,
             A.DATE_TYPE,
             C.CARD_FLAG,
             C.CARD_FROM_FLAG,
             C.CARD_TO_FLAG,
             C.APPLY_FLAG,
             C.APPLY_TYPE,
             C.APPLY_FULLDAY_VALUE,
             C.APPLY_CARD_PRIORITY,
             C.UNIT,
             C.UNIT_VALUE,
             B.ITEM_GROUP_CODE
        FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B, AR_ITEM_PARAM C
       WHERE A.ITEM_NO = B.ITEM_NO
         AND A.ITEM_NO = C.ITEM_NO
         AND C.CPNY_ID = VAR_CPNY_ID
         AND B.ITEM_GROUP_CODE = '1432'
         AND C.GROUP_NO =
             (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                FROM AR_ITEM_PARAM AIP
               WHERE AIP.ITEM_NO = B.ITEM_NO
                 AND AIP.GROUP_NO = VAR_GROUPNO
                 AND AIP.CPNY_ID = VAR_CPNY_ID);
    /*****
          CASE (SELECT COUNT (*)
                                       FROM AR_ITEM_PARAM AIP
                                      WHERE AIP.ITEM_NO = B.ITEM_NO
                                        AND AIP.GROUP_NO = VAR_GROUPNO
                                        AND AIP.CPNY_ID = VAR_CPNY_ID)
                                  WHEN 1
                                     THEN VAR_GROUPNO
                                  ELSE 'constant'
                               END;
    *****/
    AR_TEMP_NORMAL_ROW CUR_AR_TEMP_NORMAL%ROWTYPE;

    CURSOR CUR_AR_TEMP_OT IS
    /*取得临时表中的考勤项目为加班项目组的记录*/
      SELECT A.NO,
             A.ITEM_NO,
             A.FROM_TIME,
             A.TO_TIME,
             A.SHIFT_NO,
             A.AR_DATE_STR,
             A.DATE_TYPE,
             A.QUANTITY,
             C.CARD_FLAG,
             C.CARD_FROM_FLAG,
             C.CARD_TO_FLAG,
             C.APPLY_FLAG,
             C.APPLY_TYPE,
             C.APPLY_FULLDAY_VALUE,
             C.APPLY_CARD_PRIORITY,
             C.UNIT,
             C.UNIT_VALUE,
             B.ITEM_GROUP_CODE
        FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B, AR_ITEM_PARAM C
       WHERE A.ITEM_NO = B.ITEM_NO
         AND B.ITEM_GROUP_CODE = '1433'
         AND C.CPNY_ID = VAR_CPNY_ID
         AND A.ITEM_NO = C.ITEM_NO
         AND C.GROUP_NO =
             (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                FROM AR_ITEM_PARAM AIP
               WHERE AIP.ITEM_NO = B.ITEM_NO
                 AND AIP.GROUP_NO = VAR_GROUPNO
                 AND AIP.CPNY_ID = VAR_CPNY_ID);
    /***
          AND C.GROUP_NO = CASE (SELECT COUNT (*)
                                       FROM AR_ITEM_PARAM AIP
                                      WHERE AIP.ITEM_NO = B.ITEM_NO
                                        AND AIP.GROUP_NO = VAR_GROUPNO
                                        AND AIP.CPNY_ID = VAR_CPNY_ID)
                                  WHEN 1
                                     THEN VAR_GROUPNO
                                  ELSE 'constant'
                               END;
    ****/

    AR_TEMP_OT_ROW CUR_AR_TEMP_OT%ROWTYPE;

    CURSOR CUR_AR_TEMP_LEAVEL IS
    /*取得临时表中的考勤项目为休假项目组、特殊项目组的记录*/
      SELECT A.NO,
             A.ITEM_NO,
             A.FROM_TIME,
             A.TO_TIME,
             A.SHIFT_NO,
             A.AR_DATE_STR,
             A.DATE_TYPE,
             A.QUANTITY,
             C.CARD_FLAG,
             C.CARD_FROM_FLAG,
             C.CARD_TO_FLAG,
             C.APPLY_FLAG,
             C.APPLY_TYPE,
             C.APPLY_FULLDAY_VALUE,
             C.APPLY_CARD_PRIORITY,
             C.UNIT,
             C.UNIT_VALUE,
             B.ITEM_GROUP_CODE
        FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B, AR_ITEM_PARAM C
       WHERE A.ITEM_NO = B.ITEM_NO
         AND A.ITEM_NO = C.ITEM_NO
         AND C.CPNY_ID = VAR_CPNY_ID
         AND B.ITEM_GROUP_CODE IN ('1431', '1435')
         AND C.GROUP_NO =
             (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                FROM AR_ITEM_PARAM AIP
               WHERE AIP.ITEM_NO = B.ITEM_NO
                 AND AIP.GROUP_NO = VAR_GROUPNO
                 AND AIP.CPNY_ID = VAR_CPNY_ID);
    /*****
          AND C.GROUP_NO = CASE (SELECT COUNT (*)
                                       FROM AR_ITEM_PARAM AIP
                                      WHERE AIP.ITEM_NO = B.ITEM_NO
                                        AND AIP.GROUP_NO = VAR_GROUPNO
                                        AND AIP.CPNY_ID = VAR_CPNY_ID)
                                  WHEN 1
                                     THEN VAR_GROUPNO
                                  ELSE 'constant'
                               END;
    ****/
    AR_TEMP_LEAVEL_ROW CUR_AR_TEMP_LEAVEL%ROWTYPE;

    CURSOR CUR_SHIFTNORMAL IS
    /*取出当天对应的班次信息(多个时间段，不包含固定加班时间段)*/
      SELECT BEGIN_DAY_OFFSET +
             TO_DATE(IN_AR_DATE_STR || ' ' ||
                     TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                     'YYYY/MM/DD HH24:mi:ss') SHIFT_START,
             END_DAY_OFFSET +
             TO_DATE(IN_AR_DATE_STR || ' ' ||
                     TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                     'YYYY/MM/DD HH24:mi:ss') SHIFT_END
        FROM AR_SHIFT020
       WHERE SHIFT_NO = VAR_SHIFTNO
            -- AND ITEM_NO = DECODE(VAR_DATETYPE,1440,VAR_FINAL_ITEM_NORMAL,ITEM_NO);
         AND ITEM_NO IN (SELECT T.ITEM_NO
                           FROM AR_ITEM T
                          WHERE T.ITEM_GROUP_CODE = '1432');

    SHIFTNORMAL_ROW CUR_SHIFTNORMAL%ROWTYPE;

  BEGIN

    OPEN CUR_AR_TEMP_NORMAL;

    /*循环项目为常规组的数据*/
    LOOP
      FETCH CUR_AR_TEMP_NORMAL
        INTO AR_TEMP_NORMAL_ROW;

      EXIT WHEN CUR_AR_TEMP_NORMAL%NOTFOUND;

      /*取得真实的进出门时间(打卡时间)*/
      VAR_INTIME        := AR_TEMP_NORMAL_ROW.FROM_TIME;
      VAR_OUTTIME       := AR_TEMP_NORMAL_ROW.TO_TIME;
      VAR_TEMP_QUANTITY := 0;

      IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('--------常规组的数据循环开始-------');
          DBMS_OUTPUT.PUT_LINE('---真实的进门时间---: ' || TO_CHAR(VAR_INTIME,'YYYY-MM-DD HH24:MI:SS'));
          DBMS_OUTPUT.PUT_LINE('---真实的出门时间---: ' || TO_CHAR(VAR_OUTTIME,'YYYY-MM-DD HH24:MI:SS'));
        END IF;



      /***************************************循环项目为加班组的数据********************************/
  IF VAR_CPNY_ID ='LGECH' THEN

       AR_DETAIL_LASTMONTH_OT_SPECIAL(VAR_CPNY_ID,IN_PERSON_ID ,IN_AR_DATE_STR,VAR_INTIME,VAR_OUTTIME);

  ELSE
     OPEN CUR_AR_TEMP_OT;
      LOOP
        FETCH CUR_AR_TEMP_OT
          INTO AR_TEMP_OT_ROW;

        EXIT WHEN CUR_AR_TEMP_OT%NOTFOUND;

        /*取加班组项目的开始和结束时间*/
        VAR_TEMP_INTIME  := AR_TEMP_OT_ROW.FROM_TIME;
        VAR_TEMP_OUTTIME := AR_TEMP_OT_ROW.TO_TIME;
        VAR_QUANTITY     := 0;

        /*针对新的循环，重新取得真实的进出门时间(打卡时间)*/
        VAR_INTIME  := TO_DATE(TO_CHAR(AR_TEMP_NORMAL_ROW.FROM_TIME,'YYYY-MM-DD HH24:MI'),'YYYY-MM-DD HH24:MI');

         if VAR_CPNY_ID='LGEPN' and VAR_EMP_TYPE_CODE='211794' and  VAR_INTIME is not NULL AND
           AR_TEMP_OT_ROW.ITEM_NO in ('141452','141445','141446')
           and TO_DATE(TO_CHAR(AR_TEMP_NORMAL_ROW.FROM_TIME,'YYYY-MM-DD HH24:MI:SS'),'YYYY-MM-DD HH24:MI:SS') > AR_TEMP_OT_ROW.FROM_TIME then
           ---Pn周末技能职加班  打卡处理
           VAR_INTIME  := TO_DATE(TO_CHAR(AR_TEMP_NORMAL_ROW.FROM_TIME,'YYYY-MM-DD HH24:MI:SS'),'YYYY-MM-DD HH24:MI:SS');

           if  TO_char( VAR_INTIME , 'MI:SS')  > '00:00' then
              VAR_INTIME :=   to_date ( to_char( VAR_INTIME+1/24,'YYYY-MM-DD HH24') ||':00:00','YYYY-MM-DD HH24:MI:SS');
           end if;

         end if ;

        VAR_OUTTIME := TO_DATE(TO_CHAR(AR_TEMP_NORMAL_ROW.TO_TIME,'YYYY-MM-DD HH24:MI'),'YYYY-MM-DD HH24:MI');

        VAR_OT_REAL_INTIME := VAR_INTIME;
        VAR_OT_REAL_OUTTIME := VAR_OUTTIME;
        /**********************************加班组的项目参考打卡******************************/
        ---  DBMS_OUTPUT.PUT_LINE('--------加班组的项目参考打卡-------');
        IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('--------处理加班组数据开始-------');
          DBMS_OUTPUT.PUT_LINE('VAR_TEMP_INTIME: ' || TO_CHAR(VAR_TEMP_INTIME,'YYYY-MM-DD HH24:MI:SS'));
          DBMS_OUTPUT.PUT_LINE('VAR_TEMP_OUTTIME: ' || TO_CHAR(VAR_TEMP_OUTTIME,'YYYY-MM-DD HH24:MI:SS'));

          DBMS_OUTPUT.PUT_LINE('VAR_INTIME: ' || TO_CHAR(VAR_INTIME, 'YYYY-MM-DD HH24:MI:SS'));
          DBMS_OUTPUT.PUT_LINE('VAR_OUTTIME: ' || TO_CHAR(VAR_OUTTIME,'YYYY-MM-DD HH24:MI:SS'));

          DBMS_OUTPUT.PUT_LINE('AR_TEMP_OT_ROW.CARD_FLAG: ' || AR_TEMP_OT_ROW.CARD_FLAG);
          DBMS_OUTPUT.PUT_LINE('AR_TEMP_OT_ROW.DATE_TYPE: ' || AR_TEMP_OT_ROW.DATE_TYPE);
          DBMS_OUTPUT.PUT_LINE('AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY: ' || AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY);
          DBMS_OUTPUT.PUT_LINE('---申请项目扣除时间----AR_TEMP_OT_ROW.QUANTITY: ' || AR_TEMP_OT_ROW.QUANTITY);
        END IF;
        --加班组项目是否参考打卡CARD_FLAG = 1参照打卡；CARD_FLAG = 0 不参照打卡
        /*******************************-1.********加班组的项目参考打卡************************************/
        IF AR_TEMP_OT_ROW.CARD_FLAG = 1 THEN
          /*如果实际的进出门时间都不存在，或者非平时加班缺少进出门时间，加班时间无效*/
          IF (VAR_INTIME IS NULL AND VAR_OUTTIME IS NULL) OR
             (AR_TEMP_OT_ROW.DATE_TYPE > 1 AND
             (VAR_INTIME IS NULL OR VAR_OUTTIME IS NULL)) THEN

            VAR_QUANTITY := 0;
          ELSE
            /**********************打卡优先**********************/
            IF AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY = 0 THEN
              /*平日类型*/
              --IF AR_TEMP_OT_ROW.DATE_TYPE = 1
              IF AR_TEMP_OT_ROW.DATE_TYPE = 1440 THEN
                /*标准上班时间前的加班*/
                IF VAR_TEMP_INTIME < VAR_SHIFTFROMTIME AND
                   VAR_TEMP_OUTTIME < VAR_SHIFTFROMTIME THEN
                  /*无进门时间或者实际打卡时间大于申请的结束时间，加班时间无效*/
                  IF VAR_INTIME IS NULL OR VAR_INTIME > VAR_TEMP_OUTTIME THEN
                    VAR_QUANTITY := 0;
                  ELSE
                    VAR_QUANTITY := (VAR_TEMP_OUTTIME - VAR_INTIME) * 24 * 60;
                  END IF;

                  /*标准下班时间后的加班*/
                ELSE
                  /*无出门时间或者实际打卡时间小于申请的开始时间，加班时间无效*/
                  IF VAR_OUTTIME IS NULL OR VAR_OUTTIME < VAR_TEMP_INTIME THEN
                    VAR_QUANTITY := 0;
                  ELSE
                    VAR_QUANTITY := (VAR_OUTTIME - VAR_TEMP_INTIME) * 24 * 60;
                  END IF;

                END IF;

              /*非平日类型*/
              ELSE
                /*如果缺失进出门时间，加班时间无效*/
                IF VAR_INTIME IS NULL OR VAR_OUTTIME IS NULL THEN
                  VAR_QUANTITY := 0;
                ELSE

                  OPEN CUR_SHIFTNORMAL;
                  LOOP
                    FETCH CUR_SHIFTNORMAL
                      INTO SHIFTNORMAL_ROW;

                    EXIT WHEN CUR_SHIFTNORMAL%NOTFOUND;

                    /*取得加班时间与标准上下班时间的交集*/
                    VAR_QUANTITY := VAR_QUANTITY +
                                    GET_AR_CROSSTIME(VAR_INTIME,
                                                     VAR_OUTTIME,
                                                     SHIFTNORMAL_ROW.SHIFT_START,
                                                     SHIFTNORMAL_ROW.SHIFT_END) * 24 * 60;
                  END LOOP;
                  CLOSE CUR_SHIFTNORMAL;

                  /*如果加班开始时间小于标准上班时间*/
                  IF VAR_INTIME < VAR_SHIFTFROMTIME THEN
                    VAR_QUANTITY := VAR_QUANTITY + (CASE WHEN VAR_SHIFTFROMTIME > VAR_OUTTIME THEN VAR_OUTTIME
                                 ELSE VAR_SHIFTFROMTIME END - VAR_INTIME) * 24 * 60;
                  END IF;

                  /*如果加班结束时间大于标准下班时间*/
                  IF VAR_OUTTIME > VAR_SHIFTTOTIME THEN
                    VAR_QUANTITY := VAR_QUANTITY + (VAR_OUTTIME - CASE WHEN VAR_SHIFTTOTIME < VAR_INTIME
                                 THEN VAR_INTIME ELSE VAR_SHIFTTOTIME END) * 24 * 60;
                  END IF;

                END IF;
              END IF;

            END IF;

            /*****************************申请优先**********************/
            IF AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY = 1 THEN
              /*平日类型*/
              --IF AR_TEMP_OT_ROW.DATE_TYPE = 1
              IF AR_TEMP_OT_ROW.DATE_TYPE = 1440 THEN
                /*标准上班时间前的加班*/
                IF VAR_TEMP_INTIME < VAR_SHIFTFROMTIME AND
                   VAR_TEMP_OUTTIME < VAR_SHIFTFROMTIME THEN
                  /*无进门时间，加班时间无效*/
                  IF VAR_INTIME IS NULL THEN
                    VAR_QUANTITY := 0;
                  ELSE
                    VAR_QUANTITY := (VAR_TEMP_OUTTIME - VAR_TEMP_INTIME) * 24 * 60;
                  END IF;

                  /*标准下班时间后的加班*/
                ELSE
                  /*无出门时间，加班时间无效*/
                  IF VAR_OUTTIME IS NULL THEN
                    VAR_QUANTITY := 0;
                  ELSE
                    VAR_QUANTITY := (VAR_TEMP_OUTTIME - VAR_TEMP_INTIME) * 24 * 60;
                  END IF;

                END IF;

                /*非平日类型*/
              ELSE
                /*如果缺式进出门时间，加班时间无效*/
                IF VAR_INTIME IS NULL OR VAR_OUTTIME IS NULL THEN

                  VAR_QUANTITY := 0;
                ELSE

                  OPEN CUR_SHIFTNORMAL;
                  LOOP
                    FETCH CUR_SHIFTNORMAL
                      INTO SHIFTNORMAL_ROW;

                    EXIT WHEN CUR_SHIFTNORMAL%NOTFOUND;

                    /*取得加班时间与标准上下班时间的交集*/
                    VAR_QUANTITY := VAR_QUANTITY +
                                    GET_AR_CROSSTIME(VAR_TEMP_INTIME,
                                                     VAR_TEMP_OUTTIME,
                                                     SHIFTNORMAL_ROW.SHIFT_START,
                                                     SHIFTNORMAL_ROW.SHIFT_END) * 24 * 60;
                  END LOOP;
                  CLOSE CUR_SHIFTNORMAL;

                  /*如果加班开始时间小于标准上班时间*/
                  IF VAR_TEMP_INTIME < VAR_SHIFTFROMTIME THEN
                    VAR_QUANTITY := VAR_QUANTITY + (CASE WHEN VAR_SHIFTFROMTIME > VAR_TEMP_OUTTIME THEN VAR_TEMP_OUTTIME ELSE VAR_SHIFTFROMTIME END - VAR_TEMP_INTIME) * 24 * 60;
                  END IF;

                  /*如果加班结束时间大于标准下班时间*/
                  IF VAR_TEMP_OUTTIME > VAR_SHIFTTOTIME THEN
                    VAR_QUANTITY := VAR_QUANTITY + (VAR_TEMP_OUTTIME - CASE WHEN VAR_SHIFTTOTIME < VAR_TEMP_INTIME THEN VAR_TEMP_INTIME ELSE VAR_SHIFTTOTIME END) * 24 * 60;
                  END IF;

                END IF;

              END IF;
            END IF;

            /***************************取打卡与申请的交集************************/
            IF AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY = 2 THEN
              /*平日类型*/
              --IF AR_TEMP_OT_ROW.DATE_TYPE = 1

              IF AR_TEMP_OT_ROW.DATE_TYPE = 1440 THEN
                /*标准上班时间前的加班*/
                IF VAR_TEMP_INTIME < VAR_SHIFTFROMTIME AND
                   VAR_TEMP_OUTTIME < VAR_SHIFTFROMTIME THEN
                  /*无进门时间或者实际打卡时间大于申请的结束时间，加班时间无效*/
                  IF VAR_INTIME IS NULL OR VAR_INTIME > VAR_TEMP_OUTTIME THEN
                    VAR_QUANTITY := 0;
                  ELSE
                    VAR_QUANTITY := (VAR_TEMP_OUTTIME - CASE WHEN VAR_INTIME < VAR_TEMP_INTIME THEN VAR_TEMP_INTIME ELSE VAR_INTIME END) * 24 * 60;

                  END IF;

                  /*标准下班时间后的加班*/
                ELSE
                  /*无出门时间或者实际打卡时间小于申请的开始时间，加班时间无效*/
                  IF VAR_OUTTIME IS NULL OR VAR_OUTTIME < VAR_TEMP_INTIME THEN
                    VAR_QUANTITY := 0;
                  ELSE
                     VAR_OT_DEDUCT:=GET_SHENGCHAN_PINGRI_OT_DEDUCT (VAR_TEMP_INTIME,
                                           CASE WHEN VAR_OUTTIME > VAR_TEMP_OUTTIME THEN VAR_TEMP_OUTTIME ELSE VAR_OUTTIME END ,
                                           VAR_SHIFTNO,
                                           IN_AR_DATE_STR)  ;
                    VAR_QUANTITY := (CASE WHEN VAR_OUTTIME > VAR_TEMP_OUTTIME THEN VAR_TEMP_OUTTIME ELSE VAR_OUTTIME END - VAR_TEMP_INTIME) * 24 * 60 - VAR_OT_DEDUCT;

                    if VAR_CPNY_ID in ('LGEND','LGEHZ','LGETA' ) then
                      ---------加班明细维护显示打卡时间
                        VAR_OT_JJ_INTIME := VAR_TEMP_INTIME; --加班申请开始时间
                        VAR_OT_JJ_OUTTIME := VAR_OUTTIME ; --下班打卡时间

                         IF VAR_LOG_LEVEL > 0 THEN
                            DBMS_OUTPUT.PUT_LINE('平日加班打卡申请交际IN');
                            DBMS_OUTPUT.PUT_LINE('VAR_OT_JJ_INTIME: ' || to_char(VAR_OT_JJ_INTIME,'yyyy-mm-dd hh24:mi:ss'));
                            DBMS_OUTPUT.PUT_LINE('平日加班打卡OUT');
                            DBMS_OUTPUT.PUT_LINE('VAR_OT_JJ_OUTTIME: ' || to_char(VAR_OT_JJ_OUTTIME,'yyyy-mm-dd hh24:mi:ss'));
                          END IF;

                           UPDATE AR_DETAIL_LASTMONTH_TEMP
                             SET   FROM_TIME =VAR_OT_JJ_INTIME ,
                                   TO_TIME = VAR_OT_JJ_OUTTIME
                             WHERE NO = AR_TEMP_OT_ROW.NO;
                    end if;
                 END IF;

                  IF VAR_LOG_LEVEL > 0 THEN
                    DBMS_OUTPUT.PUT_LINE('--申请项目长度--没有出去扣除时间前的长度----VAR_QUANTITY_last: ' || VAR_QUANTITY);
                    DBMS_OUTPUT.PUT_LINE('VAR_OUTTIME__last: ' || to_char(VAR_OUTTIME,'yyyy-mm-dd hh24:mi:ss'));
                    DBMS_OUTPUT.PUT_LINE('VAR_TEMP_INTIME__last: ' || to_char(VAR_TEMP_INTIME,'yyyy-mm-dd hh24:mi:ss'));
                    DBMS_OUTPUT.PUT_LINE('VAR_TEMP_OUTTIME__last: ' || to_char(VAR_TEMP_OUTTIME,'yyyy-mm-dd hh24:mi:ss'));
                  END IF;
                END IF;

                /*非平日类型*/
              ELSE

                /*如果打卡时间与申请时间存在交集*/
                IF GET_AR_CROSSTIME(VAR_INTIME,VAR_OUTTIME, VAR_TEMP_INTIME, VAR_TEMP_OUTTIME) > 0 THEN

                  --加班明细维护显示打卡时间
                        VAR_OT_JJ_INTIME := VAR_INTIME;
                        VAR_OT_JJ_OUTTIME := VAR_OUTTIME ;

                 /*取最大的开始时间*/
                  IF VAR_INTIME < VAR_TEMP_INTIME THEN
                    VAR_INTIME := VAR_TEMP_INTIME;
                  END IF;
                  /*取最小的结束时间*/
                  IF VAR_OUTTIME > VAR_TEMP_OUTTIME THEN
                    VAR_OUTTIME := VAR_TEMP_OUTTIME;
                  END IF;

                 if VAR_CPNY_ID in ('LGEND','LGEHZ','LGETA','LGEPN','LGEYT','LGEQH' ) then
                      ---------加班明细维护显示打卡时间
                       IF VAR_LOG_LEVEL > 0 THEN
                            DBMS_OUTPUT.PUT_LINE('周法加班打卡IN');
                            DBMS_OUTPUT.PUT_LINE('VAR_OT_JJ_INTIME: ' || to_char(VAR_OT_JJ_INTIME,'yyyy-mm-dd hh24:mi:ss'));
                            DBMS_OUTPUT.PUT_LINE('周法加班打卡OUT');
                            DBMS_OUTPUT.PUT_LINE('VAR_OT_JJ_OUTTIME: ' || to_char(VAR_OT_JJ_OUTTIME,'yyyy-mm-dd hh24:mi:ss'));
                          END IF;

                           UPDATE AR_DETAIL_LASTMONTH_TEMP
                             SET   FROM_TIME =VAR_OT_JJ_INTIME ,
                                   TO_TIME = VAR_OT_JJ_OUTTIME
                             WHERE NO = AR_TEMP_OT_ROW.NO;
                    end if;



                  OPEN CUR_SHIFTNORMAL;
                  LOOP
                    FETCH CUR_SHIFTNORMAL
                      INTO SHIFTNORMAL_ROW;

                    EXIT WHEN CUR_SHIFTNORMAL%NOTFOUND;

                    /*取得加班时间与标准上下班时间的交集*/
                    VAR_QUANTITY := VAR_QUANTITY +
                                 GET_AR_CROSSTIME(VAR_INTIME, VAR_OUTTIME, SHIFTNORMAL_ROW.SHIFT_START,
                                                     SHIFTNORMAL_ROW.SHIFT_END) * 24 * 60;
                  END LOOP;
                  CLOSE CUR_SHIFTNORMAL;

                  /*如果加班开始时间小于标准上班时间*/
                  IF VAR_INTIME < VAR_SHIFTFROMTIME THEN
                    VAR_QUANTITY := VAR_QUANTITY + (CASE WHEN VAR_SHIFTFROMTIME > VAR_OUTTIME THEN VAR_OUTTIME ELSE VAR_SHIFTFROMTIME END - VAR_INTIME) * 24 * 60;
                  END IF;

                  /*如果加班结束时间大于标准下班时间*/
                  IF VAR_OUTTIME > VAR_SHIFTTOTIME THEN
                    VAR_QUANTITY := VAR_QUANTITY + (VAR_OUTTIME - CASE WHEN VAR_SHIFTTOTIME < VAR_INTIME THEN VAR_INTIME ELSE VAR_SHIFTTOTIME END) * 24 * 60;
                  END IF;

                ELSE
                  VAR_QUANTITY := 0;
                END IF;
              END IF;
            END IF;
          END IF;
        /******************************-2.*********加班组的项目不参考打卡************************************/
        ELSE
          /*平日类型*/
          --           IF AR_TEMP_OT_ROW.DATE_TYPE = 1
          IF AR_TEMP_OT_ROW.DATE_TYPE = 1440 THEN
            VAR_QUANTITY := (VAR_TEMP_OUTTIME - VAR_TEMP_INTIME) * 24 * 60;
            ---  DBMS_OUTPUT.PUT_LINE(AR_TEMP_OT_ROW.ITEM_NO);
            /*非平日类型*/
          ELSE
            OPEN CUR_SHIFTNORMAL;
            LOOP
              FETCH CUR_SHIFTNORMAL
                INTO SHIFTNORMAL_ROW;

              EXIT WHEN CUR_SHIFTNORMAL%NOTFOUND;

              /*取得加班时间与标准上下班时间的交集*/
              VAR_QUANTITY := VAR_QUANTITY +
                              GET_AR_CROSSTIME(VAR_TEMP_INTIME,
                                               VAR_TEMP_OUTTIME,
                                               SHIFTNORMAL_ROW.SHIFT_START,
                                               SHIFTNORMAL_ROW.SHIFT_END) * 24 * 60;
            END LOOP;
            CLOSE CUR_SHIFTNORMAL;

            /*如果加班开始时间小于标准上班时间*/
            IF VAR_TEMP_INTIME < VAR_SHIFTFROMTIME THEN
              VAR_QUANTITY := VAR_QUANTITY + (CASE WHEN VAR_SHIFTFROMTIME > VAR_TEMP_OUTTIME THEN VAR_TEMP_OUTTIME ELSE VAR_SHIFTFROMTIME END - VAR_TEMP_INTIME) * 24 * 60;
            END IF;

            /*如果加班结束时间大于标准下班时间*/
            IF VAR_TEMP_OUTTIME > VAR_SHIFTTOTIME THEN
              VAR_QUANTITY := VAR_QUANTITY + (VAR_TEMP_OUTTIME - CASE WHEN VAR_SHIFTTOTIME < VAR_TEMP_INTIME THEN VAR_TEMP_INTIME ELSE VAR_SHIFTTOTIME END) * 24 * 60;
            END IF;
          END IF;

        END IF;

        /*更新加班组项目的加班时间(保留真实的申请开始结束时间)；同时扣除"申请扣除时间"*/
       IF VAR_LOG_LEVEL > 0 THEN
        DBMS_OUTPUT.PUT_LINE('--------扣除前的申请长度-------: ' || VAR_QUANTITY);
       END IF;
        UPDATE AR_DETAIL_LASTMONTH_TEMP
           SET QUANTITY = DECODE(SIGN(VAR_QUANTITY - QUANTITY),
                                 1,
                                 VAR_QUANTITY - QUANTITY,
                                 0)
         WHERE NO = AR_TEMP_OT_ROW.NO;
           --AND (QUANTITY = 0 OR QUANTITY IS NULL);
      ---扣除吃饭时间
       --加班组项目是否参考打卡CARD_FLAG = 1参照打卡；CARD_FLAG = 0 不参照打卡
        IF AR_TEMP_OT_ROW.DATE_TYPE <> 1440 THEN
          VAR_OT_DEDUCT:=0;
          VAR_WORKSHIFTNO := GET_EMP_WORKSHIFTNO ( IN_PERSON_ID ,IN_AR_DATE_STR , VAR_CPNY_ID );
     --  DBMS_OUTPUT.PUT_LINE('VAR_WORKSHIFTNO ' ||  VAR_WORKSHIFTNO);
            IF AR_TEMP_OT_ROW.CARD_FLAG = 1 THEN
       ---     DBMS_OUTPUT.PUT_LINE('打卡时间in ' || TO_CHAR(VAR_OT_REAL_INTIME, 'YYYY-MM-DD HH24:MI:SS'));
         ---    DBMS_OUTPUT.PUT_LINE('打卡时间out' || TO_CHAR(VAR_OT_REAL_OUTTIME, 'YYYY-MM-DD HH24:MI:SS'));
         ---    DBMS_OUTPUT.PUT_LINE('申请时间in ' || TO_CHAR(VAR_TEMP_INTIME, 'YYYY-MM-DD HH24:MI:SS'));
          ----   DBMS_OUTPUT.PUT_LINE('申请时间out' || TO_CHAR(VAR_TEMP_OUTTIME, 'YYYY-MM-DD HH24:MI:SS'));
            if VAR_OT_REAL_INTIME is not null and VAR_TEMP_INTIME is not null
               and VAR_OT_REAL_OUTTIME is not null and  VAR_TEMP_OUTTIME is not null then
                   if VAR_OT_REAL_INTIME >= VAR_TEMP_INTIME
                    then
                      VAR_OT_TEMP_INTIME:=VAR_OT_REAL_INTIME;
                    else
                        VAR_OT_TEMP_INTIME:=VAR_TEMP_INTIME;
                    end if;

                   if VAR_OT_REAL_OUTTIME >= VAR_TEMP_OUTTIME then
                      VAR_OT_TEMP_OUTTIME := VAR_TEMP_OUTTIME;
                   else
                       VAR_OT_TEMP_OUTTIME := VAR_OT_REAL_OUTTIME;
                   end if ;

               end if ;
                 VAR_OT_DEDUCT:=GET_SHENGCHAN_OT_DEDUCT (VAR_OT_TEMP_INTIME,
                                           VAR_OT_TEMP_OUTTIME,
                                           VAR_WORKSHIFTNO,
                                           IN_AR_DATE_STR)  ;

        --  DBMS_OUTPUT.PUT_LINE('打卡计算出的扣除时间' ||VAR_OT_DEDUCT);
            else
              if VAR_CPNY_ID <> 'LGECR'then
              /* VAR_OT_DEDUCT:=GET_SHENGCHAN_OT_DEDUCT (VAR_TEMP_INTIME,
                                           VAR_TEMP_OUTTIME,
                                           VAR_WORKSHIFTNO,
                                           IN_AR_DATE_STR)  ;
               */
                   VAR_QUANTITY := (VAR_TEMP_OUTTIME - VAR_TEMP_INTIME) * 24 * 60;
                   VAR_OT_DEDUCT := 0 ;
                else
                    select QUANTITY into VAR_CR_QUANTITY from  AR_DETAIL_LASTMONTH_TEMP
                    WHERE NO = AR_TEMP_OT_ROW.NO;

                    if VAR_CR_QUANTITY >= 300 then
                      VAR_OT_DEDUCT:= 60;
                    end if ;

                end if ;
             end if;
   --   DBMS_OUTPUT.PUT_LINE('计算出的扣除时间' ||VAR_OT_DEDUCT);

        UPDATE AR_DETAIL_LASTMONTH_TEMP
           SET QUANTITY =  QUANTITY-VAR_OT_DEDUCT
           WHERE NO = AR_TEMP_OT_ROW.NO;

        end if;
      END LOOP;

      IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('--------处理加班组数据结束-------');
      END IF;
      /*加班项目组数据循环结束*/
      CLOSE CUR_AR_TEMP_OT;
END IF;
--------加班0的清除
  DELETE FROM AR_DETAIL_LASTMONTH_TEMP AR_DETAIL
   WHERE QUANTITY = 0
      AND PERSON_ID = IN_PERSON_ID
     AND AR_DATE_STR = IN_AR_DATE_STR
     and ITEM_NO IN ( select B.Item_No from   AR_ITEM B where
           B.ITEM_GROUP_CODE = '1433');


      /* 加班项目循环结束后，清零*/
      VAR_QUANTITY := 0;

   /*  TR法人 周末加班特殊处理 */
      IF VAR_CPNY_ID= 'LGETR' THEN

          AR_DETAIL_LASTMONTH_TR_OT_CAL(VAR_CPNY_ID,IN_PERSON_ID,IN_AR_DATE_STR,VAR_OT_REAL_INTIME,VAR_OT_REAL_OUTTIME);
      END IF ;
   /*  PN 法人 周末加班特殊处理 */
      IF VAR_CPNY_ID= 'LGEPN' THEN

          AR_DETAIL_LASTMONTH_PN_OT_CAL(VAR_CPNY_ID,IN_PERSON_ID,IN_AR_DATE_STR,VAR_OT_REAL_INTIME,VAR_OT_REAL_OUTTIME);
      END IF ;
 --- insert into  AR_DETAIL_LASTMONTH_TEMP_TEMP  select * from AR_DETAIL_LASTMONTH_TEMP;
      /*******************************************循环项目为休假组的数据***************************************/
      OPEN CUR_AR_TEMP_LEAVEL;
        IF VAR_LOG_LEVEL > 0 THEN
           DBMS_OUTPUT.PUT_LINE('-------------休假组循环开始--------------');
        END IF;
      LOOP
        FETCH CUR_AR_TEMP_LEAVEL
          INTO AR_TEMP_LEAVEL_ROW;

        EXIT WHEN CUR_AR_TEMP_LEAVEL%NOTFOUND;

        /*取休假组项目的开始结束时间*/
        VAR_TEMP_INTIME  := AR_TEMP_LEAVEL_ROW.FROM_TIME;
        VAR_TEMP_OUTTIME := AR_TEMP_LEAVEL_ROW.TO_TIME;
        VAR_QUANTITY     := 0;

        IF VAR_LOG_LEVEL > 0 THEN
           DBMS_OUTPUT.PUT_LINE('取休假组项目的开始结束时间:' || to_char(VAR_TEMP_INTIME,'yyyy-mm-dd HH24:MI:SS'));
           DBMS_OUTPUT.PUT_LINE('取休假组项目的开始结束时间:' || to_char(VAR_TEMP_OUTTIME,'yyyy-mm-dd HH24:MI:SS'));
        END IF;

        OPEN CUR_SHIFTNORMAL;
        LOOP

          FETCH CUR_SHIFTNORMAL
            INTO SHIFTNORMAL_ROW;

          EXIT WHEN CUR_SHIFTNORMAL%NOTFOUND;

          /*取得休假组项目的时间*/


          VAR_QUANTITY := VAR_QUANTITY +
                            GET_AR_CROSSTIME(VAR_TEMP_INTIME,
                                             VAR_TEMP_OUTTIME,
                                             SHIFTNORMAL_ROW.SHIFT_START,
                                             SHIFTNORMAL_ROW.SHIFT_END) * 24 * 60;
          --------------
         /*    IF VAR_CPNY_ID = 'LGECH' AND AR_TEMP_LEAVEL_ROW.APPLY_TYPE ='16415' THEN
              VAR_QUANTITY := 2;
               -- DBMS_OUTPUT.PUT_LINE('哺乳假' || AR_TEMP_LEAVEL_ROW. );
             END IF;
        */

          IF VAR_LOG_LEVEL > 0 THEN
             DBMS_OUTPUT.PUT_LINE('取得休假组项目的时间---------1-----------' || VAR_QUANTITY);
          END IF;
        END LOOP;

        /*标准班次时间循环结束*/
        CLOSE CUR_SHIFTNORMAL;

        /*-------------------------休假组的项目参考打卡-------------------------*/
        IF AR_TEMP_LEAVEL_ROW.CARD_FLAG = 1 THEN
          /*打卡优先*/
          IF AR_TEMP_LEAVEL_ROW.APPLY_CARD_PRIORITY = 0 THEN

            /*进门时间或者出门时间不为空时*/
            IF VAR_INTIME IS NOT NULL AND VAR_OUTTIME IS NOT NULL THEN

              /*如果申请与打卡存在交集*/
              IF GET_AR_CROSSTIME(VAR_TEMP_INTIME,
                                  VAR_TEMP_OUTTIME,
                                  NVL(VAR_INTIME, VAR_SHIFTFROMTIME),
                                  NVL(VAR_OUTTIME, VAR_SHIFTTOTIME)) > 0 THEN

                /*取最大的开始时间*/
                IF VAR_TEMP_INTIME < NVL(VAR_INTIME, VAR_SHIFTFROMTIME) THEN
                  VAR_TEMP_INTIME := NVL(VAR_INTIME, VAR_SHIFTFROMTIME);
                END IF;

                /*取最小的结束时间*/
                IF VAR_TEMP_OUTTIME > NVL(VAR_OUTTIME, VAR_SHIFTTOTIME) THEN
                  VAR_TEMP_OUTTIME := NVL(VAR_OUTTIME, VAR_SHIFTTOTIME);
                END IF;

                OPEN CUR_SHIFTNORMAL;
                LOOP
                  FETCH CUR_SHIFTNORMAL
                    INTO SHIFTNORMAL_ROW;

                  EXIT WHEN CUR_SHIFTNORMAL%NOTFOUND;

                  /*取得休假时间：标准申请休假时间-申请时间与实际打卡时间的交集(扣除休息时间)*/
                  --2013-12-19 lufeng 修改 去掉此次计算出门打卡时间 与 休假开始时间的差异------2013-12-19---
                  VAR_QUANTITY := VAR_QUANTITY -
                                  GET_AR_CROSSTIME(VAR_TEMP_INTIME,
                                                   VAR_TEMP_OUTTIME,
                                                   SHIFTNORMAL_ROW.SHIFT_START,
                                                   SHIFTNORMAL_ROW.SHIFT_END) * 24 * 60;
                END LOOP;
                CLOSE CUR_SHIFTNORMAL;
                IF VAR_LOG_LEVEL > 0 THEN
                   DBMS_OUTPUT.PUT_LINE('取得休假组项目的时间---------2-----------' || VAR_QUANTITY);
                END IF;
              END IF;

              /*取得休假时间：标准申请休假时间-申请时间与实际打卡时间的交集*/
              --                  VAR_QUANTITY := VAR_QUANTITY - Ar_Get_Crosstime(VAR_TEMP_INTIME,VAR_TEMP_OUTTIME,
              --                                                    NVL(VAR_INTIME,VAR_SHIFTFROMTIME),
              --                                                    NVL(VAR_OUTTIME,VAR_SHIFTTOTIME)
              --                                               )*24*60;

            END IF;

          END IF;

        END IF;

        /*更新休假组项目的休假时间(保留真实的申请开始结束时间)*/
       /*   IF VAR_CPNY_ID = 'LGECH' AND AR_TEMP_LEAVEL_ROW.APPLY_TYPE ='16415' THEN
              VAR_QUANTITY := 60 ;
               -- DBMS_OUTPUT.PUT_LINE('哺乳假' || AR_TEMP_LEAVEL_ROW. );
             END IF;
       */
        UPDATE AR_DETAIL_LASTMONTH_TEMP
           SET QUANTITY = VAR_QUANTITY
         WHERE NO = AR_TEMP_LEAVEL_ROW.NO
           AND (QUANTITY = 0 OR QUANTITY IS NULL);

        /*休假累积时间*/
        IF VAR_LOG_LEVEL > 0 THEN
        DBMS_OUTPUT.PUT_LINE('XIUJIALEIJI_VAR_TEMP_QUANTITY:' || VAR_TEMP_QUANTITY);
        DBMS_OUTPUT.PUT_LINE('XIUJIALEIJI_VAR_QUANTITY:' || VAR_QUANTITY);
       END IF ;

       VAR_TEMP_QUANTITY := VAR_TEMP_QUANTITY + VAR_QUANTITY;

        IF VAR_LOG_LEVEL > 0 THEN
           DBMS_OUTPUT.PUT_LINE('XIUJIALEIJI_VAR_TEMP_QUANTITY:' || VAR_TEMP_QUANTITY);
           DBMS_OUTPUT.PUT_LINE('XIUJIALEIJI_VAR_QUANTITY:' || VAR_QUANTITY);
        END IF;

      END LOOP;
      IF VAR_LOG_LEVEL > 0 THEN
           DBMS_OUTPUT.PUT_LINE('-------------休假组循环结束--------------');
        END IF;
      /*休假项目组数据循环结束*/
      CLOSE CUR_AR_TEMP_LEAVEL;

      /*更新外层循环中的常规组项目的时间段(保留常规项目的真实开始结束时间)*/
      /*此处计算常规项目组数据 应根据具体ITEM_NO 重新计算时长*/
      /*
            SELECT SUM(((END_DAY_OFFSET +
                       TO_DATE(IN_AR_DATE_STR || ' ' ||
                                 TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                                 'YYYY/MM/DD HH24:mi:ss')) -
                       (BEGIN_DAY_OFFSET +
                       TO_DATE(IN_AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                                 'YYYY/MM/DD HH24:mi:ss'))) * 24)
              INTO VAR_SHIFTHOUR
              FROM AR_SHIFT020
             WHERE SHIFT_NO = AR_TEMP_NORMAL_ROW.SHIFT_NO
               AND ITEM_NO = AR_TEMP_NORMAL_ROW.ITEM_NO;
      */
      --计算时长

     /* SELECT NVL(SUM((TO_TIME - FROM_TIME) * 24), 0)
        INTO VAR_SHIFTHOUR
        FROM AR_DETAIL_LASTMONTH_TEMP;*/
      --班次时间长度四舍五入一下
      --VAR_SHIFTHOUR := round(VAR_SHIFTHOUR,3);

        UPDATE AR_DETAIL_LASTMONTH_TEMP
                 SET QUANTITY = VAR_SHIFTHOUR * 60  - VAR_TEMP_QUANTITY --  应工作时间 - 休假累计时间
               WHERE NO = AR_TEMP_NORMAL_ROW.NO;



      SELECT QUANTITY
        INTO V_test_data_ssHr2
        FROM AR_DETAIL_LASTMONTH_TEMP
       WHERE NO = AR_TEMP_NORMAL_ROW.NO;

       IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('---常规项目扣除休假时间后的长度---:' || V_test_data_ssHr2);
          DBMS_OUTPUT.PUT_LINE('AR_TEMP_NORMAL_ROW.NO:' || AR_TEMP_NORMAL_ROW.NO);
          DBMS_OUTPUT.PUT_LINE('AR_TEMP_NORMAL_ROW.FROM_TIME:' || TO_CHAR(AR_TEMP_NORMAL_ROW.FROM_TIME,'YYY-MM-DD HH24:MI:SS'));
          DBMS_OUTPUT.PUT_LINE('AR_TEMP_NORMAL_ROW.TO_TIME:' || TO_CHAR(AR_TEMP_NORMAL_ROW.TO_TIME,'YYY-MM-DD HH24:MI:SS'));
          DBMS_OUTPUT.PUT_LINE('------班次时间长度------:' || VAR_SHIFTHOUR);
          DBMS_OUTPUT.PUT_LINE('------休假累计时间长度---------:' || VAR_TEMP_QUANTITY);
          DBMS_OUTPUT.PUT_LINE('-----应工作时间 - 休假累计时间-----:' || TO_CHAR(VAR_SHIFTHOUR * 60 - VAR_TEMP_QUANTITY));
       END IF;
    END LOOP;
--- DBMS_OUTPUT.PUT_LINE('---9--- '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 * 1000 + 0.005, 2) ||  ' 秒. ');

    /*常规项目组循环结束*/
    CLOSE CUR_AR_TEMP_NORMAL;

      IF  VAR_CPNY_ID  in ( 'LGECH','LGETR','LGEHN','LGEHZ','LGEQA','LGEKS')  --哺乳假更新时长
          THEN
              SELECT COUNT(PERSON_ID) INTO VAR_PURUJIA_CNT FROM AR_DETAIL_LASTMONTH_TEMP WHERE AR_DATE_STR = IN_AR_DATE_STR
                        AND  PERSON_ID = IN_PERSON_ID
                        AND  ITEM_NO = '141462';
          if VAR_PURUJIA_CNT > 0  then
                /*   218111           早晚总共不超过1小时
                     218109           早晚总共不超过2小时
                     218110           早晚总共不超过3小时
                  */
             SELECT DETAIL_TYPE  INTO VAR_DETAIL_TYPE FROM  AR_DETAIL_LASTMONTH_TEMP WHERE AR_DATE_STR = IN_AR_DATE_STR
                        AND  PERSON_ID = IN_PERSON_ID
                        AND  ITEM_NO = '141462' AND　ROWNUM= 1 ;
	           -- DBMS_OUTPUT.PUT_LINE(' VAR_DETAIL_TYPE' || VAR_DETAIL_TYPE );

             if VAR_DETAIL_TYPE ='218109' then
	                 VAR_PURUJIA_QUANTITY := 2;
             elsif VAR_DETAIL_TYPE ='218110' then
	                 VAR_PURUJIA_QUANTITY := 3 ;
             else
                   VAR_PURUJIA_QUANTITY := 1 ;
             end if;
              UPDATE AR_DETAIL_LASTMONTH_TEMP
                 SET QUANTITY =  60 * VAR_PURUJIA_QUANTITY
               WHERE     AR_DATE_STR = IN_AR_DATE_STR
                        AND  PERSON_ID = IN_PERSON_ID
                        AND  ITEM_NO = '141462';
           end if;
      end if  ;
    ----------------计算旷工开始----------------
        ---没卡 插入旷工
        UPDATE AR_DETAIL_LASTMONTH_TEMP
         SET ITEM_NO  = VAR_FINAL_ITEM_ABSENT,
             QUANTITY = GET_AR_SHIFT_LENGTH(VAR_SHIFTNO) * 60 -
                        VAR_TEMP_QUANTITY
       WHERE ITEM_NO = VAR_FINAL_ITEM_NORMAL
         AND (FROM_TIME IS NULL OR TO_TIME IS NULL);
 if VAR_CPNY_ID  in ( 'LGECH','LGETR','LGEHN','LGEHZ','LGEQA','LGEKS')  then  --1小时固定
  SELECT COUNT(*)
      INTO VAR_COUNT
      FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B
     WHERE A.PERSON_ID = IN_PERSON_ID
       AND A.AR_DATE_STR = IN_AR_DATE_STR
       AND A.ITEM_NO = B.ITEM_NO
      AND B.ITEM_GROUP_CODE IN ('1431')
       AND A.ITEM_NO <> '141462' ;
 else
     ----哺乳家和年假等方式同样处理
    SELECT COUNT(*)
      INTO VAR_COUNT
      FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B
     WHERE A.PERSON_ID = IN_PERSON_ID
       AND A.AR_DATE_STR = IN_AR_DATE_STR
       AND A.ITEM_NO = B.ITEM_NO
      AND B.ITEM_GROUP_CODE IN ('1431');

 end if ;

  --  DBMS_OUTPUT.PUT_LINE(' 旷工当天有没有休假 '||VAR_COUNT);
       IF VAR_COUNT = 0 THEN ---没有休假 插入旷工的方式
    ---有卡 根据是时段插入旷工
  --循环班次时间段 计算每段时间的旷工
    OPEN CUR_SHIFTNORMAL;
    LOOP
      FETCH CUR_SHIFTNORMAL
        INTO SHIFTNORMAL_ROW;

      EXIT WHEN CUR_SHIFTNORMAL%NOTFOUND;
  --   DBMS_OUTPUT.PUT_LINE('  循环班次时间段 计算每段时间的旷工 ');
  --   DBMS_OUTPUT.PUT_LINE('SHIFTNORMAL_ROW.SHIFT_START ' ||TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START, 'YYYY-MM-DD HH24:MI'));
  --   DBMS_OUTPUT.PUT_LINE('SHIFTNORMAL_ROW.SHIFT_END ' || TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END, 'YYYY-MM-DD HH24:MI'));

      INSERT INTO AR_DETAIL_LASTMONTH_TEMP
          (NO,
           PERSON_ID,
           ITEM_NO,
           FROM_TIME,
           TO_TIME,
           SHIFT_NO,
           AR_DATE_STR,
           AR_MONTH_STR,
           QUANTITY,
           LOCK_YN,
           DATE_TYPE,
           CREATE_DATE,
           UNIT,
           ITEM_TYPE)
          SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                 A.PERSON_ID,
                 VAR_FINAL_ITEM_ABSENT,
                 SHIFTNORMAL_ROW.SHIFT_START,
                  SHIFTNORMAL_ROW.SHIFT_END,
                 A.SHIFT_NO,
                 A.AR_DATE_STR,
                 A.AR_MONTH_STR,
                 ( SHIFTNORMAL_ROW.SHIFT_END -
                    SHIFTNORMAL_ROW.SHIFT_START
                     ) * 24 * 60,

                 'N',
                 A.DATE_TYPE,
                 SYSDATE,
                 (SELECT MAX(AR_ITEM_PARAM.UNIT)
                    FROM AR_ITEM, AR_ITEM_PARAM
                   WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                     AND AR_ITEM.ITEM_NO = VAR_FINAL_ITEM_ABSENT
                     AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID) AS UNIT,
                 3
            FROM AR_DETAIL_LASTMONTH_TEMP A
           WHERE A.ITEM_NO = VAR_FINAL_ITEM_NORMAL
             AND  A.FROM_TIME IS NOT NULL
             AND A.TO_TIME IS NOT NULL
             AND (
                 ( TO_DATE(TO_CHAR(A.FROM_TIME, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')  >=
                  TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END , 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')        )
             or ( TO_DATE(TO_CHAR(A.TO_TIME, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')  <=
                  TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START , 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')        )
                   )
                 ;

          END LOOP;
    CLOSE CUR_SHIFTNORMAL;

  ELSE    ---有休假 插入旷工的方式
 --  insert into AR_DETAIL_LASTMONTH_TEMP_temp   select * from AR_DETAIL_LASTMONTH_TEMP;
 ----------
 if VAR_CPNY_ID  in ( 'LGECH','LGETR','LGEHN','LGEHZ','LGEQA','LGEKS')  then  --1小时固定

   SELECT  A.FROM_TIME ,A.TO_TIME
   into VAR_XIUJIA_FROMTIME,VAR_XIUJIA_TOTIME
             FROM AR_DETAIL_LASTMONTH_TEMP A ,AR_ITEM B
           WHERE A.ITEM_NO = B.ITEM_NO
             AND B.ITEM_GROUP_CODE IN ('1431')
             AND A.ITEM_NO <> '141462'
             AND A.PERSON_ID=IN_PERSON_ID AND A.AR_DATE_STR=IN_AR_DATE_STR
             and rownum=1;
   else
       ----哺乳家和年假等方式同样处理
    SELECT  A.FROM_TIME ,A.TO_TIME
     into VAR_XIUJIA_FROMTIME,VAR_XIUJIA_TOTIME
             FROM AR_DETAIL_LASTMONTH_TEMP A ,AR_ITEM B
           WHERE A.ITEM_NO = B.ITEM_NO
             AND B.ITEM_GROUP_CODE IN ('1431')
             AND A.PERSON_ID=IN_PERSON_ID AND A.AR_DATE_STR=IN_AR_DATE_STR
             and rownum=1;
 end if;
 ---DBMS_OUTPUT.PUT_LINE('VAR_XIUJIA_FROMTIME ' ||TO_CHAR(VAR_XIUJIA_FROMTIME, 'YYYY-MM-DD HH24:MI'));
--- DBMS_OUTPUT.PUT_LINE('VAR_XIUJIA_TOTIME ' ||TO_CHAR(VAR_XIUJIA_TOTIME, 'YYYY-MM-DD HH24:MI'));
--- DBMS_OUTPUT.PUT_LINE('VAR_DEBUG ' ||VAR_DEBUG);

   SELECT   MIN(END_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:MI:SS'),'YYYY/MM/DD HH24:MI:SS')  ),
      MAX(BEGIN_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:MI:SS'), 'YYYY/MM/DD HH24:MI:SS')  )
      into VAR_WUXIU_FROMTIME, VAR_WUXIU_TOTIME
      FROM AR_SHIFT020
     WHERE SHIFT_NO = VAR_SHIFTNO ; ---取得午休时间
---DBMS_OUTPUT.PUT_LINE('VAR_WUXIU_FROMTIME ' ||TO_CHAR(VAR_WUXIU_FROMTIME, 'YYYY-MM-DD HH24:MI'));
 ---DBMS_OUTPUT.PUT_LINE('VAR_WUXIU_TOTIME ' ||TO_CHAR(VAR_WUXIU_TOTIME, 'YYYY-MM-DD HH24:MI'));
     if VAR_XIUJIA_FROMTIME <= VAR_WUXIU_FROMTIME and VAR_XIUJIA_TOTIME >=VAR_WUXIU_TOTIME  then
	      --- DBMS_OUTPUT.PUT_LINE('跨中午的的休假');
        UPDATE AR_DETAIL_LASTMONTH_TEMP
         SET ITEM_NO  = VAR_FINAL_ITEM_ABSENT,
             QUANTITY = GET_AR_SHIFT_LENGTH(VAR_SHIFTNO) * 60 -
                        VAR_TEMP_QUANTITY
       WHERE ITEM_NO = VAR_FINAL_ITEM_NORMAL
         AND (FROM_TIME IS NULL OR TO_TIME IS NULL);

     else
       ------不跨中午的休假


    DELETE FROM  AR_DETAIL_LASTMONTH_TEMP P
         WHERE P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                  AND P.ITEM_NO = VAR_FINAL_ITEM_ABSENT;


      OPEN CUR_SHIFTNORMAL;
    LOOP
      FETCH CUR_SHIFTNORMAL
        INTO SHIFTNORMAL_ROW;

      EXIT WHEN CUR_SHIFTNORMAL%NOTFOUND;
 --  DBMS_OUTPUT.PUT_LINE('有休假 插入旷工SHIFTNORMAL_ROW.SHIFT_START ' ||TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START, 'YYYY-MM-DD HH24:MI'));
 --  DBMS_OUTPUT.PUT_LINE('有休假 插入旷工SHIFTNORMAL_ROW.SHIFT_END ' || TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END, 'YYYY-MM-DD HH24:MI'));
 --  DBMS_OUTPUT.PUT_LINE('VAR_XIUJIA_FROMTIME ' ||TO_CHAR(VAR_XIUJIA_FROMTIME, 'YYYY-MM-DD HH24:MI'));
  -- DBMS_OUTPUT.PUT_LINE('VAR_XIUJIA_TOTIME ' ||TO_CHAR(VAR_XIUJIA_TOTIME, 'YYYY-MM-DD HH24:MI'));

    IF    ( VAR_XIUJIA_FROMTIME > SHIFTNORMAL_ROW.SHIFT_START
       and VAR_XIUJIA_TOTIME <= SHIFTNORMAL_ROW.SHIFT_END
       )
      or(
        VAR_XIUJIA_FROMTIME >= SHIFTNORMAL_ROW.SHIFT_START
       and VAR_XIUJIA_TOTIME < SHIFTNORMAL_ROW.SHIFT_END
       )
      -- and  VAR_XIUJIA_FROMTIME between  SHIFTNORMAL_ROW.SHIFT_START and SHIFTNORMAL_ROW.SHIFT_END
      -- and  VAR_XIUJIA_TOTIME between  SHIFTNORMAL_ROW.SHIFT_START and SHIFTNORMAL_ROW.SHIFT_END
     then



	        INSERT INTO AR_DETAIL_LASTMONTH_TEMP
          (NO,
           PERSON_ID,
           ITEM_NO,
           FROM_TIME,
           TO_TIME,
           SHIFT_NO,
           AR_DATE_STR,
           AR_MONTH_STR,
           QUANTITY,
           LOCK_YN,
           DATE_TYPE,
           CREATE_DATE,
           UNIT,
           ITEM_TYPE)
          SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                 A.PERSON_ID,
                 VAR_FINAL_ITEM_ABSENT,
             case when VAR_XIUJIA_FROMTIME > SHIFTNORMAL_ROW.SHIFT_START
                  then SHIFTNORMAL_ROW.SHIFT_START else VAR_XIUJIA_FROMTIME end ,
             case when VAR_XIUJIA_toTIME < SHIFTNORMAL_ROW.SHIFT_END
                  then SHIFTNORMAL_ROW.SHIFT_END else VAR_XIUJIA_FROMTIME end ,
                 A.SHIFT_NO,
                 A.AR_DATE_STR,
                 A.AR_MONTH_STR,
                 (  SHIFTNORMAL_ROW.SHIFT_END -
                    SHIFTNORMAL_ROW.SHIFT_START
                     ) * 24 * 60 - VAR_TEMP_QUANTITY ,

                 'N',
                 A.DATE_TYPE,
                 SYSDATE,
                 (SELECT MAX(AR_ITEM_PARAM.UNIT)
                    FROM AR_ITEM, AR_ITEM_PARAM
                   WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                     AND AR_ITEM.ITEM_NO = VAR_FINAL_ITEM_ABSENT
                     AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID) AS UNIT,
                 3
             FROM AR_DETAIL_LASTMONTH_TEMP A ,AR_ITEM B
           WHERE A.ITEM_NO = B.ITEM_NO
             AND B.ITEM_GROUP_CODE IN ('1431')
             AND A.ITEM_NO <> '141462'
             AND ( VAR_INTIME IS  NULL  OR VAR_OUTTIME IS  NULL )
             ;

     else


      INSERT INTO AR_DETAIL_LASTMONTH_TEMP
          (NO,
           PERSON_ID,
           ITEM_NO,
           FROM_TIME,
           TO_TIME,
           SHIFT_NO,
           AR_DATE_STR,
           AR_MONTH_STR,
           QUANTITY,
           LOCK_YN,
           DATE_TYPE,
           CREATE_DATE,
           UNIT,
           ITEM_TYPE)
          SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                 A.PERSON_ID,
                 VAR_FINAL_ITEM_ABSENT,
                 SHIFTNORMAL_ROW.SHIFT_START,
                 SHIFTNORMAL_ROW.SHIFT_END,
                 A.SHIFT_NO,
                 A.AR_DATE_STR,
                 A.AR_MONTH_STR,
                 (  SHIFTNORMAL_ROW.SHIFT_END -
                    SHIFTNORMAL_ROW.SHIFT_START
                     ) * 24 * 60,

                 'N',
                 A.DATE_TYPE,
                 SYSDATE,
                 (SELECT MAX(AR_ITEM_PARAM.UNIT)
                    FROM AR_ITEM, AR_ITEM_PARAM
                   WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                     AND AR_ITEM.ITEM_NO = VAR_FINAL_ITEM_ABSENT
                     AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID) AS UNIT,
                 3
             FROM AR_DETAIL_LASTMONTH_TEMP A ,AR_ITEM B
           WHERE A.ITEM_NO = B.ITEM_NO
             AND B.ITEM_GROUP_CODE IN ('1431')
             AND A.ITEM_NO <> '141462'
             AND ( VAR_INTIME IS  NULL  OR VAR_OUTTIME IS  NULL )
             AND (
                 ( TO_DATE(TO_CHAR(A.FROM_TIME, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')  >
                  TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END , 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')        )
              OR ( TO_DATE(TO_CHAR(A.TO_TIME, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')  <
                  TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START , 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')        )
                   )

                AND ( SELECT  COUNT( C.PERSON_ID)
                     FROM AR_DETAIL_LASTMONTH_TEMP C ,AR_ITEM D
                     WHERE C.ITEM_NO = D.ITEM_NO
                     AND C.PERSON_ID=IN_PERSON_ID AND C.AR_DATE_STR=IN_AR_DATE_STR
                     AND D.ITEM_GROUP_CODE IN ('1431')
                     AND C.ITEM_NO <> '141462'
                     AND (
                         ( TO_DATE(TO_CHAR(C.FROM_TIME, 'YYYY-MM-DD HH24:MI'),
                                 'YYYY-MM-DD HH24:MI')  <=
                          TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END , 'YYYY-MM-DD HH24:MI'),
                                 'YYYY-MM-DD HH24:MI')        )
                      OR ( TO_DATE(TO_CHAR(C.TO_TIME, 'YYYY-MM-DD HH24:MI'),
                                 'YYYY-MM-DD HH24:MI')  >=
                          TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START , 'YYYY-MM-DD HH24:MI'),
                                 'YYYY-MM-DD HH24:MI')        )
                           )

                    ) = 1
                 ;
             end if;
          END LOOP;
      CLOSE CUR_SHIFTNORMAL;
    end if;


 END IF ;

----DBMS_OUTPUT.PUT_LINE('---10--- '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 * 1000 + 0.005, 2) ||  ' 秒. ');

  ----------------计算旷工结束----------------

    /*删除旷工时间为0的记录*/
    DELETE FROM AR_DETAIL_LASTMONTH_TEMP
     WHERE ITEM_NO IN (VAR_FINAL_ITEM_ABSENT, VAR_FINAL_ITEM_LOUSHUAKA,
            VAR_FINAL_ITEM_LOUSHUAKA_TWO)
       AND QUANTITY <= 0;

    /*更新所有开始结束时间为空的"休息"项目时间*/
    UPDATE AR_DETAIL_LASTMONTH_TEMP
   SET FROM_TIME  = VAR_SHIFTFROMTIME,
      TO_TIME  = VAR_SHIFTTOTIME
   --    SET FROM_TIME = TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME, 'YYYY-MM-DD') ||
     --                          '08:30',
     --                          'YYYY-MM-DD HH24:MI'),
     --      TO_TIME   = TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME, 'YYYY-MM-DD') ||
       --                        '17:30',
        --                       'YYYY-MM-DD HH24:MI')
     WHERE ITEM_NO = VAR_FINAL_ITEM_HOLIDAY;
    --   AND FROM_TIME IS NULL
     --  AND TO_TIME IS NULL;

    /******************************************************取得迟到、早退时间************************************/

    /*取得当前员工在临时表中的休假记录数*/
    SELECT COUNT(*), MIN(FROM_TIME), MAX(TO_TIME), SUM(QUANTITY)
      INTO VAR_COUNT, VAR_TEMP_INTIME, VAR_TEMP_OUTTIME, VAR_TEMP_QUANTITY
      FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B
     WHERE A.PERSON_ID = IN_PERSON_ID
       AND A.AR_DATE_STR = IN_AR_DATE_STR
       AND A.ITEM_NO = B.ITEM_NO
       AND ( B.ITEM_GROUP_CODE IN ('1431') or B.ITEM_NO IN (VAR_FINAL_ITEM_ABSENT) )
       AND A.ITEM_NO <> '141462' ;

    IF VAR_LOG_LEVEL > 0 THEN
      DBMS_OUTPUT.PUT_LINE('循环班次时间段 计算每段时间的迟到早退前 临时表中休假记录数: ' || TO_CHAR(VAR_COUNT));
    END IF;

    /*循环班次时间段 计算每段时间的迟到早退*/
    OPEN CUR_SHIFTNORMAL;
    LOOP
      FETCH CUR_SHIFTNORMAL
        INTO SHIFTNORMAL_ROW;

      EXIT WHEN CUR_SHIFTNORMAL%NOTFOUND;

      /*存在休假记录*/
      IF VAR_COUNT > 0 THEN
         IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('---迟到、早退存在休假记录---: ' || TO_CHAR(VAR_COUNT));
        END IF;
        /*取得迟到记录置于临时表中*/

        INSERT INTO AR_DETAIL_LASTMONTH_TEMP
          (NO,
           PERSON_ID,
           ITEM_NO,
           FROM_TIME,
           TO_TIME,
           SHIFT_NO,
           AR_DATE_STR,
           AR_MONTH_STR,
           QUANTITY,
           LOCK_YN,
           DATE_TYPE,
           CREATE_DATE,
           UNIT,
           ITEM_TYPE)
          SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                 A.PERSON_ID,
                 VAR_FINAL_ITEM_TARDINESS,
                 SHIFTNORMAL_ROW.SHIFT_START,
                 A.FROM_TIME,
                 A.SHIFT_NO,
                 A.AR_DATE_STR,
                 A.AR_MONTH_STR,
                 GET_AR_CROSSTIME_BUJIMIAO( case when  SHIFTNORMAL_ROW.SHIFT_START >  VAR_TEMP_OUTTIME
                                               then SHIFTNORMAL_ROW.SHIFT_START else VAR_TEMP_OUTTIME end  -- VAR_TEMP_OUTTIME
                                    ,
                                  SHIFTNORMAL_ROW.SHIFT_END,
                                  VAR_SHIFTFROMTIME,
                                  A.FROM_TIME
                                  ) * 24 * 60,
                 'N',
                 A.DATE_TYPE,
                 SYSDATE,
                 (SELECT AR_ITEM_PARAM.UNIT
                    FROM AR_ITEM, AR_ITEM_PARAM
                   WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                     AND AR_ITEM.ITEM_NO = VAR_FINAL_ITEM_TARDINESS
                     AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID) AS UNIT,
                 3
            FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM_PARAM B, AR_ITEM C
           WHERE A.ITEM_NO = VAR_FINAL_ITEM_NORMAL
       --      AND TO_DATE(TO_CHAR(A.FROM_TIME, 'YYYY-MM-DD HH24:MI'),
       --                  'YYYY-MM-DD HH24:MI') >
       --          TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME, 'YYYY-MM-DD HH24:MI'),
        --                 'YYYY-MM-DD HH24:MI')
             AND B.CPNY_ID = VAR_CPNY_ID
             AND A.ITEM_NO = B.ITEM_NO
             AND A.ITEM_NO = C.ITEM_NO
                /*
                AND B.GROUP_NO = CASE (SELECT COUNT (*)
                                         FROM AR_ITEM_PARAM AIP
                                        WHERE AIP.ITEM_NO = A.ITEM_NO
                                          AND AIP.GROUP_NO = VAR_GROUPNO
                                          AND AIP.CPNY_ID = VAR_CPNY_ID)
                                    WHEN 1
                                       THEN VAR_GROUPNO
                                    ELSE 'constant'
                                 END
                */
             AND B.GROUP_NO =
                 (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                    FROM AR_ITEM_PARAM AIP
                   WHERE AIP.ITEM_NO = B.ITEM_NO
                     AND AIP.GROUP_NO = VAR_GROUPNO
                     AND AIP.CPNY_ID = VAR_CPNY_ID)

              AND (  A.FROM_TIME >  VAR_TEMP_OUTTIME OR A.FROM_TIME >  VAR_SHIFTFROMTIME  )
              AND (  A.FROM_TIME BETWEEN  SHIFTNORMAL_ROW.SHIFT_START AND SHIFTNORMAL_ROW.SHIFT_END )
              AND (  A.FROM_TIME NOT  BETWEEN VAR_TEMP_INTIME AND VAR_TEMP_OUTTIME )
              AND (  A.FROM_TIME <> SHIFTNORMAL_ROW.SHIFT_END )--此句适用于两端班次并且时间相连
              and   A.Person_Id= IN_PERSON_ID and A.AR_DATE_STR=IN_AR_DATE_STR

             ; /*进门刷卡时间大于  休假和应班次的开始时间
                 刷卡时间当前上班时间段
                 进门刷卡时间 不在休假时间段
                 */
         IF VAR_LOG_LEVEL > 0 THEN
           DBMS_OUTPUT.PUT_LINE('~迟dao-标准上班时间SHIFTNORMAL_ROW.SHIFT_START ' ||TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START, 'YYYY-MM-DD HH24:MI'));
           DBMS_OUTPUT.PUT_LINE('~迟dao-标准下班时间SHIFTNORMAL_ROW.SHIFT_END ' || TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END, 'YYYY-MM-DD HH24:MI'));
           DBMS_OUTPUT.PUT_LINE('~迟dao-VAR_SHIFTFROMTIME ' || TO_CHAR(VAR_SHIFTFROMTIME, 'YYYY-MM-DD HH24:MI') );
           DBMS_OUTPUT.PUT_LINE('~迟dao-VAR_SHIFTTOTIME ' || TO_CHAR(VAR_SHIFTTOTIME, 'YYYY-MM-DD HH24:MI') );
           DBMS_OUTPUT.PUT_LINE('~迟dao-VAR_TEMP_INTIME ' || TO_CHAR(VAR_TEMP_INTIME, 'YYYY-MM-DD HH24:MI') );
           DBMS_OUTPUT.PUT_LINE('~迟dao-VAR_TEMP_OUTTIME '|| TO_CHAR(VAR_TEMP_OUTTIME, 'YYYY-MM-DD HH24:MI') );
         END IF;
        /*取得早退记录置于临时表中*/
        INSERT INTO AR_DETAIL_LASTMONTH_TEMP
          (NO,
           PERSON_ID,
           ITEM_NO,
           FROM_TIME,
           TO_TIME,
           SHIFT_NO,
           AR_DATE_STR,
           AR_MONTH_STR,
           QUANTITY,
           LOCK_YN,
           DATE_TYPE,
           CREATE_DATE,
           UNIT,
           ITEM_TYPE)
          SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                 A.PERSON_ID,
                 VAR_FINAL_ITEM_TRUANCY,
                 A.TO_TIME,
                 case when  SHIFTNORMAL_ROW.SHIFT_END =  VAR_TEMP_OUTTIME
                                               then VAR_TEMP_INTIME else SHIFTNORMAL_ROW.SHIFT_END end , -- VAR_TEMP_OUTTIME

                 A.SHIFT_NO,
                 A.AR_DATE_STR,
                 A.AR_MONTH_STR,
                 GET_AR_CROSSTIME_BUJIMIAO(SHIFTNORMAL_ROW.SHIFT_START,
                                  SHIFTNORMAL_ROW.SHIFT_END,
                                  A.TO_TIME,
                                  VAR_TEMP_INTIME   ---  VAR_SHIFTTOTIME
                                  ) * 24 * 60,
                 'N',
                 A.DATE_TYPE,
                 SYSDATE,
                 (SELECT AR_ITEM_PARAM.UNIT
                    FROM AR_ITEM, AR_ITEM_PARAM
                   WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                     AND AR_ITEM.ITEM_NO = VAR_FINAL_ITEM_TRUANCY
                     AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID) AS UNIT,
                 3
            FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM_PARAM B, AR_ITEM C
           WHERE A.ITEM_NO = VAR_FINAL_ITEM_NORMAL
             --AND TO_DATE(TO_CHAR(A.TO_TIME, 'YYYY-MM-DD HH24:MI'),
             ---          'YYYY-MM-DD HH24:MI') <
             ---   TO_DATE(TO_CHAR(VAR_SHIFTTOTIME, 'YYYY-MM-DD HH24:MI'),
             --            'YYYY-MM-DD HH24:MI')
             AND B.CPNY_ID = VAR_CPNY_ID
             AND A.ITEM_NO = B.ITEM_NO
             AND A.ITEM_NO = C.ITEM_NO
                /*
                AND B.GROUP_NO = CASE (SELECT COUNT (*)
                                         FROM AR_ITEM_PARAM AIP
                                        WHERE AIP.ITEM_NO = A.ITEM_NO
                                          AND AIP.GROUP_NO = VAR_GROUPNO
                                          AND AIP.CPNY_ID = VAR_CPNY_ID)
                                    WHEN 1
                                       THEN VAR_GROUPNO
                                    ELSE 'constant'
                                 END
                */
             AND B.GROUP_NO =
                 (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                    FROM AR_ITEM_PARAM AIP
                   WHERE AIP.ITEM_NO = B.ITEM_NO
                     AND AIP.GROUP_NO = VAR_GROUPNO
                     AND AIP.CPNY_ID = VAR_CPNY_ID)
                    -- AND (VAR_TEMP_OUTTIME < VAR_SHIFTTOTIME)
                      AND ( A.TO_TIME  < VAR_TEMP_OUTTIME OR  A.TO_TIME < VAR_SHIFTTOTIME )
                     AND (  A.TO_TIME BETWEEN  SHIFTNORMAL_ROW.SHIFT_START AND SHIFTNORMAL_ROW.SHIFT_END )
                      AND (  A.TO_TIME NOT  BETWEEN VAR_TEMP_INTIME AND VAR_TEMP_OUTTIME )
                      AND (  A.TO_TIME <>  SHIFTNORMAL_ROW.SHIFT_START   )--此句适用于两端班次并且时间相连
             and   A.Person_Id= IN_PERSON_ID and A.AR_DATE_STR=IN_AR_DATE_STR

                     ; /* 出门刷卡时间小于  休假和应班次的结束时间
                          刷卡时间当前上班时间段
                          出门刷卡时间 不在休假时间段
                        */


        /*无休假记录*/
      ELSE
        IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('---迟到早退 无休假记录---: ' || TO_CHAR(VAR_COUNT));
          DBMS_OUTPUT.PUT_LINE('SHIFTNORMAL_ROW.SHIFT_START ' || TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START, 'YYYY-MM-DD HH24:MI') );
          DBMS_OUTPUT.PUT_LINE('SHIFTNORMAL_ROW.SHIFT_END ' || TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END, 'YYYY-MM-DD HH24:MI') );
          DBMS_OUTPUT.PUT_LINE('VAR_SHIFTFROMTIME ' || TO_CHAR(VAR_SHIFTFROMTIME, 'YYYY-MM-DD HH24:MI') );
          DBMS_OUTPUT.PUT_LINE('VAR_SHIFTTOTIME '|| TO_CHAR(VAR_SHIFTTOTIME, 'YYYY-MM-DD HH24:MI') );

        END IF;



        /*取得迟到记录置于临时表中*/
        INSERT INTO AR_DETAIL_LASTMONTH_TEMP
          (NO,
           PERSON_ID,
           ITEM_NO,
           FROM_TIME,
           TO_TIME,
           SHIFT_NO,
           AR_DATE_STR,
           AR_MONTH_STR,
           QUANTITY,
           LOCK_YN,
           DATE_TYPE,
           CREATE_DATE,
           UNIT,
           ITEM_TYPE)
          SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                 A.PERSON_ID,
                 VAR_FINAL_ITEM_TARDINESS,
                 SHIFTNORMAL_ROW.SHIFT_START,   --VAR_SHIFTFROMTIME
                 A.FROM_TIME,
                 A.SHIFT_NO,
                 A.AR_DATE_STR,
                 A.AR_MONTH_STR,
                 GET_AR_CROSSTIME_BUJIMIAO(SHIFTNORMAL_ROW.SHIFT_START,
                                  SHIFTNORMAL_ROW.SHIFT_END,
                                  SHIFTNORMAL_ROW.SHIFT_START,        --- VAR_SHIFTFROMTIME
                                  A.FROM_TIME) * 24 * 60,
                 'N',
                 A.DATE_TYPE,
                 SYSDATE,
                 (SELECT MAX(AR_ITEM_PARAM.UNIT)
                    FROM AR_ITEM, AR_ITEM_PARAM
                   WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                     AND AR_ITEM.ITEM_NO = VAR_FINAL_ITEM_TARDINESS
                     AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID) AS UNIT,
                 3
            FROM AR_DETAIL_LASTMONTH_TEMP A
           WHERE A.ITEM_NO = VAR_FINAL_ITEM_NORMAL
             AND TO_DATE(TO_CHAR(A.FROM_TIME, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI') >
                 TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START, 'YYYY-MM-DD HH24:MI'),--VAR_SHIFTFROMTIME
                         'YYYY-MM-DD HH24:MI')
                AND ( TO_DATE(TO_CHAR(A.FROM_TIME, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI') BETWEEN
                 TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI') AND
                  TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END , 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')        )
                  and   A.Person_Id= IN_PERSON_ID and A.AR_DATE_STR=IN_AR_DATE_STR

                          ;



        /*取得早退记录置于临时表中*/
        INSERT INTO AR_DETAIL_LASTMONTH_TEMP
          (NO,
           PERSON_ID,
           ITEM_NO,
           FROM_TIME,
           TO_TIME,
           SHIFT_NO,
           AR_DATE_STR,
           AR_MONTH_STR,
           QUANTITY,
           LOCK_YN,
           DATE_TYPE,
           CREATE_DATE,
           UNIT,
           ITEM_TYPE)
          SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                 A.PERSON_ID,
                 VAR_FINAL_ITEM_TRUANCY,
                 A.TO_TIME,
                 SHIFTNORMAL_ROW.SHIFT_END ,--VAR_SHIFTTOTIME  SHIFTNORMAL_ROW.SHIFT_END
                 A.SHIFT_NO,
                 A.AR_DATE_STR,
                 A.AR_MONTH_STR,
                 GET_AR_CROSSTIME_BUJIMIAO(SHIFTNORMAL_ROW.SHIFT_START,
                                  SHIFTNORMAL_ROW.SHIFT_END,
                                  A.TO_TIME,
                                  SHIFTNORMAL_ROW.SHIFT_END ) * 24 * 60,   --VAR_SHIFTTOTIME  SHIFTNORMAL_ROW.SHIFT_END
                 'N',
                 A.DATE_TYPE,
                 SYSDATE,
                 (SELECT AR_ITEM_PARAM.UNIT
                    FROM AR_ITEM, AR_ITEM_PARAM
                   WHERE AR_ITEM.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
                     AND AR_ITEM.ITEM_NO = VAR_FINAL_ITEM_TRUANCY
                     AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID) AS UNIT,
                 3
            FROM AR_DETAIL_LASTMONTH_TEMP A
           WHERE A.ITEM_NO = VAR_FINAL_ITEM_NORMAL
             AND TO_DATE(TO_CHAR(A.TO_TIME, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI') <
                 TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END, 'YYYY-MM-DD HH24:MI'),--VAR_SHIFTTOTIME
                         'YYYY-MM-DD HH24:MI')
              AND ( TO_DATE(TO_CHAR(A.TO_TIME, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI') BETWEEN
                 TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_START, 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI') AND
                  TO_DATE(TO_CHAR(SHIFTNORMAL_ROW.SHIFT_END , 'YYYY-MM-DD HH24:MI'),
                         'YYYY-MM-DD HH24:MI')        )
              and   A.Person_Id= IN_PERSON_ID and A.AR_DATE_STR=IN_AR_DATE_STR

                         ;


      END IF;

    END LOOP;
    CLOSE CUR_SHIFTNORMAL;

  END;
----DBMS_OUTPUT.PUT_LINE('---11--- '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 * 1000 + 0.005, 2) ||  ' 秒. ');

  /*取得当前员工在记录处理后临时表中的记录数*/
  SELECT COUNT(*)
    INTO VAR_COUNT
    FROM AR_DETAIL_LASTMONTH_TEMP
   WHERE PERSON_ID = IN_PERSON_ID
     AND AR_DATE_STR = IN_AR_DATE_STR;

  IF VAR_LOG_LEVEL > 0 THEN
    DBMS_OUTPUT.PUT_LINE('处理后临时记录数: ' || TO_CHAR(VAR_COUNT));
  END IF;




  /**************************************处理临时表中记录结束****************************************/

  /***************************************汇总临时表中信息开始***************************************/

  /*汇总临时表数据插入临时表, LOCK_YN='Y' 为标示*/
  INSERT INTO AR_DETAIL_LASTMONTH_TEMP
    (NO,
     PERSON_ID,
     ITEM_NO,
     FROM_TIME,
     TO_TIME,
     SHIFT_NO,
     AR_DATE_STR,
     AR_MONTH_STR,
     QUANTITY,
     LOCK_YN,
     DATE_TYPE,
     CREATE_DATE,
     UNIT)
    SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
           PERSON_ID,
           ITEM_NO,
           FROM_TIME,
           TO_TIME,
           SHIFT_NO,
           AR_DATE_STR,
           AR_MONTH_STR,
           QUANTITY,
           'Y',
           DATE_TYPE,
           SYSDATE,
           UNIT
      FROM (SELECT PERSON_ID,
                   ITEM_NO,
                   MIN(FROM_TIME) FROM_TIME,
                   MAX(TO_TIME) TO_TIME,
                   MAX(SHIFT_NO) AS SHIFT_NO,
                   AR_DATE_STR,
                   MAX(AR_MONTH_STR) AS AR_MONTH_STR,
                   SUM(QUANTITY) QUANTITY,
                   MAX(DATE_TYPE) AS DATE_TYPE,
                   MAX(UNIT) AS UNIT
              FROM AR_DETAIL_LASTMONTH_TEMP where     Person_Id= IN_PERSON_ID and  AR_DATE_STR=IN_AR_DATE_STR

             GROUP BY PERSON_ID, ITEM_NO, AR_DATE_STR) where        Person_Id= IN_PERSON_ID and  AR_DATE_STR=IN_AR_DATE_STR
                    ;



  /*清除临时表的数据*/
  ---EXECUTE IMMEDIATE 'DELETE AR_DETAIL_LASTMONTH_TEMP WHERE LOCK_YN = ''N'' ';
  EXECUTE IMMEDIATE 'DELETE  AR_DETAIL_LASTMONTH_TEMP WHERE LOCK_YN = ''N'' AND  PERSON_ID = :IN_PERSON_ID '
    USING   IN_PERSON_ID;


 /*  IF VAR_CPNY_ID='LGETA' THEN
      --加班 扣除时间 和 更新 显示时间段
     --- AR_CHIDAOZAOTUI_LGETA_CAL(IN_PERSON_ID,IN_AR_DATE_STR,VAR_AR_MONTH_STR,VAR_DATETYPE,VAR_SHIFTNO) ;
       AR_WEEKEND_OT_LGETA_CAL(IN_PERSON_ID  , IN_AR_DATE_STR , VAR_INTIME ,VAR_OUTTIME ,VAR_CPNY_ID );
   END  IF;
 */

   IF VAR_CPNY_ID='LGECH' AND VAR_SHIFTNO IN ('298999','299000','299001','299002','299006','299007')THEN ---售后班次
      --SVC 平日加班自动计算

       DELETE FROM  AR_DETAIL_LASTMONTH_TEMP WHERE PERSON_ID=IN_PERSON_ID AND  ITEM_NO='141444' AND AR_DATE_STR=IN_AR_DATE_STR ;

      AR_SVC_AUTO_OT_LASTMONTH(IN_PERSON_ID ,  IN_AR_DATE_STR  ,
                                               VAR_OT_INTIME,
                                               VAR_OT_OUTTIME ,
                                               VAR_CPNY_ID  ,
                                               VAR_SHIFTNO  ,
                                               VAR_AR_MONTH_STR,
                                               VAR_DATETYPE
                           );
    END  IF;
    -- INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0
   ---生产法人 平日自动加班计算
    IF   ( VAR_CPNY_ID = 'LGETA'and  INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0 and VAR_EMP_TYPE_CODE in ('210467','211803','211292','211794','211802','211801') )
                 --- TA 的 专门职 实习生 临时职 技能职 特殊职 劳务工
      or ( VAR_CPNY_ID = 'LGEHN'and  INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0 and VAR_EMP_TYPE_CODE in ('211794','210745','211801' ))
                 -----LGEHN 技能职 和 劳务工 劳务工1
      or  ( VAR_CPNY_ID = 'LGEQA'and  INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0 and VAR_EMP_TYPE_CODE in ('210836','210835','211801' ))
                 -----LGEQA 现场职 和 别定职 劳务工
      or  ( VAR_CPNY_ID = 'LGEQD'and  INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0 and VAR_EMP_TYPE_CODE in ('211792','211794','211292' ))
                 -----LGEQD  管理职 技能职 临时职
      or  ( VAR_CPNY_ID = 'LGEYT'and  INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0 ) --and VAR_EMP_TYPE_CODE in ('211792','211794','211292' ))
                 ----- LGEYT  管理职 技能职 临时职(废)
                 ----- LGEYT 2015.3.18更改平日加班所有人都自动计算
      or  ( VAR_CPNY_ID = 'LGESY'and  INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0 and VAR_EMP_TYPE_CODE in ('211794','211801','211292' ))
                 -----LGESY   技能职  劳务工 临时职
       or  ( VAR_CPNY_ID = 'LGEHZ'and  INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0 and VAR_EMP_TYPE_CODE in ('211792' ))
             -----LGEHZ   事物职
        or  ( VAR_CPNY_ID = 'LGEQH'and  INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') = 0 and VAR_EMP_TYPE_CODE = '211794'and VAR_SHIFTNO ='218343' )
                 -----LGEQH  技能职   技能职常白班 自动算一小时
      THEN
         if   VAR_CPNY_ID <> 'LGEQH'   ---QH平日加班有申请 所以不删申请
            then
                DELETE FROM  AR_DETAIL_LASTMONTH_TEMP WHERE PERSON_ID=IN_PERSON_ID AND  ITEM_NO='141444' AND AR_DATE_STR=IN_AR_DATE_STR ;
         end if;

       AR_AUTO_PINRI_LASTMONTH(IN_PERSON_ID ,  IN_AR_DATE_STR  ,
                                               VAR_OT_INTIME,
                                               VAR_OT_OUTTIME ,
                                               VAR_CPNY_ID  ,
                                               VAR_SHIFTNO  ,
                                               VAR_AR_MONTH_STR,
                                               VAR_DATETYPE
                           );
     END  IF;
     ---- INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'休息') > 0
 /*  DBMS_OUTPUT.PUT_LINE('VAR_CPNY_ID' || VAR_CPNY_ID);
  DBMS_OUTPUT.PUT_LINE('VAR_SHIFTNO' ||  VAR_SHIFTNO );

  DBMS_OUTPUT.PUT_LINE('VAR_SHIFTNO' || instr( get_global_name(VAR_SHIFTNO,'zh'),'休息'));
  DBMS_OUTPUT.PUT_LINE('VAR_EMP_TYPE_CODE' || VAR_EMP_TYPE_CODE);
 */
   ---生产法人 周末并且当天是休息班次  法定 自动加班计算
    IF   ( VAR_CPNY_ID = 'LGETA'and     instr( get_global_name(VAR_SHIFTNO,'zh'),'休息') > 0  and VAR_EMP_TYPE_CODE in ('210467','211803','211292','211794','211802','211801') )
                 --- TA 的 专门职 实习生 临时职 技能职 特殊职 劳务工
       or ( VAR_CPNY_ID = 'LGEHN'and    instr( get_global_name(VAR_SHIFTNO,'zh'),'休息') > 0 and VAR_EMP_TYPE_CODE in ('211794','210745','211801' ))
                 -----LGEHN 技能职 和 劳务工 劳务工1
       or  ( VAR_CPNY_ID = 'LGEQA'and   instr( get_global_name(VAR_SHIFTNO,'zh'),'休息') > 0 and VAR_EMP_TYPE_CODE in ('210836','210835','211801' ))
                 -----LGEQA 现场职 和 别定职 劳务工
    THEN
     -- DBMS_OUTPUT.PUT_LINE('周末 法定 自动加班VAR_OT_INTIME: ' || TO_CHAR(VAR_OT_INTIME,'YYYY/MM/DD HH24:MI:SS'));
     --- DBMS_OUTPUT.PUT_LINE('周末 法定 自动加班VAR_OT_OUTTIME: ' || TO_CHAR(VAR_OT_OUTTIME,'YYYY/MM/DD HH24:MI:SS'));

     DELETE FROM  AR_DETAIL_LASTMONTH_TEMP WHERE PERSON_ID=IN_PERSON_ID AND  ITEM_NO IN ('141445','141446','217874','217875') AND AR_DATE_STR=IN_AR_DATE_STR ;



     if VAR_CPNY_ID = 'LGETA' then

           AR_AUTO_ZHOUMO_TA_LASTMONTH(IN_PERSON_ID ,  IN_AR_DATE_STR ,
                                               VAR_OT_INTIME  ,
                                               VAR_OT_OUTTIME ,
                                               VAR_CPNY_ID ,
                                               VAR_SHIFTNO ,
                                               VAR_AR_MONTH_STR ,
                                               VAR_DATETYPE
                           );

        else
        AR_AUTO_ZHOUMO_LASTMONTH  (IN_PERSON_ID ,  IN_AR_DATE_STR ,
                                               VAR_OT_INTIME  ,
                                               VAR_OT_OUTTIME ,
                                               VAR_CPNY_ID ,
                                               VAR_SHIFTNO ,
                                               VAR_AR_MONTH_STR ,
                                               VAR_DATETYPE
                           );

        end if;

     END  IF;


  /*根据考勤项目的最小单位，数量值格式化*/
  UPDATE AR_DETAIL_LASTMONTH_TEMP AR_DETAIL
     SET AR_DETAIL.QUANTITY = NVL((SELECT TRUNC(DECODE(AR_ITEM_PARAM.UNIT,
                                                      'DAY',
                                                      AR_DETAIL.QUANTITY / 8 / 60,
                                                      'HOUR',
                                                      AR_DETAIL.QUANTITY / 60,
                                                      'MINUTE',
                                                      AR_DETAIL.QUANTITY) -- 非加班项目四舍五入，加班项目取整
                                               / AR_ITEM_PARAM.UNIT_VALUE +
                                               DECODE(AR_ITEM.ITEM_GROUP_CODE,
                                                      '1433',
                                                      0,
                                                      0.5)) *
                                         AR_ITEM_PARAM.UNIT_VALUE
                                    FROM AR_ITEM_PARAM, AR_ITEM
                                   WHERE AR_DETAIL.ITEM_NO =
                                         AR_ITEM_PARAM.ITEM_NO
                                     AND AR_ITEM.ITEM_NO =
                                         AR_ITEM_PARAM.ITEM_NO
                                     AND AR_ITEM_PARAM.UNIT_VALUE IS NOT NULL
                                     AND AR_ITEM_PARAM.UNIT_VALUE <> 0
                                     AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID
                                        /*
                                        AND AR_ITEM_PARAM.GROUP_NO =
                                               CASE (SELECT COUNT (*)
                                                       FROM AR_ITEM_PARAM AIP
                                                      WHERE AIP.ITEM_NO = AR_DETAIL.ITEM_NO
                                                        AND AIP.GROUP_NO = VAR_GROUPNO
                                                        AND AIP.CPNY_ID = VAR_CPNY_ID)
                                                  WHEN 1
                                                     THEN VAR_GROUPNO
                                                  ELSE 'constant'
                                               END
                                         */
                                     AND AR_ITEM_PARAM.GROUP_NO =
                                         (SELECT DECODE(COUNT(*),
                                                        1,
                                                        VAR_GROUPNO,
                                                        'constant')
                                            FROM AR_ITEM_PARAM AIP
                                           WHERE AIP.ITEM_NO =
                                                 AR_DETAIL.ITEM_NO
                                             AND AIP.GROUP_NO = VAR_GROUPNO
                                             AND AIP.CPNY_ID = VAR_CPNY_ID)

                                  ),
                                  AR_DETAIL.QUANTITY)
   WHERE AR_DETAIL.PERSON_ID = IN_PERSON_ID
     AND AR_DETAIL.AR_DATE_STR = IN_AR_DATE_STR;



  /*清除小于考勤项目的最小值参数的记录*/
  UPDATE AR_DETAIL_LASTMONTH_TEMP AR_DETAIL
     SET AR_DETAIL.QUANTITY = 0
   WHERE AR_DETAIL.QUANTITY <
         (SELECT AR_ITEM_PARAM.MIN_VALUE
            FROM AR_ITEM_PARAM
           WHERE AR_DETAIL.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
             AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID
                /*
                AND AR_ITEM_PARAM.GROUP_NO =
                       CASE (SELECT COUNT (*)
                               FROM AR_ITEM_PARAM AIP
                              WHERE AIP.ITEM_NO = AR_DETAIL.ITEM_NO
                                AND AIP.GROUP_NO = VAR_GROUPNO
                                AND AIP.CPNY_ID = VAR_CPNY_ID)
                          WHEN 1
                             THEN VAR_GROUPNO
                          ELSE 'constant'
                       END
                */
             AND AR_ITEM_PARAM.GROUP_NO =
                 (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                    FROM AR_ITEM_PARAM AIP
                   WHERE AIP.ITEM_NO = AR_DETAIL.ITEM_NO
                     AND AIP.GROUP_NO = VAR_GROUPNO
                     AND AIP.CPNY_ID = VAR_CPNY_ID)

          )
     AND AR_DATE_STR = IN_AR_DATE_STR
     AND PERSON_ID = IN_PERSON_ID;



  /*删除不需要显示的“0值”记录*/
  DELETE FROM AR_DETAIL_LASTMONTH_TEMP AR_DETAIL
   WHERE QUANTITY = 0
     AND ITEM_NO IN (VAR_FINAL_ITEM_TARDINESS, VAR_FINAL_ITEM_TRUANCY)
     AND PERSON_ID = IN_PERSON_ID
     AND AR_DATE_STR = IN_AR_DATE_STR;

  /*更新大于考勤项目的最大值参数的记录*/
  UPDATE AR_DETAIL_LASTMONTH_TEMP AR_DETAIL
     SET AR_DETAIL.QUANTITY = (SELECT AR_ITEM_PARAM.MAX_VALUE
                                 FROM AR_ITEM_PARAM
                                WHERE AR_DETAIL.ITEM_NO =
                                      AR_ITEM_PARAM.ITEM_NO
                                  AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID
                                     /*
                                     AND AR_ITEM_PARAM.GROUP_NO =
                                            CASE (SELECT COUNT (*)
                                                    FROM AR_ITEM_PARAM AIP
                                                   WHERE AIP.ITEM_NO = AR_DETAIL.ITEM_NO
                                                     AND AIP.GROUP_NO = VAR_GROUPNO
                                                     AND AIP.CPNY_ID = VAR_CPNY_ID)
                                               WHEN 1
                                                  THEN VAR_GROUPNO
                                               ELSE 'constant'
                                            END
                                     */
                                  AND AR_ITEM_PARAM.GROUP_NO =
                                      (SELECT DECODE(COUNT(*),
                                                     1,
                                                     VAR_GROUPNO,
                                                     'constant')
                                         FROM AR_ITEM_PARAM AIP
                                        WHERE AIP.ITEM_NO = AR_DETAIL.ITEM_NO
                                          AND AIP.GROUP_NO = VAR_GROUPNO
                                          AND AIP.CPNY_ID = VAR_CPNY_ID)

                               )
   WHERE AR_DETAIL.QUANTITY >
         (SELECT AR_ITEM_PARAM.MAX_VALUE
            FROM AR_ITEM_PARAM
           WHERE AR_DETAIL.ITEM_NO = AR_ITEM_PARAM.ITEM_NO
             AND AR_ITEM_PARAM.CPNY_ID = VAR_CPNY_ID
                /*
                AND AR_ITEM_PARAM.GROUP_NO =
                       CASE (SELECT COUNT (*)
                               FROM AR_ITEM_PARAM AIP
                              WHERE AIP.ITEM_NO = AR_DETAIL.ITEM_NO
                                AND AIP.GROUP_NO = VAR_GROUPNO
                                AND AIP.CPNY_ID = VAR_CPNY_ID)
                          WHEN 1
                             THEN VAR_GROUPNO
                          ELSE 'constant'
                       END
                */
             AND AR_ITEM_PARAM.GROUP_NO =
                 (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                    FROM AR_ITEM_PARAM AIP
                   WHERE AIP.ITEM_NO = AR_DETAIL.ITEM_NO
                     AND AIP.GROUP_NO = VAR_GROUPNO
                     AND AIP.CPNY_ID = VAR_CPNY_ID)

          )
     AND AR_DETAIL.AR_DATE_STR = IN_AR_DATE_STR
     AND AR_DETAIL.PERSON_ID = IN_PERSON_ID;

     ---------当天是否有休假  无休假 更新正常出勤 抛出旷工小时数 --
     SELECT COUNT(*)
      INTO VAR_COUNT
      FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B
     WHERE A.PERSON_ID = IN_PERSON_ID
       AND A.AR_DATE_STR = IN_AR_DATE_STR
       AND A.ITEM_NO = B.ITEM_NO
      AND B.ITEM_GROUP_CODE IN ('1431')
      AND A.ITEM_NO <> '141462' ;

     IF VAR_COUNT = 0 THEN
       SELECT  COUNT(*),SUM(QUANTITY) INTO VAR_COUNT,VAR_QUANTITY FROM AR_DETAIL_LASTMONTH_TEMP A
               WHERE A.PERSON_ID = IN_PERSON_ID AND A.AR_DATE_STR = IN_AR_DATE_STR
                               AND A.ITEM_NO = VAR_FINAL_ITEM_ABSENT  ;
            IF  VAR_COUNT > 0 THEN
     ---   DBMS_OUTPUT.PUT_LINE(' 旷工小时数： ' ||TO_CHAR(VAR_QUANTITY) );

         UPDATE  AR_DETAIL_LASTMONTH_TEMP P SET P.QUANTITY= (P.QUANTITY-
                            VAR_QUANTITY )
                 WHERE P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                  AND P.ITEM_NO =VAR_FINAL_ITEM_NORMAL  ; --正常出勤
           END IF;
     END IF;


     --休息为0的清除
      DELETE FROM AR_DETAIL_LASTMONTH_TEMP AR_DETAIL
         WHERE QUANTITY = 0
           AND ITEM_NO IN (VAR_FINAL_ITEM_HOLIDAY)
           AND PERSON_ID = IN_PERSON_ID
           AND AR_DATE_STR = IN_AR_DATE_STR;
       ---特殊法人 特殊处理

       AR_ZHENGCHANG_FMT_LASTMONTH(VAR_CPNY_ID,IN_PERSON_ID ,IN_AR_DATE_STR,VAR_SHIFTNO ) ;

     --- insert into  AR_DETAIL_LASTMONTH_TEMP_TEMP  select * from AR_DETAIL_LASTMONTH_TEMP;

       AR_DETAIL_SPECIAL_LASTMONTH(VAR_CPNY_ID,IN_PERSON_ID ,IN_AR_DATE_STR,VAR_STAT_NO,VAR_PURUJIA_QUANTITY) ;


       ---实习生 没有班次 在实习生特殊处理时 清空班次
       AR_DETAIL_SHIXI_LASTMONTH(VAR_CPNY_ID,IN_PERSON_ID,IN_AR_DATE_STR,VAR_STAT_NO);

     IF VAR_CPNY_ID='LGECR' AND VAR_SHIFTNO <> '298714' THEN
         AR_DETAIL_LASTMONTH_LGECR_CAL(IN_PERSON_ID, IN_AR_DATE_STR  ,
                                                        VAR_INTIME   ,
                                                        VAR_OUTTIME ,
                                                        VAR_CPNY_ID,
                                                        VAR_SHIFTNO,
                                                        VAR_AR_MONTH_STR,
                                                        VAR_DATETYPE);

                END  IF;

   /*     IF VAR_CPNY_ID='LGECH' THEN
        ---促销员 特殊计算
          AR_DETAIL_CUXIAOYUAN_CAL(VAR_CPNY_ID,IN_PERSON_ID ,IN_AR_DATE_STR);
      END  IF;
   */

      IF VAR_CPNY_ID='LGETA' THEN
         --TA 迟到早退 从das传过来
        AR_CHIDAOZAOTUI_LGETA_LAST(IN_PERSON_ID,IN_AR_DATE_STR,VAR_AR_MONTH_STR,VAR_DATETYPE,VAR_SHIFTNO) ;

          IF VAR_EMP_TYPE_CODE = '211792'THEN  ---人员类型为管理职 周末加班特殊处理
            AR_MANAGEMENT_LGETA_OT_LAST(IN_PERSON_ID , IN_AR_DATE_STR ,VAR_CPNY_ID  );
          END if ;

      END  IF;

      IF  to_char( to_date(IN_AR_DATE_STR ,'YYYY/MM/DD'),'MMDD')='0308'
      OR  to_char( to_date(IN_AR_DATE_STR ,'YYYY/MM/DD'),'MMDD')='0504'
      THEN
        ---- 妇女节 、青年节 转加班
      AR_FUNVQINGNIAN_LASTMONTH(VAR_CPNY_ID ,IN_PERSON_ID,IN_AR_DATE_STR,VAR_SHIFTNO );
      END IF ;



      ----申请考勤异常后 的 计算
      AR_YICHANGAPPLY_LASTMONTH(IN_PERSON_ID,IN_AR_DATE_STR );

  --  insert into  AR_DETAIL_LASTMONTH_TEMP_TEMP  select * from AR_DETAIL_LASTMONTH_TEMP;
 if VAR_CPNY_ID <> 'LGEHN' then

DECLARE
    /*休假半天按照4小时计算*/
    CURSOR CUR_AR_NOW_SHIFT IS
      SELECT  BEGIN_DAY_OFFSET -- 班次可能存在多条班次信息
                 + TO_DATE(IN_AR_DATE_STR || ' ' ||
                           TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                           'YYYY/MM/DD HH24:mi:ss')  FROM_TIME,
             END_DAY_OFFSET +
                 TO_DATE(IN_AR_DATE_STR || ' ' ||
                         TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss')  TO_TIME,
             ITEM_NO
        FROM AR_SHIFT020
       WHERE SHIFT_NO = VAR_SHIFTNO ;


    AR_NOW_SHIFT_ROW CUR_AR_NOW_SHIFT%ROWTYPE;
  BEGIN
    OPEN CUR_AR_NOW_SHIFT;

    /*循环班次CURSOR*/
    LOOP
      FETCH CUR_AR_NOW_SHIFT
        INTO AR_NOW_SHIFT_ROW;

        UPDATE  AR_DETAIL_LASTMONTH_TEMP P SET P.QUANTITY=  4
                 WHERE P.PERSON_ID=IN_PERSON_ID
                  AND P.AR_DATE_STR=IN_AR_DATE_STR
                  AND P.FROM_TIME=  AR_NOW_SHIFT_ROW.FROM_TIME
                  AND P.TO_TIME=  AR_NOW_SHIFT_ROW.TO_TIME
                  AND (  P.Item_No in ( SELECT ITEM_NO FROM
                                      AR_ITEM WHERE ITEM_GROUP_CODE = '1431')
                       or P.Item_No =  '141443'
                                      );
       ---------休假和旷工的半天的时长更新为4
      EXIT WHEN CUR_AR_NOW_SHIFT%NOTFOUND;
       END LOOP;

    CLOSE CUR_AR_NOW_SHIFT;
  END;

 end if ;



      IF VAR_CPNY_ID='LGECH' THEN ----CH迟到早退转旷工
          AR_CHIDAOZAOTUIZHUAN_LASTMONTH(VAR_CPNY_ID , IN_PERSON_ID , IN_AR_DATE_STR  );
       ----ch 把旷工更新时间段为空的
        UPDATE AR_DETAIL_LASTMONTH_TEMP SET FROM_TIME = NULL , TO_TIME = NULL
           WHERE   PERSON_ID = IN_PERSON_ID
           AND AR_DATE_STR = IN_AR_DATE_STR
           AND  ITEM_NO = VAR_FINAL_ITEM_ABSENT;
      END IF ;

    IF VAR_CPNY_ID='LGETA' and VAR_EMP_TYPE_CODE='211792' THEN
       ----- TA 管理职平日加班 >5 都按照5 计算
        UPDATE AR_DETAIL_LASTMONTH_TEMP SET    QUANTITY= case when QUANTITY >5 then 5 else QUANTITY end
           WHERE   PERSON_ID = IN_PERSON_ID
           AND AR_DATE_STR = IN_AR_DATE_STR
           AND  ITEM_NO = '141444'  ;
      END IF ;
   /*
     IF VAR_CPNY_ID='LGEQH' and VAR_SHIFTNO='218345' THEN
     ---QH 两班倒夜班 申请加班4:15 --- 8:00 加班算4小时 整
    --  DBMS_OUTPUT.PUT_LINE(' VAR_OT_REAL_OUTTIME  ' ||TO_CHAR(VAR_OT_REAL_OUTTIME,'YYYY/MM/DD HH24:MI:SS'))  ;
    ---  DBMS_OUTPUT.PUT_LINE(' IN_AR_DATE_STR  ' ||TO_CHAR(to_date(IN_AR_DATE_STR ||' 08:00:00','YYYY/MM/DD HH24:MI:SS')+1 ,'YYYY/MM/DD HH24:MI:SS')   );
        VAR_QH_QUANTITY := 0;
          if  VAR_OT_REAL_OUTTIME  >= to_date(IN_AR_DATE_STR ||' 13:00:00','YYYY/MM/DD HH24:MI:SS')+1 then
                     VAR_QH_QUANTITY:= 9;
           elsif VAR_OT_REAL_OUTTIME  >= to_date(IN_AR_DATE_STR ||' 12:00:00','YYYY/MM/DD HH24:MI:SS')+1 then
                     VAR_QH_QUANTITY:= 8;
           elsif VAR_OT_REAL_OUTTIME  >= to_date(IN_AR_DATE_STR ||' 11:00:00','YYYY/MM/DD HH24:MI:SS')+1 then
                     VAR_QH_QUANTITY:= 7;
           elsif VAR_OT_REAL_OUTTIME  >= to_date(IN_AR_DATE_STR ||' 10:00:00','YYYY/MM/DD HH24:MI:SS')+1 then
                       VAR_QH_QUANTITY:= 6;
           elsif VAR_OT_REAL_OUTTIME  >= to_date(IN_AR_DATE_STR ||' 09:00:00','YYYY/MM/DD HH24:MI:SS')+1 then
                       VAR_QH_QUANTITY:= 5;
           elsif VAR_OT_REAL_OUTTIME  >= to_date(IN_AR_DATE_STR ||' 08:00:00','YYYY/MM/DD HH24:MI:SS')+1 then
                       VAR_QH_QUANTITY:= 4;
           else
               VAR_QH_QUANTITY:= -1;
           end if;
           if VAR_QH_QUANTITY <> 0 then
                  UPDATE AR_DETAIL_LASTMONTH_TEMP SET    QUANTITY=  ( CASE WHEN VAR_QH_QUANTITY = -1 THEN  QUANTITY
                                                               ELSE VAR_QH_QUANTITY END    )

                 WHERE   PERSON_ID = IN_PERSON_ID
                 AND AR_DATE_STR = IN_AR_DATE_STR
                 AND  ITEM_NO = '141444'  ;
           end if ;
      END IF ;
      */
       IF VAR_CPNY_ID='LGEQH' and VAR_SHIFTNO='218348' THEN
        --- QH 三班倒夜班  迟到-10分钟
         UPDATE AR_DETAIL_LASTMONTH_TEMP SET  QUANTITY = QUANTITY -10
           WHERE   PERSON_ID = IN_PERSON_ID
           AND AR_DATE_STR = IN_AR_DATE_STR
           AND  ITEM_NO = ( '141441' );

    END IF;


       IF VAR_CPNY_ID in ('LGEQD','LGEYT') THEN
      ---QD  YT 迟到 早退 1分钟按照60分钟计算 61分钟显示120
         ---        121分钟显示180

        UPDATE AR_DETAIL_LASTMONTH_TEMP SET  QUANTITY = ceil(QUANTITY/60)*60
           WHERE   PERSON_ID = IN_PERSON_ID
           AND AR_DATE_STR = IN_AR_DATE_STR
           AND  ITEM_NO in ( '141441','141442');

      END IF ;
       -- 为0的清除
        DELETE FROM AR_DETAIL_LASTMONTH_TEMP AR_DETAIL
         WHERE QUANTITY <= 0
           AND PERSON_ID = IN_PERSON_ID
           AND AR_DATE_STR = IN_AR_DATE_STR;
   ---------所有法人休息更新时间段为空
     UPDATE AR_DETAIL_LASTMONTH_TEMP SET   FROM_TIME = null ,to_time =null
                 WHERE   PERSON_ID = IN_PERSON_ID
                 AND AR_DATE_STR = IN_AR_DATE_STR
                 AND  ITEM_NO = '141440'  ;
 /* EXECUTE IMMEDIATE   'SELECT COUNT(PERSON_ID)  FROM AR_DETAIL_LASTMONTH_TEMP WHERE  PERSON_ID = :IN_PERSON_ID '
                       INTO VAR_DEBUG
                       USING   IN_PERSON_ID;

  DBMS_OUTPUT.PUT_LINE('计算数'||VAR_DEBUG);
 */
  /*汇总临时表数据插入日考勤明晰表*/

  EXECUTE IMMEDIATE 'INSERT INTO AR_DETAIL_LASTMONTH_' || VAR_CPNY_ID ||
                    ' (PK_NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, ' ||
                    ' AR_MONTH_STR, QUANTITY, LOCK_YN, DATE_TYPE, UNIT, CREATE_DATE) ' ||
                    ' SELECT AR_DETAIL_SEQ.NEXTVAL, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, ' ||
                    ' AR_DATE_STR, AR_MONTH_STR, QUANTITY, ''N'', DATE_TYPE, NVL(UNIT,''HOUR''), CREATE_DATE FROM AR_DETAIL_LASTMONTH_TEMP WHERE  PERSON_ID = :IN_PERSON_ID '
    USING   IN_PERSON_ID;
  /*更新明细表员工每日状态*/
  EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_LASTMONTH_' || VAR_CPNY_ID ||
                    ' SET STATUS_CODE = GET_STATUS_CODE_DAILY(AR_DATE_STR, PERSON_ID) ' ||
                    ' WHERE AR_DATE_STR = :IN_AR_DATE_STR ' ||
                    ' AND PERSON_ID = :IN_PERSON_ID '
    USING IN_AR_DATE_STR, IN_PERSON_ID;

  /*更新明细表员工每日状态*/
  EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_LASTMONTH_' || VAR_CPNY_ID ||
                    ' SET STATUS_NAME = GET_GLOBAL_NAME(STATUS_CODE, ''zh'') ' ||
                    ' WHERE AR_DATE_STR = :IN_AR_DATE_STR ' ||
                    ' AND PERSON_ID = :IN_PERSON_ID '
    USING IN_AR_DATE_STR, IN_PERSON_ID;



  /*
   INSERT INTO AR_DETAIL
               (PK_NO, PERSON_ID, AR_ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR,
                AR_MONTH_STR, QUANTITY, LOCK_YN, DATE_TYPE, UNIT)
      SELECT AR_DETAIL_SEQ.NEXTVAL, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO,
             AR_DATE_STR, AR_MONTH_STR, QUANTITY, 'N', DATE_TYPE, UNIT
        FROM AR_DETAIL_LASTMONTH_TEMP ;
  */

  --追溯加班减去当天ar_detail里面的数值
  if  VAR_CPNY_ID = 'LGECH' then
    BEGIN
      SELECT QUANTITY INTO VAR_OT_QUANTITY
      FROM AR_DETAIL_LGECH ADL,AR_ITEM AI
      WHERE PERSON_ID = IN_PERSON_ID
      AND AR_DATE_STR = IN_AR_DATE_STR
      AND ADL.ITEM_NO = AI.ITEM_NO
      AND AI.ITEM_GROUP_CODE = '1433';
    EXCEPTION
            WHEN NO_DATA_FOUND THEN
              VAR_OT_QUANTITY := 0;
          END;
    UPDATE AR_DETAIL_LASTMONTH_LGECH ADLL
    SET ADLL.QUANTITY = ADLL.QUANTITY - VAR_OT_QUANTITY
    WHERE PERSON_ID = IN_PERSON_ID
      AND AR_DATE_STR = IN_AR_DATE_STR
      AND ADLL.ITEM_NO IN(
      SELECT AI.ITEM_NO FROM AR_ITEM AI WHERE AI.ITEM_GROUP_CODE = '1433'
      );

  END IF;

  if  VAR_CPNY_ID = 'LGEPN' then

       EXECUTE IMMEDIATE 'DELETE AR_DETAIL_LASTMONTH_' || VAR_CPNY_ID ||
                    ' WHERE AR_DATE_STR >=   (SELECT TO_CHAR(HR.DATE_LEFT, ''YYYY/MM/DD'') ' ||
                    '   FROM HR_EMPLOYEE HR WHERE  HR.DATE_LEFT IS NOT NULL and HR.PERSON_ID = :IN_PERSON_ID ) ' ||
                    ' AND  PERSON_ID = :IN_PERSON_ID '
          USING IN_PERSON_ID, IN_PERSON_ID;


        DELETE  FROM HR_EMP_HISTORY_STATUS T
         WHERE T.CPNY_ID = VAR_CPNY_ID
				   AND t.date_str >=
               (SELECT TO_CHAR(HR.DATE_LEFT, 'YYYY/MM/DD')
                  FROM HR_EMPLOYEE HR
                 WHERE  HR.DATE_LEFT IS NOT NULL and HR.PERSON_ID = IN_PERSON_ID)
           and T.PERSON_ID = IN_PERSON_ID;

  end if;
 EXECUTE IMMEDIATE 'DELETE  AR_DETAIL_LASTMONTH_TEMP WHERE  PERSON_ID = :IN_PERSON_ID '
    USING   IN_PERSON_ID;
  COMMIT;
  /***************************************汇总临时表中信息结束********************************/
  OUT_STR := '员工 ' || IN_PERSON_ID || ' 在 ' || IN_AR_DATE_STR || ' 日考勤计算成功';
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
  --IF VAR_LOG_LEVEL > 0
  --THEN
  --DBMS_OUTPUT.PUT_LINE (OUT_STR);
  --END IF;
END;
/

