CREATE OR REPLACE PROCEDURE "AR_ADD_CALENDER_DATE_BANCI_P" (IN_FROM_DATES DATE,
                                                      IN_TO_DATES   DATE,
                                                      IN_WORK_SHIFT VARCHAR2,
                                                      IN_REST_SHIFT VARCHAR2,
                                                      IN_CPNY_ID    VARCHAR2,
                                                      IN_GROUP_ID VARCHAR2,
                                                      IN_CREATED_IP VARCHAR2,
                                                      IN_CREATED_ID VARCHAR2) IS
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
  V_CALENDER_SHIFT  NUMBER;
  V_CALENDER_WORKDAYFLAG NUMBER;
  V_CALENDER_TYPEID NUMBER;
  V_STATUTORY_FLAG NUMBER:=0;
/******************************************************************************
   NAME    :    -- AR_CREATE_CALENDER_DATE_P
   PURPOSE :    -- ????????????????
   IMPUT   :    -- IN_FROM_DATES ????????, IN_TO_DATES ????????,
                   IN_WORK_SHIFT ????????, IN_REST_SHIFT ????????,
                   IN_CPNY_ID ????ID
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2011-12-29 15:38:08
   UpdateDate : -- ??????????????????????????????????????????

******************************************************************************/
BEGIN
  DELETE AR_CALENDER_GROUP A
   WHERE DDATE >= IN_FROM_DATES
     AND DDATE <= IN_TO_DATES
     AND CPNY_ID = IN_CPNY_ID
     AND A.GROUP_ID=IN_GROUP_ID;

  TEMP_DATE := IN_FROM_DATES;

  WHILE TEMP_DATE <= IN_TO_DATES LOOP
    VARIYEAR  := EXTRACT(YEAR FROM TEMP_DATE);
    VARIMONTH := EXTRACT(MONTH FROM TEMP_DATE);
    VARIDAY   := EXTRACT(DAY FROM TEMP_DATE);
    VARIWEEK  := TO_CHAR(TEMP_DATE, 'D');

    IF VARIWEEK = 7 OR VARIWEEK = 1 -- ??????????????????????????????
     THEN
      VARWORKDAYFLAG    := 0;
      VARTYPEID         := '1441';
      VAROVERTYPEID     := '1441';
      VARTYPEID_DEFAULT := '1441';
    ELSE
      -- ????????????????????????????????
      VARWORKDAYFLAG    := 1;
      VARTYPEID         := '1440';
      VAROVERTYPEID     := '1440';
      VARTYPEID_DEFAULT := '1440';
    END IF;

    IF ((VARIMONTH = 1 OR VARIMONTH = 5) AND VARIDAY = 1) OR   -- 5.1或者10.1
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
                AND SHIFT_NO = :IN_GROUP_ID
                AND PERSON_ID NOT IN (
                    SELECT PERSON_ID
                    FROM AR_SCHEDULE_' || IN_CPNY_ID || '
                    WHERE TO_DATE(AR_DATE_STR,''YYYY/MM/DD'') = :TEMP_DATE3
                ))'
       USING TEMP_DATE,TEMP_DATE,IN_CPNY_ID,IN_GROUP_ID,TEMP_DATE;
  END IF;

    INSERT INTO AR_CALENDER_GROUP
      (DDATE,
       IYEAR,
       IMONTH,
       IDAY,
       IWEEK,
       WORKDAYFLAG,
       TYPEID,
       OVERTYPEID,
       TYPEID_DEFAULT,
       AR_DATE_STR,
       CPNY_ID,
       GROUP_ID,
       CREATED_IP,
       CREATED_BY,
       CREATE_DATE)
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
       IN_CPNY_ID,
       IN_GROUP_ID,
       IN_CREATED_IP,
       IN_CREATED_ID,
       SYSDATE);
