CREATE OR REPLACE PROCEDURE "VALIDATE_OT_APPLY_T" (IN_PERSON_ID VARCHAR2,
                                                 IN_APPLY_OT_DATE VARCHAR2,
                                                 IN_FROM_TIME     VARCHAR2,
                                                 IN_TO_TIME       VARCHAR2,
                                                 IN_CPNY_ID       VARCHAR2,
                                                 IN_UPDATE_BY        VARCHAR2,
                                                 IN_APPLY_NO           VARCHAR2,--备用字段
                                                 IN_TWO_LENGTH           VARCHAR2,
                                                 IN_FLAG          VARCHAR2,
                                                 IN_DATE_TYPE     VARCHAR2,
                                                 IN_OT_TYPE_CODE     VARCHAR2,
                                                 IN_EMP_TYPE_CODE      VARCHAR2,
                                                 IN_FLAG4     VARCHAR2,
                                                 IN_FLAG5     VARCHAR2,
                                              V_OUTPUT_STR     OUT VARCHAR2) IS



   V_COUNT       NUMBER:=0;
   V_FROM_TIME   DATE;      --加班开始时间
   V_TO_TIME     DATE;    ---加班结束时间
   V_ADJUST_YN   NUMBER:=0;  --是否调休
   V_OT_LENGTH   NUMBER;
   IN_POSITION   VARCHAR2(30);
   IN_TWO        NUMBER;  --当前申请时数
   V_TESHU_COUNT       NUMBER;    --LGETA判断特殊加班只能申请0.5小时
   V_WEEK_NUMBER       VARCHAR2(30);
   V_SHIFTNO           VARCHAR2(30);  --LGEQHI技能职常白班 申请不可小于 17：30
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
      V_OUTPUT_STR := 'T';
      ----ALL  代表属于导入的验证
           IF IN_FLAG = 'ALL' THEN

           ---LGEHN的技能职不验证36小时
               IF   IN_CPNY_ID = 'LGECH'

                THEN
                         SELECT nvl(GET_OT_COUNT(IN_PERSON_ID,IN_CPNY_ID,IN_APPLY_OT_DATE),0)  INTO  V_OT_LENGTH
		               FROM DUAL;

               BEGIN

               SELECT COUNT(*) INTO V_ADJUST_YN FROM ESS_APPLY_OT_TEMP  P WHERE P.PERSON_ID= IN_PERSON_ID
                          AND P.ADJUST_YN=1
                          AND P.UPLOAD_BY = IN_UPDATE_BY;
                  EXCEPTION
                       WHEN NO_DATA_FOUND THEN
                        V_ADJUST_YN := 0;

                       END;



                   IF V_OT_LENGTH + NVL(IN_TWO,0)>36  AND  V_ADJUST_YN = 0 THEN
                      IF V_OUTPUT_STR <>'F' AND IN_DATE_TYPE = '1440' THEN

                         UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '已加班'||to_char(V_OT_LENGTH)||' 小时,合计'||to_char(V_OT_LENGTH + NVL(IN_TWO,0))||'超36小时,不可再申请平日加班',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;



                          V_OUTPUT_STR :='F';
                      ELSIF  V_OUTPUT_STR <>'F' AND IN_DATE_TYPE = '1441' THEN
                               UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '之前已加班'||to_char(V_OT_LENGTH)||' 小时,合计'||to_char(V_OT_LENGTH + NVL(IN_TWO,0))||'超36小时,只可申请调休,若已申请32小时，可再分别申请4小时加班,4小时调休',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;



                          V_OUTPUT_STR :='F';

                      ELSIF  V_OUTPUT_STR <>'F' AND IN_DATE_TYPE = '1442' THEN

                              UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '之前已加班'||V_OT_LENGTH||' 小时,合计'||V_OT_LENGTH + NVL(IN_TWO,0)||'超36小时,只可申请调休,若已申请32小时,想申请8小时法定加班,需删除或取消之前的加班',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;


                          V_OUTPUT_STR :='F';

                      ELSE

                          V_OUTPUT_STR :='T';


                      END IF;



                   END IF;

               END IF;

                IF    IN_CPNY_ID = 'LGEHN' AND  IN_EMP_TYPE_CODE = '211792'

                THEN
                         SELECT nvl(GET_OT_COUNT(IN_PERSON_ID,IN_CPNY_ID,IN_APPLY_OT_DATE),0)  INTO  V_OT_LENGTH
		               FROM DUAL;

               BEGIN

               SELECT COUNT(*) INTO V_ADJUST_YN FROM ESS_APPLY_OT_TEMP  P WHERE P.PERSON_ID= IN_PERSON_ID
                          AND P.ADJUST_YN=1
                          AND P.UPLOAD_BY = IN_UPDATE_BY;
                  EXCEPTION
                       WHEN NO_DATA_FOUND THEN
                        V_ADJUST_YN := 0;

                       END;



                   IF V_OT_LENGTH + NVL(IN_TWO,0)>36  AND  V_ADJUST_YN = 0 THEN
                      IF   V_OUTPUT_STR <>'F' AND IN_DATE_TYPE = '1441' THEN
                               UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '之前已加班'||to_char(V_OT_LENGTH)||' 小时,合计'||to_char(V_OT_LENGTH + NVL(IN_TWO,0))||'超36小时,只可申请调休,若已申请32小时，可再分别申请4小时加班,4小时调休',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;



                          V_OUTPUT_STR :='F';



                      END IF;



                   END IF;

               END IF;
               IF     IN_CPNY_ID='LGETA' THEN --导入小时验证




               ---    F代表已经出错，就不再走下面的验证


                     IF V_OUTPUT_STR <> 'F' AND IN_EMP_TYPE_CODE = '211792' AND IN_DATE_TYPE = '1440'  AND NVL(IN_TWO,0) >5 THEN  --/属管理职，平时申请加班不可超过5小时！


                         UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '申请失败,管理职平日加班当天不可超过5小时',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;
                        V_OUTPUT_STR :='F';
                      ELSIF V_OUTPUT_STR <> 'F' AND IN_EMP_TYPE_CODE = '211802' AND IN_DATE_TYPE = '1440'  AND NVL(IN_TWO,0) >5 THEN  --/属特殊职，平时申请加班不可超过5小时！

                         UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '申请失败,特殊职平日加班当天不可超过5小时',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;
                        V_OUTPUT_STR :='F';


                        ELSIF V_OUTPUT_STR <> 'F' AND      (IN_EMP_TYPE_CODE = '211794'
                      OR IN_EMP_TYPE_CODE = '210467'
                      OR IN_EMP_TYPE_CODE = '211801'
                      OR IN_EMP_TYPE_CODE = '211803'
                      OR IN_EMP_TYPE_CODE = '211292')
                             AND IN_DATE_TYPE = '1440'  AND NVL(IN_TWO,0) >5 THEN  --属技能职、专门职、劳务工、实习生、临时职申请加班不可超过6.5小时！

                         UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '属技能职、专门职、劳务工、实习生、临时职平日申请加班当日不可超过6.5小时',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;
                        V_OUTPUT_STR :='F';
                     ------   //属管理职，周末申请加班不可超过8小时！
                     ELSIF V_OUTPUT_STR <> 'F' AND IN_EMP_TYPE_CODE = '211792' AND ( IN_DATE_TYPE = '1441' OR   IN_DATE_TYPE = '1442') AND NVL(IN_TWO,0) >8 THEN

                         UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '属管理职，周末或节假日申请加班不可超过8小时',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;
                        V_OUTPUT_STR :='F';
                        ------   //属特殊职，申请加班不可超过13小时！
                     ELSIF V_OUTPUT_STR <> 'F' AND IN_EMP_TYPE_CODE = '211802' AND ( IN_DATE_TYPE = '1441' OR   IN_DATE_TYPE = '1442')  AND NVL(IN_TWO,0) >13 THEN

                         UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '属特殊职，周末或节假日申请加班不可超过13小时！',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;
                        V_OUTPUT_STR :='F';
                          ------//属技能职、专门职、劳务工、实习生、临时职周末申请加班不可超过8+6.5小时！
                         ELSIF V_OUTPUT_STR <> 'F' AND
                          (IN_EMP_TYPE_CODE = '211794'
                      OR IN_EMP_TYPE_CODE = '210467'
                      OR IN_EMP_TYPE_CODE = '211801'
                      OR IN_EMP_TYPE_CODE = '211803'
                      OR IN_EMP_TYPE_CODE = '211292')

                           AND ( IN_DATE_TYPE = '1441' OR   IN_DATE_TYPE = '1442') AND NVL(IN_TWO,0) >14.5 THEN

                         UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '属技能职、专门职、劳务工、实习生、临时职周末或节假日申请加班不可超过14.5小时',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;
                        V_OUTPUT_STR :='F';
                      END IF;
                       --LGETA的特殊加班 只能一次申请0.5小时；

                       IF V_OUTPUT_STR <> 'F'  THEN
                         select COUNT(*) INTO V_TESHU_COUNT from ess_apply_ot_temp t  where t.teshu_yn=1
                          AND APPLY_NO = IN_APPLY_NO;

                          IF  V_TESHU_COUNT >0 AND  IN_TWO<>0.5 THEN
                           UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '申请错误,本次时长'||IN_TWO||'小时,特殊加班长度只能申请0.5小时！',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO
                        AND teshu_yn=1;

                        V_OUTPUT_STR :='F';

                          END IF;
                       END IF;

                       IF V_OUTPUT_STR <> 'F' THEN

                          V_OUTPUT_STR := 'T';
                       END IF;

 ELSIF     IN_CPNY_ID='LGEKS'     THEN

                   BEGIN

               SELECT COUNT(*) INTO V_ADJUST_YN FROM ESS_APPLY_OT_TEMP  P WHERE P.PERSON_ID= IN_PERSON_ID
                          AND P.ADJUST_YN=1
                          AND P.UPLOAD_BY = IN_UPDATE_BY;
                  EXCEPTION
                       WHEN NO_DATA_FOUND THEN
                        V_ADJUST_YN := 0;

                       END;


                       IF V_OUTPUT_STR <>'F'  AND V_ADJUST_YN = 1 THEN


                               UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '禁止申请调休',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;

                          V_OUTPUT_STR :='F';


                       END IF;

            ----LGEND法人
           -- //NND 法人的管理职职，周末加班(平时和法定不包括)如果超过24小时，只可以申请调休
               ELSIF     IN_CPNY_ID='LGEND'  AND IN_EMP_TYPE_CODE = '211792'  THEN
                   BEGIN
                         SELECT nvl(get_total_weekend(IN_PERSON_ID,IN_CPNY_ID,IN_APPLY_OT_DATE),0)  INTO  V_OT_LENGTH
		               FROM DUAL;
                     EXCEPTION
                       WHEN NO_DATA_FOUND THEN
                        V_OT_LENGTH := 0;

                      END;
                   BEGIN

               SELECT COUNT(*) INTO V_ADJUST_YN FROM ESS_APPLY_OT_TEMP  P WHERE P.PERSON_ID= IN_PERSON_ID
                          AND P.ADJUST_YN=1
                          AND P.UPLOAD_BY = IN_UPDATE_BY;
                  EXCEPTION
                       WHEN NO_DATA_FOUND THEN
                        V_ADJUST_YN := 0;

                       END;


                IF V_OT_LENGTH + NVL(IN_TWO,0)>24 AND V_ADJUST_YN = 0 THEN

                IF V_OUTPUT_STR <>'F' AND  IN_DATE_TYPE = '1441' THEN
                               UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '之前已加班'||to_char(V_OT_LENGTH)||' 小时,合计'||to_char(V_OT_LENGTH + NVL(IN_TWO,0))||'超24小时,只可申请调休,若已申请20小时，可再分别申请4小时加班,4小时调休',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;



                          V_OUTPUT_STR :='F';

                    /*  ELSIF V_OUTPUT_STR <>'F' AND  IN_DATE_TYPE = '1442' THEN

                              UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '之前已加班'||V_OT_LENGTH||' 小时,合计'||V_OT_LENGTH + NVL(IN_TWO,0)||'超24小时,只可申请调休,若已申请24小时,想申请8小时法定加班,需删除或取消之前的加班',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;


                          V_OUTPUT_STR :='F';
*/
                      ELSE

                          V_OUTPUT_STR :='T';


                      END IF;



                   END IF;


                ---LGEQD  事务职 周末加班超过24小时不可申请加班，也不可申请调休（但先申请调休就没控制了）
               ELSIF  IN_CPNY_ID = 'LGEQD'   AND IN_EMP_TYPE_CODE = '211792'

                THEN
                         SELECT nvl(get_total_weekend(IN_PERSON_ID,IN_CPNY_ID,IN_APPLY_OT_DATE),0)  INTO  V_OT_LENGTH
		               FROM DUAL;

                   IF V_OT_LENGTH + NVL(IN_TWO,0)>24 AND  V_OUTPUT_STR <>'F' AND IN_DATE_TYPE = '1441' THEN
                    UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '申请失败:周末加班每月申请不可超过24小时,您之前已申请'||V_OT_LENGTH||'小时,合计当前'||V_OT_LENGTH + NVL(IN_TWO,0)||'小时。',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;

                        V_OUTPUT_STR :='F';


                    END IF;
                  ---LGEQD  事务职 周末加班超过24小时不可申请加班，也不可申请调休（但先申请调休就没控制了）
               ELSIF  (IN_CPNY_ID = 'LGEYT' OR  IN_CPNY_ID = 'LGEQD')  AND IN_EMP_TYPE_CODE = '211792'

                THEN
                         SELECT nvl(get_total_weekend(IN_PERSON_ID,IN_CPNY_ID,IN_APPLY_OT_DATE),0)  INTO  V_OT_LENGTH
		               FROM DUAL;



                   IF V_OT_LENGTH + NVL(IN_TWO,0)>24 AND  V_OUTPUT_STR <>'F' AND IN_DATE_TYPE = '1441' THEN
                    UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '申请失败:周末加班每月申请不可超过24小时,您之前已申请'||V_OT_LENGTH||'小时,合计当前'||V_OT_LENGTH + NVL(IN_TWO,0)||'小时。',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;

                        V_OUTPUT_STR :='F';
                    ELSIF  V_OUTPUT_STR <>'F' AND (IN_OT_TYPE_CODE = '141471' OR IN_OT_TYPE_CODE = '141472') THEN
                                UPDATE ESS_APPLY_OT_TEMP OT
                          SET OT.CHECK_FLAG  = 1,
                              OT.CHECK_ERROR = '申请失败:公司规定不允许申请调休。',
                              UPDATE_DATE    = SYSDATE,
                              UPDATED_BY     = IN_UPDATE_BY
                        WHERE OT.APPLY_NO = IN_APPLY_NO;

                        V_OUTPUT_STR :='F';

                    END IF;
                       --  技能职平日加班开始时间不可小于 17：30
               ELSIF   IN_CPNY_ID = 'LGEQH'   AND  IN_DATE_TYPE = '1440'    THEN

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

                        Begin
                          select COUNT(*)
                            INTO V_TESHU_COUNT
                            from ess_apply_ot_temp t
                           where t.teshu_yn = 1
                             AND APPLY_NO = IN_APPLY_NO;
                        exception
                          when no_data_found then
                            V_TESHU_COUNT := 0;
                        end;


                       IF V_SHIFTNO ='218343' AND V_TESHU_COUNT=0  and TO_NUMBER(TO_CHAR(to_date(IN_FROM_TIME,'yyyy/mm/dd hh24:mi:ss'),'HH24MI'))<1730   AND IN_EMP_TYPE_CODE = '211794' THEN

                        UPDATE ESS_APPLY_OT_TEMP OT
                                  SET OT.CHECK_FLAG  = 1,
                                      OT.CHECK_ERROR = '技能职常白班加班开始时间不可小于 17：30!',
                                      UPDATE_DATE    = SYSDATE,
                                      UPDATED_BY     = IN_UPDATE_BY
                                WHERE OT.APPLY_NO = IN_APPLY_NO
                         ;

                        V_OUTPUT_STR :='F';
                        END IF;
                ELSIF   IN_CPNY_ID = 'LGEHZ'   THEN
                     BEGIN
                      select  NVL(E.POSITION_NO,'0') INTO IN_POSITION  from hr_employee e where e.cpny_id=IN_CPNY_ID
                      AND PERSON_ID=IN_PERSON_ID;
                     EXCEPTION
                      WHEN NO_DATA_FOUND THEN

                      IN_POSITION :=NULL;
                      END;


                IF  IN_DATE_TYPE = '1440'    THEN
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
                                 IF IN_POSITION = 'Team Leader'  AND V_OT_LENGTH + NVL(IN_TWO,0)>0 THEN
                                      UPDATE ESS_APPLY_OT_TEMP OT
                                    SET OT.CHECK_FLAG  = 1,
                                        OT.CHECK_ERROR = '申请失败:Team长不可申请平时加班！',
                                        UPDATE_DATE    = SYSDATE,
                                        UPDATED_BY     = IN_UPDATE_BY
                                  WHERE OT.APPLY_NO = IN_APPLY_NO;

                                          V_OUTPUT_STR :='F';
                                 ELSIF   IN_POSITION = 'Part Leader'  AND V_OT_LENGTH + NVL(IN_TWO,0)>40 THEN
                                    UPDATE ESS_APPLY_OT_TEMP OT
                                    SET OT.CHECK_FLAG  = 1,
                                        OT.CHECK_ERROR = '申请失败:part长平日加班最多一个月40H，超出不能申请,之前已申请 '||V_OT_LENGTH||' 合计已 '||V_OT_LENGTH + NVL(IN_TWO,0)||' 小时',
                                        UPDATE_DATE    = SYSDATE,
                                        UPDATED_BY     = IN_UPDATE_BY
                                  WHERE OT.APPLY_NO = IN_APPLY_NO;

                                        V_OUTPUT_STR :='F';
                                 END IF;


                     /*
                      1）生产相关部门（生产，购买，材资）：周末没有限制。
                      2）非生产相关部门（如支援部）：一个月最多可申请16H，超过可以申请，但只能申请调休。
                      ，周末最多16小时，超出部分可申请调休
                       部门内：
                        -Team长： 周末最多16小时，超出部分可申请调休。
                        -part长： 周末一个月最多可申请16H，超过可以申请，但只能申请调休。*/


                ELSIF IN_DATE_TYPE = '1441'  THEN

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
                                 IF IN_POSITION = 'Team Leader'  AND V_OT_LENGTH + NVL(IN_TWO,0)>16 THEN
                                      UPDATE ESS_APPLY_OT_TEMP OT
                                    SET OT.CHECK_FLAG  = 1,
                                        OT.CHECK_ERROR =  '申请失败:Team长周末加班最多一个月16H，超出部分可申请调休,之前已申请 '||V_OT_LENGTH||' 合计已 '||V_OT_LENGTH + NVL(IN_TWO,0)||' 小时',
                                        UPDATE_DATE    = SYSDATE,
                                        UPDATED_BY     = IN_UPDATE_BY
                                  WHERE OT.APPLY_NO = IN_APPLY_NO;

                                          V_OUTPUT_STR :='F';
                                 ELSIF   IN_POSITION = 'Part Leader'  AND V_OT_LENGTH + NVL(IN_TWO,0)>16 THEN
                                    UPDATE ESS_APPLY_OT_TEMP OT
                                    SET OT.CHECK_FLAG  = 1,
                                        OT.CHECK_ERROR = '申请失败:part长周末加班最多一个月16H，超出部分可申请调休,,之前已申请 '||V_OT_LENGTH||' 合计已 '||V_OT_LENGTH + NVL(IN_TWO,0)||' 小时',
                                        UPDATE_DATE    = SYSDATE,
                                        UPDATED_BY     = IN_UPDATE_BY
                                  WHERE OT.APPLY_NO = IN_APPLY_NO;

                                        V_OUTPUT_STR :='F';
                                 END IF;




                END IF;

                ELSIF   IN_CPNY_ID = 'LGEPN'    AND IN_EMP_TYPE_CODE = '211792'  THEN
                      select to_char(sysdate - 1,'d') into V_WEEK_NUMBER from dual;




                        IF    IN_DATE_TYPE = '1441'  THEN
                                IF V_WEEK_NUMBER = '6'   AND IN_TWO >10 THEN

                                  UPDATE ESS_APPLY_OT_TEMP OT
                                    SET OT.CHECK_FLAG  = 1,
                                        OT.CHECK_ERROR = '申请失败:周六申请时长不可超过10小时,超出部分可以申请调休',
                                        UPDATE_DATE    = SYSDATE,
                                        UPDATED_BY     = IN_UPDATE_BY
                                  WHERE OT.APPLY_NO = IN_APPLY_NO;

                                    V_OUTPUT_STR :='F';
                                ELSIF V_WEEK_NUMBER = '7'  AND IN_TWO >8 THEN
                                    UPDATE ESS_APPLY_OT_TEMP OT
                                        SET OT.CHECK_FLAG  = 1,
                                            OT.CHECK_ERROR = '申请失败:周日申请时长不可超过8小时,超出部分可以申请调休',
                                            UPDATE_DATE    = SYSDATE,
                                            UPDATED_BY     = IN_UPDATE_BY
                                      WHERE OT.APPLY_NO = IN_APPLY_NO;

                                     V_OUTPUT_STR :='F';
                                END IF;


                        ELSIF   IN_DATE_TYPE = '1442'  AND IN_TWO >8 THEN
                              UPDATE ESS_APPLY_OT_TEMP OT
                                              SET OT.CHECK_FLAG  = 1,
                                                  OT.CHECK_ERROR = '申请失败:节假日申请时长不可超过8小时,超出部分可以申请调休',
                                                  UPDATE_DATE    = SYSDATE,
                                                  UPDATED_BY     = IN_UPDATE_BY
                                            WHERE OT.APPLY_NO = IN_APPLY_NO;
                              V_OUTPUT_STR :='F';
                        END IF;


               END IF;

                 ---除了 ch  qh法人  判断加班开始时间是否大于班次设置处
               IF  V_OUTPUT_STR <> 'F'  AND IN_CPNY_ID <> 'LGECH'    AND  IN_CPNY_ID <> 'LGEQH'    THEN


                         select COUNT(*) INTO V_TESHU_COUNT from ess_apply_ot_temp t  where t.teshu_yn=1
                          AND APPLY_NO = IN_APPLY_NO;

                           IN_TWO :=get_ar_datetype_q(IN_PERSON_ID,IN_APPLY_OT_DATE,IN_CPNY_ID,IN_FROM_TIME,NVL(V_TESHU_COUNT,0),'V');
                           IF IN_TWO = -1 THEN
                            UPDATE ESS_APPLY_OT_TEMP OT
                                              SET OT.CHECK_FLAG  = 1,
                                                  OT.CHECK_ERROR = '申请失败:加班开始时间小于班次设置中的加班开始时间',
                                                  UPDATE_DATE    = SYSDATE,
                                                  UPDATED_BY     = IN_UPDATE_BY
                                            WHERE OT.APPLY_NO = IN_APPLY_NO;
                              V_OUTPUT_STR :='F';
                           END IF;
                 END IF;
               IF V_OUTPUT_STR <> 'F' THEN
               V_OUTPUT_STR :='T';
               END IF;

           ELSE
                 BEGIN
             IF  IN_CPNY_ID <> 'LGECH'        THEN

                 ---1.验证本次导入加班是否时间冲突
                 SELECT COUNT(*) INTO  V_COUNT FROM ESS_APPLY_OT_TEMP A
                 WHERE  A.UPLOAD_BY = IN_UPDATE_BY
                        AND A.PERSON_ID = IN_PERSON_ID
                        AND A.TESHU_YN = IN_TWO
                        AND A.APPLY_NO = IN_APPLY_NO
                      AND EXISTS
                    (SELECT 1
              FROM ESS_APPLY_OT_TEMP B
             WHERE B.APPLY_NO <> IN_APPLY_NO
               AND B.PERSON_ID = A.PERSON_ID
              AND  A.UPLOAD_BY = B.UPLOAD_BY
               AND  B.TESHU_YN = IN_TWO
              AND  B.UPLOAD_BY = IN_UPDATE_BY
                AND B.PERSON_ID = IN_PERSON_ID
               AND ((COMPOSE_DATE(A.OT_FROM_TIME, A.FROM_TIME) <=
                   COMPOSE_DATE(B.OT_FROM_TIME, B.FROM_TIME) AND
                   COMPOSE_DATE(A.OT_TO_TIME, A.TO_TIME) >=
                   COMPOSE_DATE(B.OT_TO_TIME, B.TO_TIME)) OR
                   (COMPOSE_DATE(A.OT_FROM_TIME, A.FROM_TIME) >=
                   COMPOSE_DATE(B.OT_FROM_TIME, B.FROM_TIME) AND
                   COMPOSE_DATE(A.OT_TO_TIME, A.TO_TIME) <=
                   COMPOSE_DATE(B.OT_TO_TIME, B.TO_TIME)) OR
                   (COMPOSE_DATE(A.OT_FROM_TIME, A.FROM_TIME) <
                   COMPOSE_DATE(B.OT_FROM_TIME, B.FROM_TIME) AND
                   COMPOSE_DATE(A.OT_TO_TIME, A.TO_TIME) >
                   COMPOSE_DATE(B.OT_FROM_TIME, B.FROM_TIME)) OR
                   (COMPOSE_DATE(A.OT_FROM_TIME, A.FROM_TIME) <
                   COMPOSE_DATE(B.OT_TO_TIME, B.TO_TIME) AND
                   COMPOSE_DATE(A.OT_TO_TIME, A.TO_TIME) >
                   COMPOSE_DATE(B.OT_TO_TIME, B.TO_TIME))));

                  ELSE

                   ---1.验证本次导入加班是否时间冲突
                 SELECT COUNT(*) INTO  V_COUNT FROM ESS_APPLY_OT_TEMP B
                 WHERE  B.UPLOAD_BY = IN_UPDATE_BY
                        AND B.PERSON_ID = IN_PERSON_ID
                        AND B.TESHU_YN = IN_TWO
                        AND B.APPLY_NO <> IN_APPLY_NO
                          AND ((V_FROM_TIME <= B.OT_FROM_TIME AND V_TO_TIME >= B.OT_TO_TIME) OR
                              (V_FROM_TIME >= B.OT_FROM_TIME AND V_TO_TIME <= B.OT_TO_TIME) OR
                              (V_FROM_TIME < B.OT_FROM_TIME AND V_TO_TIME > B.OT_FROM_TIME) OR
                              (V_FROM_TIME < B.OT_TO_TIME AND V_TO_TIME > B.OT_TO_TIME));


                  END IF;

                 EXCEPTION
                          WHEN NO_DATA_FOUND THEN

                          V_COUNT :=0;
                 END;

                 IF V_COUNT>0 THEN
                        V_OUTPUT_STR :='F';
                 ELSE
                        V_OUTPUT_STR :='T';

                 END IF;





           END IF;






END;
/

