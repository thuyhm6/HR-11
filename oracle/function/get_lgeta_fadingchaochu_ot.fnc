CREATE OR REPLACE FUNCTION "GET_LGETA_FADINGCHAOCHU_OT" (IN_ARMONTH  VARCHAR2,
                                          IN_PERSONID  VARCHAR2,IN_STATUS_NAME VARCHAR2 )
  RETURN NUMBER IS
  V_RETURN NUMBER;
   /******************************************************************************
     NAME    :    -- GET_LGETA_FADINGCHAOCHU_OT   (只适用于TA 法人)
     PURPOSE :    --  法定加班（法定 社外 特殊）（当日超过8小时的部分）月汇总

     IMPUT   :    -- IN_PERSON_ID 员工号, IN_ARMONTH 考勤月,
                     IN_CPNY_ID   法人ID
     Author  :    -- roby
     CreateDate : --2014/12/10
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN

  BEGIN
     SELECT NVL(SUM(CHAOCHU),0) into V_RETURN
  FROM (SELECT (CASE
                 WHEN SUM(T.QUANTITY) > 8 THEN
                  SUM(T.QUANTITY) - 8
                 ELSE
                  0
               END) CHAOCHU
          FROM AR_DETAIL_LGETA T
         WHERE T.AR_MONTH_STR = IN_ARMONTH
           AND T.PERSON_ID = IN_PERSONID
           AND T.ITEM_NO IN ('278599', '141446', '141451')
           AND T.STATUS_NAME=IN_STATUS_NAME
         GROUP BY T.AR_DATE_STR);

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RETURN := 0;
  END;

  RETURN V_RETURN;
END;
/

