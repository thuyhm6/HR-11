CREATE OR REPLACE PROCEDURE "AR_ADD_CALENDER_DATE_P" (IN_FROM_DATES DATE,
                                                      IN_TO_DATES   DATE,
                                                      IN_WORK_SHIFT VARCHAR2,
                                                      IN_REST_SHIFT VARCHAR2,
                                                      IN_CPNY_ID    VARCHAR2) IS
  --tmpvar              NUMBER;
  TEMP_DATE         DATE;
  VARIYEAR          NUMBER(10);
  VARIMONTH         NUMBER(10);
  VARIDAY           NUMBER(10);
  VARIWEEK          NUMBER(10);
  VARWORKDAYFLAG    NUMBER(10);
  VARTYPEID         VARCHAR2(30);
  VAROVERTYPEID     VARCHAR2(30);
  VARTYPEID_DEFAULT VARCHAR2(30);
/******************************************************************************
   NAME    :    -- AR_CREATE_CALENDER_DATE_P
   PURPOSE :    -- 生成公司日历数据
   IMPUT   :    -- IN_FROM_DATES 开始日期, IN_TO_DATES 结束日期,
                   IN_WORK_SHIFT 工作班次, IN_REST_SHIFT 休息班次,
                   IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2011-12-29 15:38:08
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

******************************************************************************/
BEGIN
  DELETE AR_CALENDER
   WHERE DDATE >= IN_FROM_DATES
     AND DDATE <= IN_TO_DATES
     AND CPNY_ID = IN_CPNY_ID;

  TEMP_DATE := IN_FROM_DATES;

  WHILE TEMP_DATE <= IN_TO_DATES LOOP
    VARIYEAR  := EXTRACT(YEAR FROM TEMP_DATE);
    VARIMONTH := EXTRACT(MONTH FROM TEMP_DATE);
    VARIDAY   := EXTRACT(DAY FROM TEMP_DATE);
    VARIWEEK  := TO_CHAR(TEMP_DATE, 'D');

    IF VARIWEEK = 7 OR VARIWEEK = 1 -- 如果是周末工作状态为“不工作”
     THEN
      VARWORKDAYFLAG    := 0;
      VARTYPEID         := '1441';
      VAROVERTYPEID     := '1441';
      VARTYPEID_DEFAULT := '1441';
    ELSE
      -- 如果不是是周末工作状态为“工作”
      VARWORKDAYFLAG    := 1;
      VARTYPEID         := '1440';
      VAROVERTYPEID     := '1440';
      VARTYPEID_DEFAULT := '1440';
    END IF;

    IF ((VARIMONTH = 1 OR VARIMONTH = 5) AND VARIDAY = 1) OR   -- 1.1或者5.1
       (VARIMONTH = 4 AND VARIDAY = 30) OR                      --越南解放日
       (VARIMONTH = 9 AND VARIDAY = 2) THEN                     --越南国庆日
      VARWORKDAYFLAG    := 0;
      VARTYPEID         := '1442';
      VAROVERTYPEID     := '1442';
      VARTYPEID_DEFAULT := '1442';
    END IF;

    --IF variweek = 7
    --THEN
    --variweek := 0;
    --END IF;
    VARIWEEK := VARIWEEK - 1;
    --insert into

    --dBMS_OUTPUT.put_line (' ----------------------');
    --dBMS_OUTPUT.put_line (' date:'|| temp_date);
    --dBMS_OUTPUT.put_line (' YEAR:'|| varIYEAR );
    --dBMS_OUTPUT.put_line (' DAY:'|| varIDAY  );
    --dBMS_OUTPUT.put_line (' WEEK:'|| varIWEEK  );
    --temp_date:=temp_date+1;

/*
  IF TEMP_DATE < SYSDATE THEN
    EXECUTE IMMEDIATE '
		insert into ar_shift_change
           (NO,
		    PERSON_ID,
		    CPNY_ID,
		    DATE_STR,
		    ACTIVITY,
		    CREATE_DATE,
        	END_DATE_STR)
            (
            SELECT Ar_Shift_Change_Seq.Nextval,
           		   PERSON_ID,
           		   CPNY_ID,
           			TO_CHAR(:TEMP_DATE,''YYYY/MM/DD''),
           			0,
           			SYSDATE,
           			TO_CHAR(:TEMP_DATE2,''YYYY/MM/DD'')
           	 FROM HR_EMPLOYEE
           	 WHERE CPNY_ID = :IN_CPNY_ID
           	   AND PERSON_ID NOT IN (
           	   		SELECT PERSON_ID
           	   		FROM AR_SCHEDULE_' || IN_CPNY_ID || '
           	   		WHERE AR_DATE_STR = TO_CHAR(:TEMP_DATE3,''YYYY/MM/DD'')
           	   )
           	   AND SHIFT_NO NOT IN (
           	   		SELECT GROUP_ID
           	   		FROM AR_CALENDER_GROUP
           	   		WHERE AR_DATE_STR = TO_CHAR(:TEMP_DATE4,''YYYY/MM/DD'')
           	   )
           	   AND (DATE_LEFT IS NULL OR DATE_LEFT >= :TEMP_DATE5)
           	  )'
       USING TEMP_DATE,TEMP_DATE,IN_CPNY_ID,TEMP_DATE,TEMP_DATE,TEMP_DATE;
    END IF;
*/
    INSERT INTO AR_CALENDER
      (DDATE,
       IYEAR,
       IMONTH,
       IDAY,
       IWEEK,
       WORKDAYFLAG,
       TYPEID,
       OVERTYPEID,
       TYPEID_DEFAULT,
       DDATE_STR,
       CPNY_ID)
    VALUES
      (TEMP_DATE,
       VARIYEAR,
       VARIMONTH,
       VARIDAY,
       VARIWEEK,
       VARWORKDAYFLAG,
       VARTYPEID,
       VAROVERTYPEID,
       VARTYPEID_DEFAULT,
       TO_CHAR(TEMP_DATE, 'YYYY/MM/DD'),
       IN_CPNY_ID);

    TEMP_DATE := TEMP_DATE + 1;
  END LOOP;

  --tmpvar := in_to_dates - in_from_dates;

  UPDATE AR_CALENDER -- 工作状态的班次设置
     SET SHIFT_NO = IN_WORK_SHIFT
   WHERE WORKDAYFLAG = 1
     AND DDATE >= IN_FROM_DATES
     AND DDATE <= IN_TO_DATES
     AND CPNY_ID = IN_CPNY_ID;

  UPDATE AR_CALENDER -- 不工作状态的班次设置
     SET SHIFT_NO = IN_REST_SHIFT
   WHERE WORKDAYFLAG = 0
     AND DDATE >= IN_FROM_DATES
     AND DDATE <= IN_TO_DATES
     AND CPNY_ID = IN_CPNY_ID;
  --dBMS_OUTPUT.put_line (' talo:'|| tmpVar );
END;
/

