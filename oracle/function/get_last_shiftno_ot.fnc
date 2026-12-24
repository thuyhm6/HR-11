CREATE OR REPLACE FUNCTION "GET_LAST_SHIFTNO_OT" (VAR_CPNY_ID      VARCHAR2,
                                       IN_PERSON_ID    VARCHAR2,
                                       IN_START_TIME   VARCHAR2,
                                       IN_END_TIME     VARCHAR2,
                                       IN_APPLY_TYPE_CODE VARCHAR2,
                                       IN_END_OFFSET   VARCHAR2,IN_TESHU VARCHAR2,IN_DATE_TYPE VARCHAR2)

 RETURN VARCHAR2 IS

  VAR_IF_YEBAN               NUMBER;
    VAR_IF_YEBAN_TEMP               NUMBER;
  V_MINUS NUMBER;
  V_DATE  DATE;
  V_RETURN     VARCHAR2(30);
  VAR_SHIFTNO  VARCHAR2(30);
  V_ADD   NUMBER := 0;
  V_MONTH_STR VARCHAR2(6);
  V_IF     VARCHAR2(30);
  V_AR_STARTDATE        DATE; --  考勤开始日期
  V_AR_ENDDATE          DATE;  --考勤结束日期
  V_START_DAY NUMBER; --考勤开始日子
  V_END_DAY   NUMBER; --考勤结束日子
  VAR_SHIFTNO_CUR NUMBER;
  YESTOD     DATE; --昨天日期
  LASTOTDATE DATE; --上一个工作日日期

  IN_DDATE   DATE; ---当前日期
  IN_DATETYPE      VARCHAR2(30);
  IN_CPNY_ID         VARCHAR2(30);
  VAR_TWO          NUMBER;
  V_CARD_FLAG      NUMBER;
  IF_TESHU         NUMBER;--批量加班package用
  /*
    CREATE_DATE: 2014-12-9
    BY:wangqiang
    LGEND法人用 今天之前的加班必须在今天10:30之前申请
    获取加班时数根据班次号判断    by:所有法人使用

  **/

BEGIN




  BEGIN


       IF VAR_CPNY_ID IS NULL OR  VAR_CPNY_ID = '' THEN

       IN_CPNY_ID :='LGECH';
       ELSE
            IN_CPNY_ID :=VAR_CPNY_ID;
       END IF;

       BEGIN
           select NVL(CARD_FLAG,0)
             INTO V_CARD_FLAG
             from ar_item_param m, sy_code c
            where m.apply_type = c.code_no
              and c.parent_code_no = '31'
              and m.cpny_id = IN_CPNY_ID
              AND M.APPLY_TYPE = IN_APPLY_TYPE_CODE
              AND ROWNUM = 1;

     EXCEPTION
     WHEN NO_DATA_FOUND THEN
     V_CARD_FLAG :=1;
     END;
     IF V_CARD_FLAG =0 THEN
         VAR_SHIFTNO :='TESHU';

                RETURN VAR_SHIFTNO;
     END IF;

    --昨天日期
/** START:  DATE:2015/3/2   批量加班package用   **/
    IF IN_DATE_TYPE = 'BATCH' THEN
         SELECT COUNT(*) INTO IF_TESHU FROM ESS_OT_CODE_MAPPING CC WHERE
  CC.TESHU_YN=1 AND CC.OT_TYPE_CODE = IN_TESHU;
                IF IF_TESHU > 0 THEN
                 VAR_SHIFTNO :='TESHU';
                 RETURN VAR_SHIFTNO;

                END IF;

    END IF;
