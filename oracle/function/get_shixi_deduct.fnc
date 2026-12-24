CREATE OR REPLACE FUNCTION "GET_SHIXI_DEDUCT" (IN_INTIME  DATE,
                                           IN_OUTTIME DATE,
                                           IN_AR_DATE_STR VARCHAR2)
  RETURN NUMBER IS
  VAR_DEDUCT           NUMBER;
  VAR_LUNCH_FROM_TIME  DATE;
  VAR_LUNCH_TO_TIME    DATE;
  VAR_DINNER_FROM_TIME DATE;
  VAR_DINNER_TO_TIME   DATE;

  /*
  根据进出门时间 判断实习人员 用餐的时间（分钟） CH法人用实习人员  roby
  */
BEGIN
  SELECT to_date(IN_AR_DATE_STR||' 12:00:00', 'YYYY/MM/DD HH24:mi:ss') into  VAR_LUNCH_FROM_TIME FROM dual;
  SELECT to_date(IN_AR_DATE_STR||' 13:00:00', 'YYYY/MM/DD HH24:mi:ss') into  VAR_LUNCH_TO_TIME FROM dual;
  SELECT to_date(IN_AR_DATE_STR||' 17:30:00', 'YYYY/MM/DD HH24:mi:ss') into  VAR_DINNER_FROM_TIME FROM dual;
  SELECT to_date(IN_AR_DATE_STR||' 18:00:00', 'YYYY/MM/DD HH24:mi:ss') into  VAR_DINNER_TO_TIME FROM dual;


   VAR_DEDUCT:=0;--用餐时间初始化
      IF IN_INTIME <= VAR_LUNCH_FROM_TIME AND IN_OUTTIME >= VAR_LUNCH_TO_TIME then
       --进门时间小于等于用中午餐开始时间 并且 出门时间大于等于中午用餐结束时间 扣除60min （跨中午）
              DBMS_OUTPUT.PUT_LINE('     --进门时间小于等于用中午餐开始时间 并且 出门时间大于等于中午用餐结束时间 扣除60min （跨中午） ');
             VAR_DEDUCT:=VAR_DEDUCT + 60 ;
      END IF ;
      IF IN_INTIME < VAR_LUNCH_FROM_TIME AND IN_OUTTIME < VAR_LUNCH_TO_TIME AND IN_OUTTIME > VAR_LUNCH_FROM_TIME then
    --    DBMS_OUTPUT.PUT_LINE('  --进门时间小于用中午餐开始时间 并且 出门时间小于中午用餐结束时间 并且出门时间大于午餐开始时间');
         -- 出门时间-用餐开始时间
            SELECT  (IN_OUTTIME - VAR_LUNCH_FROM_TIME )*24*60 + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;
      END IF ;
      IF  IN_INTIME > VAR_LUNCH_FROM_TIME AND IN_OUTTIME > VAR_LUNCH_TO_TIME AND IN_INTIME < VAR_LUNCH_TO_TIME then
    --     DBMS_OUTPUT.PUT_LINE(' --进门时间大于用中午餐开始时间 并且 出门时间大于中午用餐结束时间 并且 进门时间小于午餐结束时间');
         -- 用餐开结束时间 - 进门时间
           SELECT  (VAR_LUNCH_TO_TIME - IN_INTIME  )*24*60 + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;
      END IF ;
      IF  IN_INTIME <= VAR_DINNER_FROM_TIME AND IN_OUTTIME >= VAR_DINNER_TO_TIME then
     --    DBMS_OUTPUT.PUT_LINE('  --进门时间小于等于用晚餐开始时间 并且 出门时间大于等于晚餐结束时间 扣除30min （跨晚上）');
              VAR_DEDUCT := VAR_DEDUCT + 30  ;
      END IF ;
      IF IN_INTIME < VAR_DINNER_FROM_TIME AND IN_OUTTIME < VAR_DINNER_TO_TIME AND IN_OUTTIME > VAR_DINNER_FROM_TIME then
     --    DBMS_OUTPUT.PUT_LINE(' --进门时间小于用晚餐开始时间 并且 出门时间小于晚上餐结束时间 并且出门时间大于晚餐开始时间');
         -- 出门时间-用餐开始时间
            SELECT  (IN_OUTTIME - VAR_DINNER_FROM_TIME )*24*60 + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;
      END IF ;
      IF  IN_INTIME > VAR_DINNER_FROM_TIME AND IN_OUTTIME > VAR_DINNER_TO_TIME AND IN_INTIME < VAR_DINNER_TO_TIME then
    --     DBMS_OUTPUT.PUT_LINE(' --进门时间大于晚餐开始时间 并且 出门时间大于晚餐结束时间 并且 进门时间小于 晚餐结束时间');
         -- 用餐开结束时间 - 进门时间
           SELECT  (VAR_DINNER_TO_TIME - IN_INTIME  )*24*60 + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;
      END IF;

  --最大，最小化
    IF VAR_DEDUCT < 0 THEN
      VAR_DEDUCT:=0;
    END IF;
    IF  VAR_DEDUCT>90 THEN
       VAR_DEDUCT:=90;
    END IF;


  RETURN VAR_DEDUCT;
END;
/

