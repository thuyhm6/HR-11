CREATE OR REPLACE PROCEDURE "VALIDATE_OT_APPLY_APPLY" (IN_PERSON_ID VARCHAR2,
                                                 IN_APPLY_OT_DATE VARCHAR2,
                                                 IN_FROM_TIME     VARCHAR2,
                                                 IN_TO_TIME       VARCHAR2,
                                                 IN_CPNY_ID       VARCHAR2,
                                                 IN_TESHU        VARCHAR2,
                                                 IN_APPLY_NO           VARCHAR2,--备用字段
                                                 IN_TWO_LENGTH           VARCHAR2,
                                                 IN_FLAG          VARCHAR2, --'APPLY'
                                                 IN_TIME_TYPE     VARCHAR2,
                                                 IN_OT_TYPE_CODE     VARCHAR2,
                                                 IN_EMP_TYPE_CODE      VARCHAR2,
                                                 IN_FLAG4     VARCHAR2,
                                                 IN_FLAG5     VARCHAR2,
                                              V_OUTPUT_STR     OUT VARCHAR2, V_OUTPUT_STRING     OUT VARCHAR2) IS


--加班申请验证存储
   V_COUNT       NUMBER:=0;
   V_FROM_TIME   DATE;      --加班开始时间
   V_TO_TIME     DATE;    ---加班结束时间
   V_ADJUST_YN   NUMBER:=0;  --是否调休
   V_OT_LENGTH   NUMBER;
   IN_TWO        NUMBER;  --当前申请时数
   V_TESHU_COUNT       NUMBER;    --LGETA判断特殊加班只能申请0.5小时

   IN_POSITION         VARCHAR2(30);   --LGEHZ法人根据职责判断
   V_WEEK_NUMBER       VARCHAR2(30);   --周六和周日限制不同
   IN_DATE_TYPE         VARCHAR2(30);
   V_OT_NUM            NUMBER; --  此法人是否有此加班类型
   V_SHIFTNO           VARCHAR2(30);  --LGEQH技能职常白班申请不可小于17：30
     /******************************************************************************
     NAME:       VALIDATE_OT_APPLY
     PURPOSE:   加班的验证

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        1/26/2015   wangqiang       1. Created this PROCEDURE.

  ******************************************************************************/


