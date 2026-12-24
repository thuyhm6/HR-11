CREATE OR REPLACE FUNCTION "GET_OT_LENGTH_SPC"(IN_PERSON_ID   VARCHAR2,
                                               IN_CPNY_ID     VARCHAR2,
                                               IN_AR_DATE_STR VARCHAR2,
                                               IN_OT_TYPE     VARCHAR2,
                                               IN_FROM_TIME   VARCHAR2,
                                               IN_OT_TIME     VARCHAR2,
                                               IN_DEDUCT_YN   VARCHAR2
                                               )
  RETURN NUMBER IS
  VAR_OT_LENGTH    NUMBER(4, 2) := 0;
  VAR_OT_LENGTH_1  NUMBER(4, 2) := 0;
  VAR_OT_LENGTH_2  NUMBER(4, 2) := 0;
  VAR_OT_LENGTH_3  NUMBER(4, 2) := 0;
  VAR_OT_LENGTH_4  NUMBER(4, 2) := 0;
  VAR_OT_LENGTH_TODAY NUMBER(4, 2) := 0;             --查询当天,已经申请加班总时长
  IN_FROM_TIME_FORMAT     VARCHAR2(20) := IN_FROM_TIME;
  IN_TO_TTME_FORMAT       VARCHAR2(20) := IN_OT_TIME;
  VAR_FROM_TIME    DATE;
  VAR_TO_TIME      DATE;
  VAR_FROM_TIME_DE DATE := TO_DATE(IN_AR_DATE_STR || ' ' || '12:00',
                                   'YYYY.MM.DD HH24:MI');
  VAR_TO_TIME_DE   DATE := TO_DATE(IN_AR_DATE_STR || ' ' || '13:00',
                                   'YYYY.MM.DD HH24:MI');
  VAR_POST_FAMILY  VARCHAR2(20);
  VAR_EMPID VARCHAR2(20);
  
  VAR_DEDUCT NUMBER(4, 2) := 0;
  VAR_LUNCH_FROM_TIME DATE;
  VAR_LUNCH_TO_TIME DATE;
  VAR_DINNER_FROM_TIME DATE;
  VAR_DINNER_TO_TIME DATE;
  VAR_SHIFT_FROM_TIME DATE;
  VAR_SHIFT_TO_TIME DATE;
  /******************************************************************************
     NAME:       GET_OT_LENGTH_SPC
     PURPOSE:    计算SPC加班时长

        34       法定假加班
        33       周末加班
        32       平时加班
        14015837  周末加班(调休)
        14015836  平时加班(调休)

        278597   特殊加班(法定日)
        277592   特殊加班(周末)
        218181   特殊加班(平时)
        14016212  特殊周末加班(调休)
        14016211  特殊平日加班(调休)

  ******************************************************************************/