--更新法定设置天前，保留历史。
--先删除历史表的是数据
DELETE AR_CALENDER_GROUP_HISTORY T WHERE T.AR_DATE_STR=TO_CHAR(TEMP_DATE, 'YYYY/MM/DD') AND T.CPNY_ID=IN_CPNY_ID AND T.GROUP_ID=IN_GROUP_ID;
--再插入历史表的数据
   INSERT INTO AR_CALENDER_GROUP_HISTORY
      (DDATE,
       IYEAR,
       IMONTH,
       IDAY,
       IWEEK,
       WORKDAYFLAG,
       TYPEID,
       OVERTYPEID,
       TYPEID_DEFAULT,
       AR_DATE_STR,
       CPNY_ID,
       GROUP_ID,
       CREATED_IP,
       CREATED_BY,
       CREATE_DATE)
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
       IN_CPNY_ID,
       IN_GROUP_ID,
       IN_CREATED_IP,
       IN_CREATED_ID,
       SYSDATE);     
       
 --更新法定节假日设置中日日期到班组日历中
  SELECT COUNT(*) INTO  V_STATUTORY_FLAG
    FROM AR_CALENDER T
   WHERE T.CPNY_ID = IN_CPNY_ID
     AND T.IYEAR = VARIYEAR
     AND T.IMONTH =VARIMONTH
     AND T.IDAY=VARIDAY
     AND T.STATUTORY_FLAG = 1;
    
     IF V_STATUTORY_FLAG > 0 THEN
         UPDATE  AR_CALENDER_GROUP ACG-- ????????????????????

     SET (ACG.SHIFT_NO,ACG.TYPEID,ACG.WORKDAYFLAG) =
     (SELECT T.SHIFT_NO,T.TYPEID,T.WORKDAYFLAG FROM AR_CALENDER T
       WHERE T.CPNY_ID = IN_CPNY_ID
         AND T.IYEAR = VARIYEAR
         AND T.IMONTH =VARIMONTH
         AND T.IDAY=VARIDAY
         AND T.STATUTORY_FLAG = 1)
         WHERE ACG.CPNY_ID= IN_CPNY_ID
          AND ACG.IYEAR = VARIYEAR
           AND ACG.IMONTH =VARIMONTH
           AND ACG.IDAY=VARIDAY;
     END IF;
     
     
    TEMP_DATE := TEMP_DATE + 1;
  END LOOP;

  --tmpvar := in_to_dates - in_from_dates;

  UPDATE AR_CALENDER_GROUP -- ??????????????????
     SET SHIFT_NO = IN_WORK_SHIFT
   WHERE WORKDAYFLAG = 1
     AND DDATE >= IN_FROM_DATES
     AND DDATE <= IN_TO_DATES
     AND CPNY_ID = IN_CPNY_ID
     and GROUP_ID=IN_GROUP_ID;

  UPDATE AR_CALENDER_GROUP -- ????????????????????
     SET SHIFT_NO = IN_REST_SHIFT
   WHERE WORKDAYFLAG = 0
     AND DDATE >= IN_FROM_DATES
     AND DDATE <= IN_TO_DATES
     AND CPNY_ID = IN_CPNY_ID
     and GROUP_ID=IN_GROUP_ID;
   UPDATE Ar_Calender_Group_History -- ??????????????????
     SET SHIFT_NO = IN_WORK_SHIFT
   WHERE WORKDAYFLAG = 1
     AND DDATE >= IN_FROM_DATES
     AND DDATE <= IN_TO_DATES
     AND CPNY_ID = IN_CPNY_ID
     and GROUP_ID=IN_GROUP_ID;

  UPDATE Ar_Calender_Group_History -- ????????????????????
     SET SHIFT_NO = IN_REST_SHIFT
   WHERE WORKDAYFLAG = 0
     AND DDATE >= IN_FROM_DATES
     AND DDATE <= IN_TO_DATES
     AND CPNY_ID = IN_CPNY_ID
     and GROUP_ID=IN_GROUP_ID;
  --dBMS_OUTPUT.put_line (' talo:'|| tmpVar );
END;
/

