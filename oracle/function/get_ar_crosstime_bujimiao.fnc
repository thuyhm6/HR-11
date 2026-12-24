CREATE OR REPLACE FUNCTION "GET_AR_CROSSTIME_BUJIMIAO" (
    IN_FROMTIME1   DATE,
    IN_TOTIME1     DATE,
    IN_FROMTIME2   DATE,
    IN_TOTIME2     DATE
)
    RETURN NUMBER IS
    VAR_FROMTIME   DATE;
    VAR_TOTIME     DATE;
    VAR_LENGTH     NUMBER := 0;
/******************************************************************************
   NAME    :    -- GET_AR_CROSSTIME_BUJIMIAO
   PURPOSE :    -- 根据传入的四个时间,得到最短交集的时间长度
   IMPUT   :    -- IN_FROMTIME1, IN_TOTIME1, IN_FROMTIME2, IN_TOTIME2
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2011-12-29 15:38:08
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

******************************************************************************/
BEGIN
  /*取最大的开始时间*/
    IF
      TO_DATE(TO_CHAR(IN_FROMTIME1, 'YYYY/MM/DD HH24:mi'), 'YYYY/MM/DD HH24:mi')
       > TO_DATE(TO_CHAR(IN_FROMTIME2, 'YYYY/MM/DD HH24:mi'), 'YYYY/MM/DD HH24:mi')  THEN

        VAR_FROMTIME :=TO_DATE(TO_CHAR(IN_FROMTIME1, 'YYYY/MM/DD HH24:mi'), 'YYYY/MM/DD HH24:mi');
    ELSE
        VAR_FROMTIME := TO_DATE(TO_CHAR(IN_FROMTIME2, 'YYYY/MM/DD HH24:mi'), 'YYYY/MM/DD HH24:mi')  ;
    END IF;

 /*取最小的结束时间*/
    IF      TO_DATE(TO_CHAR(IN_TOTIME1, 'YYYY/MM/DD HH24:mi'), 'YYYY/MM/DD HH24:mi')
        <   TO_DATE(TO_CHAR(IN_TOTIME2, 'YYYY/MM/DD HH24:mi'), 'YYYY/MM/DD HH24:mi')   THEN
        VAR_TOTIME := TO_DATE(TO_CHAR(IN_TOTIME1, 'YYYY/MM/DD HH24:mi'), 'YYYY/MM/DD HH24:mi') ;
    ELSE
        VAR_TOTIME :=  TO_DATE(TO_CHAR(IN_TOTIME2, 'YYYY/MM/DD HH24:mi'), 'YYYY/MM/DD HH24:mi') ;
    END IF;

 /*得到交叉集合*/
    VAR_LENGTH := VAR_TOTIME - VAR_FROMTIME;

    IF VAR_LENGTH < 0 THEN
        VAR_LENGTH := 0;
    END IF;

    RETURN VAR_LENGTH;
END ;
/

