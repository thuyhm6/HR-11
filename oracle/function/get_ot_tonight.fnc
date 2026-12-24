CREATE OR REPLACE FUNCTION "GET_OT_TONIGHT" (IN_FROM_TIME       VARCHAR2,
                                          IN_AR_DATE_STR    VARCHAR2, --APPLY_OT_DATE
                                          IN_PERSON_ID      VARCHAR2, --
                                          IN_KUADAY         VARCHAR2,
                                          IN_TYPE_CODE      VARCHAR2,
                                          IN_TESHU        VARCHAR2,
                                          IN_ADJUST_YN     VARCHAR2,
                                          VAR_OT_PLACE_TYPE VARCHAR2,
                                          VAR_CPNY_ID       VARCHAR2,
                                          IN_FLAG           VARCHAR2)

 RETURN VARCHAR2 IS

  V_OT_TYPE VARCHAR2(40);
VAR_GROUP   VARCHAR2(20);

  VAR_SHIFTNO          AR_SHIFT010.SHIFT_NO%TYPE; --员工当日班次号
  VAR_PREVIOUS_SHIFTNO AR_SHIFT010.SHIFT_NO%TYPE; --员工前日班次号


  VAR_SHIFTFROMTIME          DATE; --当天应工作开始时间
  VAR_SHIFTTOTIME            DATE; --当天应工作结束时间
  VAR_PERVIOUS_SHIFTFROMTIME DATE; --前日班次开始时间
  VAR_PREVIOUS_SHIFTTOTIME   DATE; --前日班次结束时间
 -- VAR_NEXT_SHIFTFROMTIME     DATE; --次日班次开始时间
  V_RETURN_DATE              VARCHAR2(20);
  VAR_IF_YEBAN               NUMBER;
  VAR_IF_YEBAN_TODAY          NUMBER;
  VAR_DATATYPE               VARCHAR2(20);
  VAR_FINAL_CODE             VARCHAR2(20);
  V_TIAOXIU_FLAG             NUMBER;

  VAR_DATETYPE          NUMBER;
  VAR_DATETYPE_CALENDAR NUMBER;
   IN_CPNY_ID             VARCHAR2(20);


  IN_AR_DATE_STR_TWO             VARCHAR2(20);

  /******************************************************************************
     NAME:
     PURPOSE:    根据加班日期类型等判断考勤日
     BY:wangqiang
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        02/17/2006   wangqiang       1. Created this function.


  ******************************************************************************/