/** END:  DATE:2015/3/2  **/

    VAR_TWO :=0;

    IN_DDATE :=TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD')  ;
    V_DATE  := TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD')   - 1;
    YESTOD  := V_DATE;


    IF IN_DATE_TYPE IS NOT NULL AND IN_DATE_TYPE<>'' THEN

    IN_DATETYPE :=  IN_DATE_TYPE;
    ELSE

       IN_DATETYPE :=  GET_AR_DATETYPE_W(IN_PERSON_ID, TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'), 'YYYY/MM/DD')
                                           ,IN_CPNY_ID, IN_START_TIME ,
                     IN_TESHU);
    END IF;



   VAR_SHIFTNO_CUR :=    GET_AR_SHIFTNO(IN_PERSON_ID, TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'), 'YYYY/MM/DD'), IN_CPNY_ID);

    V_MINUS := 1;


    IF  IN_DATETYPE != '1440' THEN



    SELECT A.START_DAY, A.END_DAY
    INTO V_START_DAY, V_END_DAY
    FROM AR_STATISTIC_EMPTYPE T, AR_STATISTIC_DATE A
   WHERE T.STAT_NO = A.STAT_NO(+)
     AND T.STAT_NO = get_ar_statno(IN_PERSON_ID,IN_CPNY_ID)
     AND T.CPNY_ID = IN_CPNY_ID
     AND ROWNUM = 1;







      BEGIN
        SELECT COUNT(*)
          INTO VAR_IF_YEBAN
          FROM AR_SHIFT010 A, AR_SHIFT020 B
         WHERE A.SHIFT_NO = B.SHIFT_NO
           AND A.CPNY_ID = IN_CPNY_ID
                AND NVL(B.END_DAY_OFFSET,0) >0
         --  AND get_global_name(A.SHIFT_NO, 'zh') LIKE '%夜%'
           and A.SHIFT_NO = VAR_SHIFTNO_CUR
          AND ROWNUM=1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          VAR_IF_YEBAN := 0;

      END;


    LOOP
      SELECT CASE
               WHEN nvl(GET_AR_DATETYPE(IN_PERSON_ID,
                                        TO_CHAR(V_DATE, 'YYYY/MM/DD'),
                                        IN_CPNY_ID),
                        0) = '1440' THEN
                1
               ELSE
                2
             END
        INTO V_ADD

        FROM DUAL;

      IF V_ADD = 1 THEN

        ---上一个工作日的日期
        LASTOTDATE := V_DATE;

        VAR_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID, TO_CHAR(LASTOTDATE,'YYYY/MM/DD'),
        IN_CPNY_ID);

                     BEGIN
                          SELECT COUNT(*)
                            INTO VAR_IF_YEBAN_TEMP
                            FROM AR_SHIFT010 A, AR_SHIFT020 B
                           WHERE A.SHIFT_NO = B.SHIFT_NO
                             AND A.CPNY_ID = IN_CPNY_ID
                                  AND NVL(B.END_DAY_OFFSET,0) >0
                           --  AND get_global_name(A.SHIFT_NO, 'zh') LIKE '%夜%'
                             and A.SHIFT_NO = VAR_SHIFTNO
                            AND ROWNUM=1;
                        EXCEPTION
                          WHEN NO_DATA_FOUND THEN
                            VAR_IF_YEBAN := 0;
                  --班次是夜班休息 就找夜班
                  ---班次是休息    白班
                    END;

                IF VAR_IF_YEBAN > 0 THEN --是夜班休息


                        IF  VAR_IF_YEBAN_TEMP =0 THEN --但平日不是夜班
                              V_MINUS := V_MINUS + 1;
                              V_DATE  := V_DATE - V_MINUS;
                              V_ADD   := 2;
                              IF V_MINUS >= 60 THEN  ---往前找60天都没找到对应的班次，那就从头往后找
                                 VAR_TWO := 1;
                                   V_ADD   := 1;
                              END IF;
                        END IF;
                ELSE  ---白班休息




                         IF  VAR_IF_YEBAN_TEMP =1 THEN --但不是平日
                              V_MINUS := V_MINUS + 1;
                              V_DATE  := V_DATE - V_MINUS;
                              V_ADD   := 2;
                                IF V_MINUS >= 60 THEN
                                 VAR_TWO := 1;
                                   V_ADD   := 1;
                              END IF;
                        END IF;


                END IF;
      ELSE

      V_MINUS := V_MINUS + 1;

      IF V_MINUS >= 60 THEN  ---往前找60天都没找到对应的班次，那就从头往后找
                                 VAR_TWO := 1;
                                   V_ADD   := 1;
       END IF;
      DBMS_OUTPUT.PUT_LINE('V_DATE ' || V_DATE ||'V_MINUS:'||V_MINUS);
      V_DATE  := V_DATE - V_MINUS;


      END IF;


      EXIT WHEN V_ADD = 1;

    END LOOP;
    ELSE
     VAR_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID, TO_CHAR(IN_DDATE,'YYYY/MM/DD'), IN_CPNY_ID);
     END IF;

 IF VAR_TWO  = 1 THEN  ---往前找60天都没找到对应的班次，那就从头往后找

           VAR_SHIFTNO :=  GET_LAST_SHIFTNO_OT_W(IN_CPNY_ID,
                                       IN_PERSON_ID,
                                       IN_START_TIME,
                                       IN_END_TIME,
                                       IN_END_OFFSET,
                                       IN_END_OFFSET,IN_TESHU,IN_DATE_TYPE);


   END IF;

  END;




  IF  IN_TESHU = '1' THEN
  VAR_SHIFTNO :='TESHU';
  END IF;

    RETURN VAR_SHIFTNO;

  END;
/