BEGIN


      V_FROM_TIME :=  to_date(IN_FROM_TIME,'yyyy/mm/dd hh24:mi:ss');
      V_TO_TIME   :=  to_date(IN_TO_TIME,'yyyy/mm/dd hh24:mi:ss');
      IN_TWO   := NVL(TO_NUMBER(IN_TWO_LENGTH),0);
      V_OUTPUT_STR := 'A';




      ----APPLY  代表属于加班申请的验证
           IF IN_FLAG = 'APPLY' THEN
                           IF  IN_CPNY_ID = 'LGECH' THEN
                             BEGIN
                                             SELECT nvl(GET_AR_DATETYPE(IN_PERSON_ID,
                                                                        IN_APPLY_OT_DATE,
                                                                        IN_CPNY_ID),
                                                        0)
                                               INTO IN_DATE_TYPE
                                               FROM DUAL;
                                EXCEPTION
                                           WHEN NO_DATA_FOUND THEN
                                     IN_DATE_TYPE :=1440;
                                      END;
                           ELSE
                                     BEGIN
                                           SELECT nvl(GET_AR_DATETYPE_W(IN_PERSON_ID,
                                                                        IN_APPLY_OT_DATE,
                                                                        IN_CPNY_ID,
                                                                        IN_FROM_TIME,
                                                                        IN_TESHU),
                                                      0)
                                             INTO IN_DATE_TYPE
                                             FROM DUAL;
                                       EXCEPTION
                                                           WHEN NO_DATA_FOUND THEN
                                               IN_DATE_TYPE :=1440;
                                         END;

                           END IF;


                --1.查询此法人是否有此加班类型
                   BEGIN
                      select count(*) into  V_OT_NUM
                        from sy_code c, sy_code_param m
                       where c.code_no = m.code_no
                         and c.parent_code_no = '31'
                         and m.cpny_id = IN_CPNY_ID
                         and c.code_no = IN_OT_TYPE_CODE;
                          EXCEPTION
                                   WHEN NO_DATA_FOUND THEN
                       V_OT_NUM :=0;
                        END;

                    IF V_OT_NUM =0 THEN

                           V_OUTPUT_STR :='F';
                           V_OUTPUT_STRING :='申请失败:当前法人没有配置此加班类型,请联系管理员或考勤担当！';


                    END IF;





               /*
                           1.事务职： 周末加班每个月最多24H付薪， 超出部分不算加班费，也不能倒休。
              * 周末加班必须在系统做申请，参照打卡和申请数据交集
                -加班小时数 ≦ 24H 时，按实际加班小时数计算加班费。
                -加班小时数 > 24H 时, 不算加班费，也不能申请倒休。
               */




               IF    IN_CPNY_ID = 'LGEQD'   AND IN_EMP_TYPE_CODE = '211792'  AND V_OUTPUT_STR <> 'F'

                THEN
                         SELECT nvl(get_total_weekend(IN_PERSON_ID,IN_CPNY_ID,IN_APPLY_OT_DATE),0)  INTO  V_OT_LENGTH
		               FROM DUAL;
                  IF V_OT_LENGTH + NVL(IN_TWO,0)>24 AND  V_OUTPUT_STR <>'F' AND IN_DATE_TYPE = '1441' THEN
                        V_OUTPUT_STR :='F';
                           V_OUTPUT_STRING :='申请失败:周末加班每月申请不可超过24小时,您之前已申请'||V_OT_LENGTH||'小时,合计当前'||V_OT_LENGTH + NVL(IN_TWO,0)||'小时。';

                    END IF;

                ELSIF    IN_CPNY_ID = 'LGEND'   AND IN_EMP_TYPE_CODE = '211792' AND IN_APPLY_NO <> '1'

                THEN
                         SELECT nvl(get_total_weekend(IN_PERSON_ID,IN_CPNY_ID,IN_APPLY_OT_DATE),0)  INTO  V_OT_LENGTH
		               FROM DUAL;
                  IF V_OT_LENGTH + NVL(IN_TWO,0)>24 AND  V_OUTPUT_STR <>'F' AND IN_DATE_TYPE = '1441' THEN
                        V_OUTPUT_STR :='F';
                           V_OUTPUT_STRING :='申请失败:周末加班每月申请不可超过24小时,您之前已申请'||V_OT_LENGTH||'小时,合计当前'||V_OT_LENGTH + NVL(IN_TWO,0)||'小时,可申请周末调休';

                    END IF;

                    --IN_APPLY_NO 代表调休
              ELSIF    IN_CPNY_ID = 'LGEHN'   AND IN_EMP_TYPE_CODE = '211792' AND IN_APPLY_NO <> '1'

                THEN
                         SELECT nvl(get_total_weekend(IN_PERSON_ID,IN_CPNY_ID,IN_APPLY_OT_DATE),0)  INTO  V_OT_LENGTH
		               FROM DUAL;
                  IF V_OT_LENGTH + NVL(IN_TWO,0)>36 AND  V_OUTPUT_STR <>'F' AND IN_DATE_TYPE = '1441' THEN
                        V_OUTPUT_STR :='F';
                           V_OUTPUT_STRING :='申请失败:周末加班每月申请不可超过36小时,您之前已申请'||V_OT_LENGTH||'小时,合计当前'||V_OT_LENGTH + NVL(IN_TWO,0)||'小时,可申请周末调休';

                    END IF;
               ELSIF     (IN_CPNY_ID = 'LGEYT' OR  IN_CPNY_ID = 'LGEQD')  AND IN_EMP_TYPE_CODE = '211792'  AND V_OUTPUT_STR <> 'F'

                THEN
                  SELECT nvl(get_total_weekend(IN_PERSON_ID,
                                               IN_CPNY_ID,
                                               IN_APPLY_OT_DATE),
                             0)
                    INTO V_OT_LENGTH
                    FROM DUAL;
                  IF V_OT_LENGTH + NVL(IN_TWO, 0) > 24 AND
                     V_OUTPUT_STR <> 'F' AND IN_DATE_TYPE = '1441' THEN
                    V_OUTPUT_STR    := 'F';
                    V_OUTPUT_STRING := '申请失败:周末加班每月申请不可超过24小时,您之前已申请' ||
                                       V_OT_LENGTH || '小时,合计当前' ||
                                       V_OT_LENGTH + NVL(IN_TWO, 0) ||
                                       '小时。';


                  END IF;
            ELSIF     (IN_CPNY_ID = 'LGEYT' OR  IN_CPNY_ID = 'LGEQD')  AND V_OUTPUT_STR <> 'F' AND (IN_OT_TYPE_CODE = '141471' OR
                        IN_OT_TYPE_CODE = '141472')  THEN



                    V_OUTPUT_STRING := '申请失败:公司规定不允许申请调休。';
                                       V_OUTPUT_STR := 'F';

               ELSIF   IN_CPNY_ID = 'LGETA'   AND V_OUTPUT_STR <> 'F'  AND IN_TESHU = '1' AND IN_TWO <> 0.5 THEN

                     V_OUTPUT_STR :='F';
                     V_OUTPUT_STRING :='申请失败：特殊加班只能申请0.5小时,您申请的时数是'||IN_TWO||'小时。';

               --  管理职周末加班: 8小时
               ELSIF   IN_CPNY_ID = 'LGEQH'   AND V_OUTPUT_STR <> 'F'  AND  IN_DATE_TYPE = '1440' AND IN_TESHU <> 1    THEN


                  Begin
                          select get_ar_shiftno(IN_PERSON_ID,
                                                IN_APPLY_OT_DATE,
                                                IN_CPNY_ID)
                            INTO V_SHIFTNO
                            from dual;
                        exception
                          when no_data_found then
                            V_SHIFTNO := 0;
                        end;


                        --LGEQH技能职常白班申请不可小于17：30

                       IF V_SHIFTNO ='218343'   and TO_NUMBER(TO_CHAR(to_date(IN_FROM_TIME,'yyyy/mm/dd hh24:mi:ss'),'HH24MI'))<1730   AND IN_EMP_TYPE_CODE = '211794' THEN
                            V_OUTPUT_STR :='F';
                            V_OUTPUT_STRING :='技能职常白班加班开始时间不可小于 17：30!';

                       END IF;

              ELSIF   IN_CPNY_ID = 'LGEHZ'  AND V_OUTPUT_STR <> 'F'   THEN
                   BEGIN
                      select  NVL(E.POSITION_NO,'0') INTO IN_POSITION  from hr_employee e where e.cpny_id=IN_CPNY_ID
                      AND PERSON_ID=IN_PERSON_ID;
                     EXCEPTION
                      WHEN NO_DATA_FOUND THEN

                      IN_POSITION :=NULL;
                      END;


                IF  IN_DATE_TYPE = '1440'   AND V_OUTPUT_STR <> 'F'   THEN
                                   ---本月平时加班时数

                               /*    1）生产相关部门（生产，购买，材资）：每天最多可申请4H， 超出不能申请。
                                    2）非生产相关部门（如支援部）：一个月最多可申请40H，超过不让申请。
                                    部门内：
                                    -Team长： 平时没有加班。
                                    -part长： 平时最多一个月40H，超出不能申请。
                                     * part长中有一名学历社 没有加班申请限制。
                                    -室长全部没有加班。*/

                                       BEGIN
                                         SELECT nvl(get_total_weekday(IN_PERSON_ID,
                                                                      IN_CPNY_ID,
                                                                      IN_APPLY_OT_DATE),
                                                    0)
                                           INTO V_OT_LENGTH
                                           FROM DUAL;
                                       EXCEPTION
                                         WHEN NO_DATA_FOUND THEN
                                           V_OT_LENGTH := 0;

                                       END;
                                 IF IN_POSITION = 'Team Leader'  AND V_OUTPUT_STR <> 'F'  AND V_OT_LENGTH + NVL(IN_TWO,0)>0 THEN

                                                 V_OUTPUT_STR :='F';
                                                 V_OUTPUT_STRING :='申请失败:Team长不可申请平时加班！';

                                 ELSIF   IN_POSITION = 'Part Leader'   AND V_OUTPUT_STR <> 'F' AND V_OT_LENGTH + NVL(IN_TWO,0)>40 THEN


                                  V_OUTPUT_STR :='F';
                                  V_OUTPUT_STRING :='申请失败:part长平日加班最多一个月40H，超出不能申请,之前已申请 '||V_OT_LENGTH||' 合计已 '||V_OT_LENGTH + NVL(IN_TWO,0)||' 小时';

                                 END IF;


                     /*
                      1）生产相关部门（生产，购买，材资）：周末没有限制。
                      2）非生产相关部门（如支援部）：一个月最多可申请16H，超过可以申请，但只能申请调休。
                      ，周末最多16小时，超出部分可申请调休
                       部门内：
                        -Team长： 周末最多16小时，超出部分可申请调休。
                        -part长： 周末一个月最多可申请16H，超过可以申请，但只能申请调休。*/


                ELSIF IN_DATE_TYPE = '1441'   AND V_OUTPUT_STR <> 'F' THEN

                                      BEGIN
                                         SELECT nvl(get_total_weekend(IN_PERSON_ID,
                                                                      IN_CPNY_ID,
                                                                      IN_APPLY_OT_DATE),
                                                    0)
                                           INTO V_OT_LENGTH
                                           FROM DUAL;
                                       EXCEPTION
                                         WHEN NO_DATA_FOUND THEN
                                           V_OT_LENGTH := 0;

                                       END;
                                 IF IN_POSITION = 'Team Leader'  AND V_OUTPUT_STR <> 'F'  AND V_OT_LENGTH + NVL(IN_TWO,0)>16 THEN

                                          V_OUTPUT_STRING := '申请失败:Team长周末加班最多一个月16H，超出部分可申请调休,之前已申请 '||V_OT_LENGTH||' 合计已 '||V_OT_LENGTH + NVL(IN_TWO,0)||' 小时';


                                          V_OUTPUT_STR :='F';
                                 ELSIF   IN_POSITION = 'Part Leader'  AND V_OT_LENGTH + NVL(IN_TWO,0)>16 THEN

                                            V_OUTPUT_STRING := '申请失败:part长周末加班最多一个月16H，超出部分可申请调休,,之前已申请 '||V_OT_LENGTH||' 合计已 '||V_OT_LENGTH + NVL(IN_TWO,0)||' 小时';

                                           V_OUTPUT_STR :='F';
                                 END IF;




                END IF;


                ELSIF   IN_CPNY_ID = 'LGEPN'  AND V_OUTPUT_STR <> 'F'  AND IN_EMP_TYPE_CODE = '211792'    THEN
                      select to_char(sysdate - 1,'d') into V_WEEK_NUMBER from dual;




                        IF    IN_DATE_TYPE = '1441'   AND V_OUTPUT_STR <> 'F' THEN
                                IF V_WEEK_NUMBER = '6'   AND V_OUTPUT_STR <> 'F'  AND IN_TWO >10 THEN
                                    V_OUTPUT_STRING :='申请失败:周六申请时长不可超过10小时,超出部分可以申请调休';


                                    V_OUTPUT_STR :='F';
                                ELSIF V_WEEK_NUMBER = '7'  AND V_OUTPUT_STR <> 'F'  AND IN_TWO >8 THEN

                                     V_OUTPUT_STRING :='申请失败:周日申请时长不可超过8小时,超出部分可以申请调休';
                                     V_OUTPUT_STR :='F';
                                END IF;


                        ELSIF   IN_DATE_TYPE = '1442'   AND V_OUTPUT_STR <> 'F' AND IN_TWO >8 THEN
                              V_OUTPUT_STRING :='申请失败:节假日申请时长不可超过8小时,超出部分可以申请调休';

                              V_OUTPUT_STR :='F';
                        END IF;

  ---除了 ch  qh法人  判断加班开始时间是否大于班次设置处
               ELSIF    IN_CPNY_ID <> 'LGECH'   AND V_OUTPUT_STR <> 'F'   AND  IN_CPNY_ID <> 'LGEQH'    THEN



                           IF NVL(IN_TESHU,'0') <> '1' AND V_OUTPUT_STR <> 'F'  THEN

                              IN_TWO :=get_ar_datetype_q(IN_PERSON_ID,IN_APPLY_OT_DATE,IN_CPNY_ID,IN_FROM_TIME,'0','V');
                               IF IN_TWO = -1 THEN
                                V_OUTPUT_STRING := '申请失败:加班开始时间小于个人这天对应的考勤系统->考勤设置->班次设置中的加班开始时间';

                                  V_OUTPUT_STR :='F';
                               END IF;
                           END IF;

               END IF;





               END IF;















END;
/

