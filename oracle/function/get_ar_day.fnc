CREATE OR REPLACE FUNCTION "GET_AR_DAY" (IN_PERSON_ID   VARCHAR2,
                                           IN_DATE_STR  VARCHAR2,
                                           IN_CPNY_ID      VARCHAR2,IN_FROM_TIME VARCHAR2,IN_TESHU VARCHAR2)
   RETURN VARCHAR2 IS
  VAR_DATETYPE          NUMBER;
  VAR_DATETYPE_CALENDAR NUMBER;

  VAR_SHIFTNO          AR_SHIFT010.SHIFT_NO%TYPE; --员工当日班次号
  VAR_PREVIOUS_SHIFTNO AR_SHIFT010.SHIFT_NO%TYPE; --员工前日班次号
   IN_AR_DATE_STR              VARCHAR2(30);
  IN_AR_DATE_STR_TWO             VARCHAR2(20);
  VAR_SHIFTFROMTIME          DATE; --当天应工作开始时间
  VAR_SHIFTTOTIME            DATE; --当天应工作结束时间
  VAR_PERVIOUS_SHIFTFROMTIME DATE; --前日班次开始时间
  VAR_PREVIOUS_SHIFTTOTIME   DATE; --前日班次结束时间
  VAR_IF_YEBAN               VARCHAR2(20);

  VAR_GROUP                  VARCHAR2(20);
  /******************************************************************************
     NAME:       AR_GET_DATETYPE
     PURPOSE:    根据日期与员工号取出员工该天的日期类型

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0         2015/2/1   wangqiang       1. Created this function.

     NOTES:

     Automatically available Auto Replace Keywords:
        Object Name:     AR_GET_DATETYPE
        Sysdate:         02/17/2006
        Date and Time:   02/17/2006, 02:22:49, and 02/17/2006 02:22:49
        Username:        Pennix (set in TOAD Options, Procedure Editor)
        Table Name:       (set in the "New PL/SQL Object" dialog)

  ******************************************************************************/
BEGIN
  BEGIN
    IN_AR_DATE_STR := TO_CHAR(TO_DATE(IN_DATE_STR,'YYYY/MM/DD HH24:MI:SS'),'YYYY/MM/DD');
    IF  IN_CPNY_ID = 'LGECH' THEN
    SELECT  GET_AR_DATETYPE(IN_PERSON_ID,IN_AR_DATE_STR,IN_CPNY_ID) into VAR_DATETYPE from dual ;

    RETURN  VAR_DATETYPE;

    END IF;


   IN_AR_DATE_STR_TWO := IN_AR_DATE_STR;
   VAR_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID, IN_AR_DATE_STR, IN_CPNY_ID);
   VAR_PREVIOUS_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID,
                                         TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY-MM-DD') - 1,'YYYY/MM/DD'),
                                         IN_CPNY_ID);

      BEGIN
              SELECT COUNT(*) INTO VAR_IF_YEBAN FROM  AR_SHIFT010  A,AR_SHIFT020 B WHERE A.SHIFT_NO=B.SHIFT_NO
            AND A.CPNY_ID=IN_CPNY_ID
                         AND NVL(B.END_DAY_OFFSET,0) >0
            --AND get_global_name(A.SHIFT_NO,'zh') LIKE '%夜%'
            and
            A.SHIFT_NO=VAR_PREVIOUS_SHIFTNO   ;
            EXCEPTION
                     WHEN NO_DATA_FOUND THEN
                     VAR_IF_YEBAN := 0;

           END;

              SELECT MIN(BEGIN_DAY_OFFSET -- 对于“常白班”等班次可能存在多条班次信息
                       + TO_DATE(IN_AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                                 'YYYY/MM/DD HH24:mi:ss')),
                   MAX(END_DAY_OFFSET +
                       TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                               'YYYY/MM/DD HH24:mi:ss'))
                  INTO VAR_SHIFTFROMTIME, VAR_SHIFTTOTIME
                     FROM AR_SHIFT020 A2, AR_SHIFT010 A1
                    WHERE A2.SHIFT_NO = A1.SHIFT_NO
                    AND A2.SHIFT_NO = VAR_SHIFTNO;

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


  --以下20行，判断属于哪个考勤日期的，修改要修改 get_ar_datetype_w  get_ar_datetype_q      GET_OT_TONIGHT 这三个都修改
      --当日班次内特殊  12:00-12:30   23:00-23:30
     IF     IN_TESHU = '1'   AND       TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTTOTIME
        AND     TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss') >= VAR_SHIFTFROMTIME   THEN
                          IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;


       --班前特殊 可能是属于昨天的特殊加班
     ELSIF     IN_TESHU = '1'   AND       TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<= VAR_SHIFTFROMTIME-4/24
      AND   VAR_IF_YEBAN >0  AND     TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss') >  VAR_PREVIOUS_SHIFTTOTIME   THEN
                   IN_AR_DATE_STR_TWO := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
      --班前特殊
     ELSIF     IN_TESHU = '1'   AND       TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<= VAR_SHIFTFROMTIME
        AND     TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss') >  VAR_PREVIOUS_SHIFTTOTIME   THEN
                          IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;
     ELSIF      TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_SHIFTFROMTIME
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTTOTIME  THEN
             IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;
            ---LGEHZ 急转班次，上个班次下班两个小时内的开始加班算上个班次的加班
     ELSIF     VAR_IF_YEBAN >0 AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_PERVIOUS_SHIFTFROMTIME
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_PREVIOUS_SHIFTTOTIME+3/24
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss') <VAR_SHIFTFROMTIME
              THEN
             IN_AR_DATE_STR_TWO :=  TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');

         ---急转班次， 下班三个小时内的开始加班算上个班次的加班
     ELSIF      TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_SHIFTFROMTIME
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTTOTIME+3/24
                AND     TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss') >  VAR_PREVIOUS_SHIFTTOTIME  THEN
             IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;
                   ---LGEHZ夜班休息来加班提前来了3小时
     ELSIF     VAR_IF_YEBAN >0 AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_SHIFTFROMTIME-2/24
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTTOTIME  THEN
             IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;
        ---LGEHZ夜班休息来加班提前来了一小时
     ELSIF      TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_SHIFTFROMTIME-2/24
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTTOTIME  THEN
             IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;
     ELSIF VAR_IF_YEBAN >0 THEN
                   IF TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTFROMTIME THEN
                     IN_AR_DATE_STR_TWO := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
                   END IF;

    /* ELSIF VAR_IF_YEBAN = 0 THEN
                   IF TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTFROMTIME-2/24 THEN
                     IN_AR_DATE_STR_TWO := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
                   END IF;    */
     ELSE
                   IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;


     END IF;



  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      IN_AR_DATE_STR_TWO := IN_DATE_STR;
  END;

  RETURN IN_AR_DATE_STR_TWO;
END ;
/