BEGIN
    
  BEGIN
  
  IF IN_AR_DATE_STR >= '2026.08.01' THEN
  VAR_FROM_TIME_DE := TO_DATE(IN_AR_DATE_STR || ' ' || '12:10', 'YYYY.MM.DD HH24:MI');
  END IF;
  
  IF LENGTH(IN_TO_TTME_FORMAT) <= 5 THEN
  IF IN_FROM_TIME_FORMAT = 'null' THEN IN_FROM_TIME_FORMAT := '00:00'; END IF;
  IF IN_TO_TTME_FORMAT = 'null' THEN IN_TO_TTME_FORMAT := '00:00'; END IF;
    IF LENGTH(IN_FROM_TIME_FORMAT) = 4 THEN
       IN_FROM_TIME_FORMAT := '0'||IN_FROM_TIME_FORMAT;
    END IF;
    IF LENGTH(IN_TO_TTME_FORMAT) = 4 THEN
       IN_TO_TTME_FORMAT := '0'||IN_TO_TTME_FORMAT;
    END IF;
  
    IF IN_FROM_TIME_FORMAT > IN_TO_TTME_FORMAT THEN
      SELECT TO_DATE(IN_AR_DATE_STR || ' ' || IN_FROM_TIME_FORMAT,
                     'YYYY.MM.DD HH24:MI'),
             TO_DATE(IN_AR_DATE_STR || ' ' || IN_TO_TTME_FORMAT,
                     'YYYY.MM.DD HH24:MI') + 1
        INTO VAR_FROM_TIME, VAR_TO_TIME
        FROM DUAL;
    ELSE
      SELECT TO_DATE(IN_AR_DATE_STR || ' ' || IN_FROM_TIME_FORMAT,
                     'YYYY.MM.DD HH24:MI'),
             TO_DATE(IN_AR_DATE_STR || ' ' || IN_TO_TTME_FORMAT,
                     'YYYY.MM.DD HH24:MI')
        INTO VAR_FROM_TIME, VAR_TO_TIME
        FROM DUAL;
    END IF;
    ELSE
      VAR_FROM_TIME := TO_DATE(IN_FROM_TIME_FORMAT, 'YYYY.MM.DD HH24:MI');
      VAR_TO_TIME   := TO_DATE(IN_TO_TTME_FORMAT, 'YYYY.MM.DD HH24:MI');
    END IF;

    IF IN_OT_TYPE IN ('34','33') THEN
      IF VAR_FROM_TIME < VAR_FROM_TIME_DE AND
         VAR_TO_TIME <= VAR_FROM_TIME_DE THEN
        SELECT (VAR_TO_TIME - VAR_FROM_TIME) * 24
          INTO VAR_OT_LENGTH_1
          FROM DUAL;
      END IF;

      IF VAR_FROM_TIME < VAR_FROM_TIME_DE AND
         VAR_TO_TIME > VAR_FROM_TIME_DE THEN
        SELECT (VAR_FROM_TIME_DE - VAR_FROM_TIME) * 24
          INTO VAR_OT_LENGTH_2
          FROM DUAL;
      END IF;

      IF VAR_FROM_TIME <= VAR_TO_TIME_DE AND VAR_TO_TIME > VAR_TO_TIME_DE THEN
        SELECT (VAR_TO_TIME - VAR_TO_TIME_DE) * 24
          INTO VAR_OT_LENGTH_3
          FROM DUAL;
      END IF;

      IF VAR_FROM_TIME > VAR_TO_TIME_DE AND VAR_TO_TIME > VAR_TO_TIME_DE THEN
        SELECT (VAR_TO_TIME - VAR_FROM_TIME) * 24
          INTO VAR_OT_LENGTH_3
          FROM DUAL;
      END IF;

      VAR_OT_LENGTH := VAR_OT_LENGTH_1 + VAR_OT_LENGTH_2 + VAR_OT_LENGTH_3 +
                       VAR_OT_LENGTH_4;

      --周末法定加班 加班时间小于10小时包含晚饭时间 -0.5小时  17:00~1800
      IF IN_OT_TYPE = '33' AND VAR_OT_LENGTH < 14 THEN

        --周末节假日加班改成,手动选择,时长小于10小时,选择扣除,且时间段在17:00~18:00,-吃饭0.5小时
        IF IN_DEDUCT_YN = '1' AND CEIL(GET_AR_CROSSTIME(VAR_FROM_TIME,
                                                   VAR_TO_TIME,
                                                   TO_DATE(IN_AR_DATE_STR || ' 17:00:00','YYYY.MM.DD HH24:MI:SS'),
                                                   TO_DATE(IN_AR_DATE_STR || ' 18:00:00','YYYY.MM.DD HH24:MI:SS'))*24*60) >= 30 THEN

               VAR_OT_LENGTH := VAR_OT_LENGTH - 0.5;
            
        END IF;
        
        IF IN_DEDUCT_YN = '1'  THEN

               VAR_OT_LENGTH := VAR_OT_LENGTH - 0.5;
            
        END IF;
        
        IF VAR_OT_LENGTH > 5
         AND GET_AR_DATETYPE_REAL(IN_PERSON_ID,REPLACE(REPLACE(IN_AR_DATE_STR,'.','/'),'-','/'),IN_CPNY_ID) = '90000425'
          AND CEIL(GET_AR_CROSSTIME(VAR_FROM_TIME,
                                                   VAR_TO_TIME,
                                                   TO_DATE(IN_AR_DATE_STR || '08:00:00','YYYY.MM.DD HH24:MI:SS'),
                                                   TO_DATE(IN_AR_DATE_STR || '12:00:00','YYYY.MM.DD HH24:MI:SS'))*24*60) >= 240 THEN

          VAR_OT_LENGTH := VAR_OT_LENGTH - 4.67;

        END IF;
        
        IF VAR_OT_LENGTH > 5
         AND GET_AR_DATETYPE_REAL(IN_PERSON_ID,REPLACE(REPLACE(IN_AR_DATE_STR,'.','/'),'-','/'),IN_CPNY_ID) = '90000425'
          AND CEIL(GET_AR_CROSSTIME(VAR_FROM_TIME,
                                                   VAR_TO_TIME,
                                                   TO_DATE(IN_AR_DATE_STR || '20:00:00','YYYY.MM.DD HH24:MI:SS'),
                                                   TO_DATE(IN_AR_DATE_STR || '23:59:00','YYYY.MM.DD HH24:MI:SS'))*24*60) >= 220 THEN

          VAR_OT_LENGTH := VAR_OT_LENGTH - 4.67;

        END IF;

      END IF;

    ELSIF IN_OT_TYPE = '32' THEN

      SELECT (VAR_TO_TIME - VAR_FROM_TIME) * 24
        INTO VAR_OT_LENGTH
        FROM DUAL;
        
      /*平日减去班次时间*/   
     SELECT  MIN(END_DAY_OFFSET +
                     TO_DATE(IN_AR_DATE_STR || ' ' ||
                             TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                             'YYYY/MM/DD HH24:mi:ss')) LUNCH_FROM_TIME,

             Max(begin_DAY_OFFSET +
                 TO_DATE(IN_AR_DATE_STR || ' ' ||
                         TO_CHAR(A.FROM_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss'))  LUNCH_TO_TIME ,
                               
             MAX(END_DAY_OFFSET +
                 TO_DATE(IN_AR_DATE_STR || ' ' ||
                         TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss')) DINNER_FROM_TIME,
                               
             DECODE(MAX(B.OT_TIME_START),
                    NULL,
                    MAX(END_DAY_OFFSET +
                        TO_DATE(IN_AR_DATE_STR || ' ' ||
                                TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                'YYYY/MM/DD HH24:mi:ss')),
                    MAX(END_DAY_OFFSET +
                        TO_DATE(IN_AR_DATE_STR || ' ' || B.OT_TIME_START,
                                'YYYY/MM/DD HH24:mi:ss'))
                    ) DINNER_TO_TIME,
             MIN(BEGIN_DAY_OFFSET + TO_DATE(IN_AR_DATE_STR || ' ' ||
                         TO_CHAR(A.FROM_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss')) SHIFT_FROM_TIME,
             MAX(END_DAY_OFFSET + TO_DATE(IN_AR_DATE_STR || ' ' ||
                         TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss')) SHIFT_TO_TIME       
               INTO  VAR_LUNCH_FROM_TIME,
                     VAR_LUNCH_TO_TIME,
                     VAR_DINNER_FROM_TIME,
                     VAR_DINNER_TO_TIME,
                     VAR_SHIFT_FROM_TIME,
                     VAR_SHIFT_TO_TIME
            FROM AR_SHIFT020 A, AR_SHIFT010 B
           WHERE B.SHIFT_NO = A.SHIFT_NO
             AND A.SHIFT_NO = GET_AR_SHIFTNO(IN_PERSON_ID,REPLACE(REPLACE(IN_AR_DATE_STR,'.','/'),'-','/'),IN_CPNY_ID)
           GROUP BY A.ITEM_NO;
        
        /*如果申请包含班次时间,再次扣除*/
        IF VAR_FROM_TIME <= VAR_SHIFT_FROM_TIME AND VAR_TO_TIME >= VAR_SHIFT_TO_TIME THEN
          SELECT (VAR_SHIFT_TO_TIME - VAR_SHIFT_FROM_TIME )*24  + VAR_DEDUCT  INTO VAR_DEDUCT FROM DUAL ;
        END IF;
        IF VAR_FROM_TIME < VAR_SHIFT_FROM_TIME AND VAR_TO_TIME < VAR_SHIFT_TO_TIME AND VAR_TO_TIME > VAR_SHIFT_FROM_TIME THEN
          SELECT (VAR_TO_TIME - VAR_SHIFT_FROM_TIME )*24  + VAR_DEDUCT  INTO VAR_DEDUCT FROM DUAL ;
        END IF;
        IF VAR_FROM_TIME > VAR_SHIFT_FROM_TIME AND VAR_TO_TIME > VAR_SHIFT_TO_TIME AND VAR_FROM_TIME < VAR_SHIFT_TO_TIME THEN
          SELECT (VAR_SHIFT_TO_TIME - VAR_FROM_TIME )*24  + VAR_DEDUCT  INTO VAR_DEDUCT FROM DUAL ;
        END IF;
        
        IF VAR_DEDUCT > 0 THEN 
          VAR_OT_LENGTH := VAR_OT_LENGTH - VAR_DEDUCT;
        END IF;
        
      /*SELECT NVL(SUM(E.OT_APPLY_HOUR),0)
        INTO VAR_OT_LENGTH_TODAY
        FROM ESS_APPLY_OT E
       WHERE E.PERSON_ID = IN_PERSON_ID
         AND TO_CHAR(E.APPLY_OT_DATE,'YYYY/MM/DD') = REPLACE(REPLACE(IN_AR_DATE_STR,'.','/'),'-','/')
         AND E.AFFIRM_FLAG = 14014308
         AND E.CONFIRM_FLAG = 1;*/
         
        /*前台申请者勾选如果吃饭扣0.5小时*/
        IF IN_DEDUCT_YN = '1'-- AND (VAR_OT_LENGTH + VAR_OT_LENGTH_TODAY) < 2.5
         -- AND (GET_AR_SHIFTNO(IN_PERSON_ID,REPLACE(REPLACE(IN_AR_DATE_STR,'.','/'),'-','/'),IN_CPNY_ID) = '14015888'
               --OR GET_AR_SHIFTNO(IN_PERSON_ID,REPLACE(REPLACE(IN_AR_DATE_STR,'.','/'),'-','/'),IN_CPNY_ID) = '217883') 
          AND CEIL(GET_AR_CROSSTIME(VAR_FROM_TIME,
                                                   VAR_TO_TIME,
                                                   TO_DATE(IN_AR_DATE_STR || '17:30:00','YYYY.MM.DD HH24:MI:SS'),
                                                   TO_DATE(IN_AR_DATE_STR || '18:00:00','YYYY.MM.DD HH24:MI:SS'))*24*60) >= 30 THEN

          VAR_OT_LENGTH := VAR_OT_LENGTH - 0.5;

        END IF;
        
        IF IN_DEDUCT_YN = '1' AND CEIL(GET_AR_CROSSTIME(VAR_FROM_TIME,
                                                   VAR_TO_TIME,
                                                   TO_DATE(IN_AR_DATE_STR || ' 05:30:00','YYYY.MM.DD HH24:MI:SS'),
                                                   TO_DATE(IN_AR_DATE_STR || ' 06:00:00','YYYY.MM.DD HH24:MI:SS'))*24*60) >= 30 THEN

               VAR_OT_LENGTH := VAR_OT_LENGTH - 0.5;
            
        END IF;
        
        

    ELSE

        SELECT (VAR_TO_TIME - VAR_FROM_TIME) * 24
          INTO VAR_OT_LENGTH
          FROM DUAL;

    END IF;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_OT_LENGTH := 0;
  END;

  RETURN VAR_OT_LENGTH;
END;
/

