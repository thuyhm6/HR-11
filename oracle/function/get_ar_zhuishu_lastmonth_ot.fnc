CREATE OR REPLACE FUNCTION "GET_AR_ZHUISHU_LASTMONTH_OT"
(
  IN_PERSON_ID    VARCHAR2,
  IN_CPNY_ID      VARCHAR2,
  IN_STATUS_NAME  VARCHAR2,   --正式 / 试用 /实习 /停职
  IN_AR_MONTH     VARCHAR2,
  IN_FLAG         VARCHAR2    --平时/周末/节假/调休
) RETURN NUMBER IS
  VAR_LENGTH    NUMBER;
  VAR_ITEM_NO    VARCHAR2(30);
  VAR_AR_MONTH     VARCHAR2(20);

BEGIN
/*汇总计算 追溯加班 */
/*
平时加班(付薪)  141444
社外平时加班(付薪)  141449
社外周末加班(付薪)  141450
社外周末加班(调休)  141453
法定假加班(付薪)  141446
社外法定假加班(付薪)  141451
周末加班(调休)  141452
周末加班(付薪)  141445
*/
SELECT TO_CHAR(TO_DATE(IN_AR_MONTH, 'YYYYMM') - 1, 'YYYYMM')INTO VAR_AR_MONTH FROM dual;

IF IN_FLAG ='平时' THEN
  VAR_ITEM_NO:='141444,141449,218198';
ELSIF  IN_FLAG ='周末' THEN
   VAR_ITEM_NO:='141450,141445,278598';
ELSIF  IN_FLAG ='节假' THEN
  VAR_ITEM_NO:='141446,141451,278599';
ELSIF   IN_FLAG ='调休' THEN
  VAR_ITEM_NO:='141452,141453';
END IF ;
 if  IN_CPNY_ID  ='LGEYT'and IN_STATUS_NAME='正式,实习,停职' then
  EXECUTE IMMEDIATE ' SELECT NVL(SUM(T.QUANTITY), 0) FROM AR_DETAIL_LASTMONTH_' ||
                                IN_CPNY_ID || ' T ' ||
                                ' WHERE  T.AR_MONTH_STR =:VAR_AR_MONTH AND T.PERSON_ID = :IN_PERSON_ID  AND T.STATUS_NAME in (''正式''，''实习'',''停职'')   ' ||
                                ' AND  T.ITEM_NO  IN ('|| VAR_ITEM_NO ||')'
                 INTO VAR_LENGTH
                 USING VAR_AR_MONTH , IN_PERSON_ID  ;
 elsif
  IN_CPNY_ID  ='LGEQD'and IN_STATUS_NAME='正式,实习' then
  EXECUTE IMMEDIATE ' SELECT NVL(SUM(T.QUANTITY), 0) FROM AR_DETAIL_LASTMONTH_' ||
                                IN_CPNY_ID || ' T ' ||
                                ' WHERE  T.AR_MONTH_STR =:VAR_AR_MONTH AND T.PERSON_ID = :IN_PERSON_ID  AND T.STATUS_NAME in (''正式''，''实习'')   ' ||
                                ' AND  T.ITEM_NO  IN ('|| VAR_ITEM_NO ||')'
                 INTO VAR_LENGTH
                 USING VAR_AR_MONTH , IN_PERSON_ID  ;

 else
    EXECUTE IMMEDIATE ' SELECT NVL(SUM(T.QUANTITY), 0) FROM AR_DETAIL_LASTMONTH_' ||
                                IN_CPNY_ID || ' T ' ||
                                ' WHERE  T.AR_MONTH_STR =:VAR_AR_MONTH AND T.PERSON_ID = :IN_PERSON_ID  AND T.STATUS_NAME =:IN_STATUS_NAME   ' ||
                                ' AND  T.ITEM_NO  IN ('|| VAR_ITEM_NO ||')'
                 INTO VAR_LENGTH
                 USING VAR_AR_MONTH , IN_PERSON_ID,IN_STATUS_NAME ;
 end if ;
 RETURN VAR_LENGTH;
END;
/

