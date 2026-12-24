CREATE OR REPLACE FUNCTION "GET_AR_CROSSTIME" (
    IN_FROMTIME1   DATE,
    IN_TOTIME1     DATE,
    IN_FROMTIME2   DATE,
    IN_TOTIME2     DATE
)
    RETURN NUMBER IS
    VAR_FROMTIME   DATE;
    VAR_TOTIME     DATE;
    VAR_LENGTH     NUMBER := 0;
    VAR_TOTIME1     DATE := IN_TOTIME1;
    VAR_TOTIME2     DATE := IN_TOTIME2;
/******************************************************************************
   NAME    :    -- GET_AR_CROSSTIME
	 PURPOSE :    -- 根据传入的四个时间,得到最短交集的时间长度
	 IMPUT   :    -- IN_FROMTIME1, IN_TOTIME1, IN_FROMTIME2, IN_TOTIME2
	 OUTPUT  :    -- none
	 Author  :    -- system
	 CreateDate : -- 2011-12-29 15:38:08
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

******************************************************************************/
BEGIN 
  
     IF IN_FROMTIME1 > IN_TOTIME1 THEN
       VAR_TOTIME1 := IN_TOTIME1 +1;
     END IF;
     
     IF IN_FROMTIME2 > IN_TOTIME2 THEN
       VAR_TOTIME2 := IN_TOTIME2 +1;
     END IF;

  /*取最大的开始时间*/
    IF IN_FROMTIME1 > IN_FROMTIME2 THEN
        VAR_FROMTIME := IN_FROMTIME1;
    ELSE
        VAR_FROMTIME := IN_FROMTIME2;
    END IF;

 /*取最小的结束时间*/
    IF VAR_TOTIME1 < VAR_TOTIME2 THEN
        VAR_TOTIME := VAR_TOTIME1;
    ELSE
        VAR_TOTIME := VAR_TOTIME2;
    END IF;

 /*得到交叉集合*/
    VAR_LENGTH := VAR_TOTIME - VAR_FROMTIME;

    IF VAR_LENGTH < 0 THEN
        VAR_LENGTH := 0;
    END IF;

    RETURN VAR_LENGTH;
END ;
/