BEGIN
  BEGIN
  IF  VAR_CPNY_ID IS NULL OR VAR_CPNY_ID = '' THEN
  IN_CPNY_ID := 'LGECH';
  ELSE
  IN_CPNY_ID  := VAR_CPNY_ID;

  END IF;
  IF  IN_CPNY_ID = 'LGECH' THEN
        	V_OT_TYPE :=  IN_TYPE_CODE;
		     V_RETURN_DATE :=  IN_AR_DATE_STR;
                IF IN_FLAG = 'A' THEN
               RETURN V_OT_TYPE;
            ELSE
               RETURN V_RETURN_DATE;
            END IF;
    END IF;



   IN_AR_DATE_STR_TWO := IN_AR_DATE_STR;
   VAR_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID, IN_AR_DATE_STR, IN_CPNY_ID);
   VAR_PREVIOUS_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID,
                                         TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY-MM-DD') - 1,'YYYY/MM/DD'),
                                         IN_CPNY_ID);

      BEGIN
        SELECT COUNT(*)
          INTO VAR_IF_YEBAN
          FROM AR_SHIFT010 A, AR_SHIFT020 B
         WHERE A.SHIFT_NO = B.SHIFT_NO
           AND A.CPNY_ID = IN_CPNY_ID
                     AND NVL(B.END_DAY_OFFSET,0) >0
        --   AND get_global_name(A.SHIFT_NO, 'zh') LIKE '%夜%'
           and A.SHIFT_NO = VAR_PREVIOUS_SHIFTNO
          AND ROWNUM=1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          VAR_IF_YEBAN := 0;

      END;

        BEGIN
        SELECT COUNT(*)
          INTO VAR_IF_YEBAN_TODAY
          FROM AR_SHIFT010 A, AR_SHIFT020 B
         WHERE A.SHIFT_NO = B.SHIFT_NO
           AND A.CPNY_ID = IN_CPNY_ID
                     AND NVL(B.END_DAY_OFFSET,0) >0
         --  AND get_global_name(A.SHIFT_NO, 'zh') LIKE '%夜%'
           and A.SHIFT_NO = VAR_SHIFTNO
           AND ROWNUM=1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          VAR_IF_YEBAN_TODAY := 0;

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

             ---LGEHZ 急转班次，上个班次下班两个小时内的开始加班算上个班次的加班
     ELSIF     VAR_IF_YEBAN >0 AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_PERVIOUS_SHIFTFROMTIME
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_PREVIOUS_SHIFTTOTIME+3/24
                    AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss') <VAR_SHIFTFROMTIME then
                       IN_AR_DATE_STR_TWO := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
               ---急转班次， 下班三个小时内的开始加班算上个班次的加班
     ELSIF      TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_SHIFTFROMTIME
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTTOTIME+ 3/24
                     AND     TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss') >  VAR_PREVIOUS_SHIFTTOTIME
                 THEN
             IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;
                   ---LGEHZ夜班休息来加班提前来了3小时
     ELSIF     VAR_IF_YEBAN >0 AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_SHIFTFROMTIME-2/24
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTTOTIME  THEN
             IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;
        ---LGEHZ夜班休息来加班提前来了一小时
     ELSIF      TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_SHIFTFROMTIME-1/24
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTTOTIME  THEN
             IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;
     ELSIF      TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')>=VAR_SHIFTFROMTIME
                AND TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTTOTIME  THEN
             IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;
     ELSIF VAR_IF_YEBAN >0 THEN
                   IF TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTFROMTIME THEN
                     IN_AR_DATE_STR_TWO := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
                   END IF;

  /*   ELSIF VAR_IF_YEBAN = 0 THEN
                   IF TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:mi:ss')<VAR_SHIFTFROMTIME-2/24 THEN
                     IN_AR_DATE_STR_TWO := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
                   END IF;   */
     ELSE
                   IN_AR_DATE_STR_TWO := IN_AR_DATE_STR ;


     END IF;



    -- 取排班表中的数据类型

     EXECUTE IMMEDIATE
           ' SELECT AR_SHIFT010.DATATYPE ' ||
           '   FROM AR_SHIFT010, AR_SCHEDULE_' || IN_CPNY_ID || ' AR_SCHEDULE ' ||
           '  WHERE AR_SHIFT010.SHIFT_NO = AR_SCHEDULE.SHIFT_NO ' ||
           '    AND AR_SCHEDULE.PERSON_ID = :PERSON_ID ' ||
           '    AND TO_DATE(AR_SCHEDULE.AR_DATE_STR,''YYYY-MM-DD'') = TO_DATE(:AR_DATE_STR,''YYYY-MM-DD'') '
         INTO VAR_DATETYPE
         USING IN_PERSON_ID, IN_AR_DATE_STR_TWO ;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_DATETYPE := NULL;
  END;
IF VAR_DATETYPE IS NULL  THEN

                      SELECT SHIFT_NO INTO VAR_GROUP FROM HR_EMPLOYEE E WHERE E.PERSON_ID=IN_PERSON_ID ;

                 IF  VAR_GROUP IS NOT NULL THEN

                 BEGIN
                   SELECT
                          T2.DATATYPE INTO VAR_DATETYPE
                     FROM AR_CALENDER_GROUP T1, AR_SHIFT010 T2
                    WHERE T1.SHIFT_NO = T2.SHIFT_NO
                      AND T1.GROUP_ID = VAR_GROUP
                      AND T1.AR_DATE_STR = IN_AR_DATE_STR_TWO
                      AND ROWNUM=1;


                        EXCEPTION
                          WHEN NO_DATA_FOUND THEN
                            VAR_DATETYPE := NULL;
                        END;

                 END IF;
      END IF;
  BEGIN
    -- 取公司日历表中的数据类型
    SELECT TYPEID
      INTO VAR_DATETYPE_CALENDAR
      FROM AR_CALENDER
     WHERE DDATE = TO_DATE(IN_AR_DATE_STR_TWO, 'YYYY/MM/DD')
       AND CPNY_ID = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_DATETYPE_CALENDAR := NULL;
  END;

  -- 如果为节假日更新数据类型为法定假加班
  IF VAR_DATETYPE_CALENDAR = 1442 OR VAR_DATETYPE IS NULL THEN
    VAR_DATETYPE := VAR_DATETYPE_CALENDAR;
  END IF;
