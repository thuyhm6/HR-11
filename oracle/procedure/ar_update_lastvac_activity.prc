CREATE OR REPLACE PROCEDURE "AR_UPDATE_LASTVAC_ACTIVITY" (IN_YEAR   VARCHAR2,
                                                       IN_START_YYYYMM   VARCHAR2,--开始月
                                                       IN_END_YYYYMM  VARCHAR2, --结束月
                                                      IN_CPNYID VARCHAR2,IN_FLAG VARCHAR2) IS





/**
    更新移年年假

    by:wangqiang
    create date :2015-01-26

**/
 CURSOR CUR_AR_VAC_EMP is
    SELECT PERSON_ID,CPNY_ID,VAC_TP,VAC_ID,LAST_YEAR_VAC FROM AR_VAC_EMP  WHERE CPNY_ID=IN_CPNYID
    AND VAC_ID = IN_YEAR
    AND VAC_TP='2637';  --2637法定年假



        --当移年有效期内使用的年假>移年年假  》》》上年剩余 不变
        -- 当移年有效期内使用的年假<移年年假  》》》上年剩余等于 使用的年假

BEGIN
           IF  IN_FLAG = 'THREE' THEN   --可移年使用几个月？就使用下来sql更新。
             FOR FOR_VAC IN  CUR_AR_VAC_EMP LOOP



                    IF IN_CPNYID = 'LGEND' THEN

                        UPDATE AR_VAC_EMP E SET E.LAST_VAC_TOTAL=E.LAST_YEAR_VAC,E.LAST_YEAR_VAC =

                        CASE WHEN  GET_VAC_COUNT_LOW(E.PERSON_ID,E.CPNY_ID,IN_START_YYYYMM,IN_END_YYYYMM)/8+nvl(E.DEL_VAC,0) > E.LAST_YEAR_VAC THEN
                        E.LAST_YEAR_VAC
                        ELSE
                        GET_VAC_COUNT_LOW(E.PERSON_ID,E.CPNY_ID,IN_START_YYYYMM,IN_END_YYYYMM)/8+nvl(E.DEL_VAC,0)
                        END

                        WHERE E.PERSON_ID = FOR_VAC.PERSON_ID
                        AND E.VAC_ID = IN_YEAR
                        AND E.VAC_TP = '2637';

                     ELSIF IN_CPNYID = 'LGECH' THEN
                    ---lgech法人  移年移年没用的也要更新为已使用   GET_VAC_COUNT_LOW  获取1月1到3月31使用的年假
                    --liquidation  liquidation_last  这两个字段只为记录一下用.
                        UPDATE AR_VAC_EMP E SET E.DEL_VAC=  (E.LAST_YEAR_VAC - CASE WHEN  GET_VAC_COUNT_LOW(E.PERSON_ID,E.CPNY_ID,IN_START_YYYYMM,IN_END_YYYYMM)/8+nvl(E.DEL_VAC,0) > E.LAST_YEAR_VAC THEN
                        E.LAST_YEAR_VAC
                        ELSE
                        GET_VAC_COUNT_LOW(E.PERSON_ID,E.CPNY_ID,IN_START_YYYYMM,IN_END_YYYYMM)/8+ nvl(E.DEL_VAC,0)
                        END), E.liquidation= (E.LAST_YEAR_VAC - CASE WHEN  GET_VAC_COUNT_LOW(E.PERSON_ID,E.CPNY_ID,IN_START_YYYYMM,IN_END_YYYYMM)/8+nvl(E.DEL_VAC,0) > E.LAST_YEAR_VAC THEN
                        E.LAST_YEAR_VAC
                        ELSE
                        GET_VAC_COUNT_LOW(E.PERSON_ID,E.CPNY_ID,IN_START_YYYYMM,IN_END_YYYYMM)/8+ nvl(E.DEL_VAC,0)
                        END),e.last_vac_total=e.LAST_YEAR_VAC,
                        e.liquidation_last=e.del_vac
                        WHERE E.PERSON_ID = FOR_VAC.PERSON_ID
                        AND E.VAC_ID = IN_YEAR
                        AND E.VAC_TP = '2637';

                    ELSE


                        UPDATE AR_VAC_EMP E SET E.LAST_VAC_TOTAL=E.LAST_YEAR_VAC,E.LAST_YEAR_VAC =

                        CASE WHEN  GET_VAC_COUNT(E.PERSON_ID,E.CPNY_ID,IN_START_YYYYMM,IN_END_YYYYMM)/8+nvl(E.DEL_VAC,0) > E.LAST_YEAR_VAC THEN
                        E.LAST_YEAR_VAC
                        ELSE
                        GET_VAC_COUNT(E.PERSON_ID,E.CPNY_ID,IN_START_YYYYMM,IN_END_YYYYMM)/8+nvl(E.DEL_VAC,0)
                        END

                        WHERE E.PERSON_ID = FOR_VAC.PERSON_ID
                        AND E.VAC_ID = IN_YEAR
                        AND E.VAC_TP = '2637';

                    END IF;
            END LOOP;
            ELSE
                 --年假生成时把上一年的剩余年假更新过来
                 --生成法人一般12月20号生成一次就可以，LGECH法人每年一月一日生成一次
                    FOR FOR_VAC IN  CUR_AR_VAC_EMP LOOP

                            UPDATE AR_VAC_EMP E SET  e.last_vac_total=e.LAST_YEAR_VAC, E.LAST_YEAR_VAC =
                          ( SELECT nvl(TOT_VAC_CNT1,0) + nvl(LAST_YEAR_VAC1,0) + nvl(TOT_VAC_CNT2,0) + nvl(ADD_VAC,0)-AR_USE_VACATION_NEW(IN_YEAR,PERSON_ID,IN_CPNYID,'') TOTAL_VAC
         FROM (SELECT PERSON_ID,
                       VAC_ID,
                       MAX(TOT_VAC_CNT1) TOT_VAC_CNT1,
                       MAX(LAST_YEAR_VAC1) LAST_YEAR_VAC1,
                       MAX(TOT_VAC_CNT2) TOT_VAC_CNT2,
                       MAX(ADD_VAC) ADD_VAC
                  FROM (SELECT A.PERSON_ID,
                               A.VAC_ID,
                               DECODE(VAC_TP, 2637, A.TOT_VAC_CNT, 0) TOT_VAC_CNT1,
                               DECODE(VAC_TP, 2637, A.LAST_YEAR_VAC, 0) LAST_YEAR_VAC1,
                               DECODE(VAC_TP, 2648, A.TOT_VAC_CNT, 0) TOT_VAC_CNT2,
                               DECODE(VAC_TP, 2648, A.ADD_VAC, 0) ADD_VAC

                          FROM AR_VAC_EMP A, HR_EMPLOYEE B
                         WHERE VAC_ID = IN_YEAR
                           AND A.PERSON_ID = B.PERSON_ID
                           /*AND A.PERSON_ID = '31671333'*/)
                 WHERE 1 = 1
                 GROUP BY PERSON_ID, VAC_ID) A
         WHERE 1 = 1
           AND A.VAC_ID =  IN_START_YYYYMM
           AND A.PERSON_ID = E.PERSON_ID)

                            WHERE E.PERSON_ID = FOR_VAC.PERSON_ID
                            AND E.VAC_ID = IN_YEAR
                            AND E.VAC_TP = '2637';
                    END LOOP;
            END IF;


END AR_UPDATE_LASTVAC_ACTIVITY;
/