--- 如果考勤日是当天
  IF  VAR_DATETYPE = 1440  AND IN_CPNY_ID <> 'LGECH'  THEN



            BEGIN
              SELECT DISTINCT SS.OT_TYPE_CODE
                INTO VAR_FINAL_CODE
                FROM ESS_OT_CODE_MAPPING SS
               WHERE 1 = 1
                 AND SS.APPLY_TYPE_CODE = '32'

                 AND SS.OT_PLACE_TYPE = nvl(VAR_OT_PLACE_TYPE, 'INSIDE')
                 AND SS.TESHU_YN = NVL(IN_TESHU, '0')
                 AND SS.ADJUST_YN = NVL(IN_ADJUST_YN, '0')

                 AND ROWNUM = 1;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_FINAL_CODE := '32';


            END;

  ELSIF   VAR_DATETYPE = 1441 AND IN_CPNY_ID <> 'LGECH'  THEN

          IF  IN_CPNY_ID <> 'LGETA' THEN
              VAR_IF_YEBAN_TODAY := 0;
              VAR_IF_YEBAN := 0;
          END IF;

          IF    IN_AR_DATE_STR = IN_AR_DATE_STR_TWO  THEN   --考勤日是当天
          BEGIN
             SELECT DISTINCT SS.OT_TYPE_CODE INTO VAR_FINAL_CODE
			                   FROM ESS_OT_CODE_MAPPING SS
		                             	 WHERE 1=1
			       AND   SS.APPLY_TYPE_CODE = '33'
			       AND SS.OT_PLACE_TYPE = nvl(VAR_OT_PLACE_TYPE,'INSIDE')
               AND SS.TESHU_YN=NVL(IN_TESHU,'0')
               AND SS.ADJUST_YN = NVL(IN_ADJUST_YN,'0')
               AND SS.YEBAN_YN = NVL(VAR_IF_YEBAN_TODAY,'0')
               AND ROWNUM=1;
             EXCEPTION
                     WHEN NO_DATA_FOUND THEN
                     VAR_FINAL_CODE := '33' ;

            END;

           ELSE

                --考勤日不一样，前日应是夜班


                   BEGIN
                      SELECT DISTINCT SS.OT_TYPE_CODE INTO VAR_FINAL_CODE
        			                   FROM ESS_OT_CODE_MAPPING SS
        		                             	 WHERE 1=1
        			       AND   SS.APPLY_TYPE_CODE = '33'

        			         AND SS.OT_PLACE_TYPE = nvl(VAR_OT_PLACE_TYPE,'INSIDE')
                       AND SS.TESHU_YN=NVL(IN_TESHU,'0')
                       AND SS.ADJUST_YN = NVL(IN_ADJUST_YN,'0')
                       AND SS.YEBAN_YN = NVL(VAR_IF_YEBAN,'0')
                       AND ROWNUM=1;
                     EXCEPTION
                             WHEN NO_DATA_FOUND THEN
                             VAR_FINAL_CODE := '33' ;
             END;

           END IF;


  ELSIF   VAR_DATETYPE = 1442 AND IN_CPNY_ID <> 'LGECH' THEN

              IF  IN_CPNY_ID <> 'LGETA'   THEN
                        VAR_IF_YEBAN_TODAY :=0;
                        VAR_IF_YEBAN := 0;
              END IF;


         IF    IN_AR_DATE_STR = IN_AR_DATE_STR_TWO    THEN

          BEGIN
             SELECT DISTINCT SS.OT_TYPE_CODE INTO VAR_FINAL_CODE
			                   FROM ESS_OT_CODE_MAPPING SS
		                             	 WHERE 1=1
			       AND   SS.APPLY_TYPE_CODE = '34'

			         AND SS.OT_PLACE_TYPE = nvl(VAR_OT_PLACE_TYPE,'INSIDE')
               AND SS.TESHU_YN=NVL(IN_TESHU,'0')
               AND SS.ADJUST_YN = NVL(IN_ADJUST_YN,'0')
               AND SS.YEBAN_YN = NVL(VAR_IF_YEBAN_TODAY,'0')
               AND ROWNUM=1;
             EXCEPTION
                     WHEN NO_DATA_FOUND THEN
                     VAR_FINAL_CODE := '34' ;

            END;

         ELSE
         --考勤日不一样，前日应是夜班

          BEGIN
             SELECT DISTINCT SS.OT_TYPE_CODE INTO VAR_FINAL_CODE
			                   FROM ESS_OT_CODE_MAPPING SS
		                             	 WHERE 1=1
			       AND   SS.APPLY_TYPE_CODE = '34'

			         AND SS.OT_PLACE_TYPE = nvl(VAR_OT_PLACE_TYPE,'INSIDE')
               AND SS.TESHU_YN=NVL(IN_TESHU,'0')
               AND SS.ADJUST_YN = NVL(IN_ADJUST_YN,'0')
               AND SS.YEBAN_YN = NVL(VAR_IF_YEBAN,'0')
               AND ROWNUM=1;
             EXCEPTION
                     WHEN NO_DATA_FOUND THEN
                     VAR_FINAL_CODE := '34' ;

            END;




         END IF;

  END IF;

   IF  IN_CPNY_ID = 'LGECH' THEN
        	V_OT_TYPE :=  IN_TYPE_CODE;
		     V_RETURN_DATE :=  IN_AR_DATE_STR;
    ELSE
    	V_OT_TYPE :=VAR_FINAL_CODE;
     V_RETURN_DATE :=  IN_AR_DATE_STR_TWO ;
    END IF;

    IF IN_FLAG = 'A' THEN
       RETURN V_OT_TYPE;
    ELSE
       RETURN V_RETURN_DATE;
    END IF;



 END;
/

