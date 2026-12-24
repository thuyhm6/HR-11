CREATE OR REPLACE PROCEDURE "GET_ISNO_LOCK_BATCH_OT" (IN_APPLY_NO VARCHAR2,
                                             IN_CPNY_ID  VARCHAR2,
                                             IN_FLAG_ONE VARCHAR2,
                                             IN_FLAG_TWO VARCHAR2,  --备用字段
                                             IN_FLAG_THREE  VARCHAR2,--备用字段
                                             V_OUTPUT_STR OUT VARCHAR2) IS

  VAR_FLAG VARCHAR2(10);

  V_TABLE         VARCHAR2(30) := 'AR_DETAIL_' || IN_CPNY_ID;
  V_APPLY_OT_DATE VARCHAR2(40); --考勤日期
  V_ISNO_BATCH    VARCHAR2(40);
  V_IS_LOCK       NUMBER;  --考勤月是否锁定
  V_IS_LOCK_DAY   NUMBER;  --要取消的员工那天有没有锁定

/**

加班取消  取消批量中某一条
by:wangqiang
create_date :2015-2-7

**/


  CURSOR CUR_OT IS

  SELECT BATCH_APPLY_NO,t.apply_no,T.OT_TYPE_CODE, T.APPLY_TYPE,get_ar_statno(T.PERSON_ID,get_cpnyid_t(t.person_id)) STAT_NO,T.PERSON_ID,
  T.APPLY_OT_DATE,get_pay_area_cd_no(get_dept_no(T.PERSON_ID)) DEPT_NO,get_cpnyid_t(t.person_id) CPNY_ID,
  GET_AR_MONTH_LGE(TO_DATE(TO_CHAR( T.APPLY_OT_DATE, 'YYYY/MM/DD'),'YYYY/MM/DD'),
                                                                     IN_CPNY_ID,
                                                                     get_ar_statno(t.person_id,IN_CPNY_ID)) AR_MONTH
                 FROM ESS_APPLY_OT T
               WHERE T.APPLY_NO = IN_APPLY_NO
               AND T.BATCH_APPLY_NO IS NULL
               UNION ALL
  SELECT T.BATCH_APPLY_NO,t.apply_no,T.OT_TYPE_CODE,
         T.APPLY_TYPE,
         get_ar_statno(T.PERSON_ID, get_cpnyid_t(t.person_id)) STAT_NO,
         T.PERSON_ID,

         T.APPLY_OT_DATE,
         get_pay_area_cd_no(get_dept_no(T.PERSON_ID)) DEPT_NO,
         get_cpnyid_t(t.person_id) CPNY_ID,
           GET_AR_MONTH_LGE(TO_DATE(TO_CHAR( T.APPLY_OT_DATE, 'YYYY/MM/DD'),'YYYY/MM/DD'),
                                                                     IN_CPNY_ID,
                                                                     get_ar_statno(t.person_id,IN_CPNY_ID)) AR_MONTH
    FROM ESS_APPLY_OT_BATCH T, ESS_APPLY_OT B
   WHERE T.APPLY_NO(+) = B.APPLY_NO
     AND B.BATCH_APPLY_NO IS NOT NULL
     AND T.BATCH_APPLY_NO = IN_APPLY_NO
     AND ROWNUM = 1;


BEGIN




         V_OUTPUT_STR :='Y';
                   FOR  ESS_OT IN CUR_OT LOOP
                     IF  V_OUTPUT_STR <> 'N' THEN
                       BEGIN
                        select  ATT_APPLY_LOCK_FLAG  INTO V_IS_LOCK from pa_progress s
                                  where s.ATT_APPLY_LOCK_FLAG=1
                                   AND STAT_NO=ESS_OT.STAT_NO
                                   AND ar_dept_no= ESS_OT.DEPT_NO
                                   AND PA_MONTH_STR=ESS_OT.AR_MONTH;
                       EXCEPTION
                         WHEN NO_DATA_FOUND THEN

                         V_IS_LOCK :=0;
                         END;

                                   --LGEPN法人 已通过对调休加班不可取消（可以看到取消按钮可定是通过的）
                                   IF   ( ESS_OT.OT_TYPE_CODE = '141471'  OR  ESS_OT.OT_TYPE_CODE ='141472' )
                                    THEN

                                    V_OUTPUT_STR := 'N';

                                   END IF;





                                   ---如果当月锁定了就只查是否算出数据了
                                   IF     V_OUTPUT_STR <> 'N' THEN


                                      IF  V_IS_LOCK  = 1   THEN

                                           ---查询要取消的项目有没有那天被锁定的
                                           BEGIN
                                        select count(*) into V_IS_LOCK_DAY from (
                                        SELECT t.apply_no
                                          FROM ESS_APPLY_OT T,
                                               AR_DETAIL_LGECH H,
                                               (SELECT APPLY_TYPE, ITEM_NO, CPNY_ID FROM Ar_Item_Param) M
                                         WHERE H.AR_DATE_STR = TO_CHAR(T.APPLY_OT_DATE, 'YYYY/MM/DD')
                                           AND T.PERSON_ID = H.PERSON_ID
                                           AND T.APPLY_TYPE = 'PERSON'
                                           AND T.APPLY_NO = ESS_OT.APPLY_NO
                                          -- AND H.LOCK_YN='Y'
                                           AND T.OT_TYPE_CODE = M.APPLY_TYPE(+)
                                           AND H.ITEM_NO = M.ITEM_NO
                                           AND M.CPNY_ID =ESS_OT.CPNY_ID
                                           UNION ALL
                                             SELECT t.apply_no
                                          FROM ESS_APPLY_OT_BATCH T,
                                               AR_DETAIL_LGECH H,
                                               (SELECT APPLY_TYPE, ITEM_NO, CPNY_ID FROM Ar_Item_Param) M
                                         WHERE H.AR_DATE_STR = TO_CHAR(T.APPLY_OT_DATE, 'YYYY/MM/DD')
                                           AND T.PERSON_ID = H.PERSON_ID
                                           AND T.APPLY_TYPE = 'BATCH'
                                           AND T.APPLY_NO =  ESS_OT.APPLY_NO
                                         --     AND H.LOCK_YN='Y'
                                           AND T.OT_TYPE_CODE = M.APPLY_TYPE(+)
                                           AND H.ITEM_NO = M.ITEM_NO
                                           AND M.CPNY_ID = ESS_OT.CPNY_ID);
                               EXCEPTION
                         WHEN NO_DATA_FOUND THEN

                         V_IS_LOCK_DAY :=0;
                         END;
                                           --算出数据了，考勤月也锁定了，不可取消
                                           IF  V_IS_LOCK_DAY >0 THEN
                                               V_OUTPUT_STR := 'N';


                                           -- 没算出数据,可以取消加班
                                           ELSE
                                             IF  ESS_OT.APPLY_TYPE = 'BATCH' THEN

                                                    insert into AR_SHIFT_CHANGE

                                                      SELECT ar_shift_change_seq.nextval,
                                                             T.person_id,
                                                             get_cpnyid_t(t.person_id),
                                                             TO_CHAR(T.apply_ot_date, 'YYYY/MM/DD'),
                                                             0,
                                                             sysdate,
                                                             TO_CHAR(T.apply_ot_date, 'YYYY/MM/DD'),
                                                             'CANCEL OT'
                                                        from ess_apply_ot_batch t
                                                       where apply_no = ESS_OT.APPLY_NO;

                                                   ELSE
                                                      insert into AR_SHIFT_CHANGE

                                                        SELECT ar_shift_change_seq.nextval,
                                                               T.person_id,
                                                               get_cpnyid_t(t.person_id),
                                                               TO_CHAR(T.apply_ot_date, 'YYYY/MM/DD'),
                                                               0,
                                                               sysdate,
                                                               TO_CHAR(T.apply_ot_date, 'YYYY/MM/DD'),
                                                               'CANCEL OT'
                                                          from ess_apply_ot t
                                                         where t.AFFIRM_FLAG = 1
                                                           and t.apply_no =ESS_OT.APPLY_NO

                                                           and t.batch_apply_no is null;


                                                   END IF;





                                             V_OUTPUT_STR := 'Y';
                                           END IF;


                                        --当月考勤未锁定
                                        ELSE

                                           ---查询要取消的项目有没有那天被锁定的,且算出数据了
                                     BEGIN
                                        select count(*) into V_IS_LOCK_DAY from (
                                        SELECT t.apply_no
                                          FROM ESS_APPLY_OT T,
                                               AR_DETAIL_LGECH H,
                                               (SELECT APPLY_TYPE, ITEM_NO, CPNY_ID FROM Ar_Item_Param) M
                                         WHERE H.AR_DATE_STR = TO_CHAR(T.APPLY_OT_DATE, 'YYYY/MM/DD')
                                           AND T.PERSON_ID = H.PERSON_ID
                                           AND T.APPLY_TYPE = 'PERSON'
                                           AND T.APPLY_NO = ESS_OT.APPLY_NO
                                           AND H.LOCK_YN='Y'
                                           AND T.OT_TYPE_CODE = M.APPLY_TYPE(+)
                                           AND H.ITEM_NO = M.ITEM_NO
                                           AND M.CPNY_ID =ESS_OT.CPNY_ID
                                           UNION ALL
                                             SELECT t.apply_no
                                          FROM ESS_APPLY_OT_BATCH T,
                                               AR_DETAIL_LGECH H,
                                               (SELECT APPLY_TYPE, ITEM_NO, CPNY_ID FROM Ar_Item_Param) M
                                         WHERE H.AR_DATE_STR = TO_CHAR(T.APPLY_OT_DATE, 'YYYY/MM/DD')
                                           AND T.PERSON_ID = H.PERSON_ID
                                           AND T.APPLY_TYPE = 'BATCH'
                                           AND T.APPLY_NO =  ESS_OT.APPLY_NO
                                              AND H.LOCK_YN='Y'
                                           AND T.OT_TYPE_CODE = M.APPLY_TYPE(+)
                                           AND H.ITEM_NO = M.ITEM_NO
                                           AND M.CPNY_ID = ESS_OT.CPNY_ID);
                                  EXCEPTION
                         WHEN NO_DATA_FOUND THEN

                         V_IS_LOCK_DAY :=0;
                         END;
                                           --有锁定，且算出数据了，不能取消
                                           IF  V_IS_LOCK_DAY >0 THEN
                                               V_OUTPUT_STR := 'N';


                                           -- 没锁定，或者没算出数据  可以取消
                                           ELSE
                                                  IF  ESS_OT.APPLY_TYPE = 'BATCH' THEN

                                                    insert into AR_SHIFT_CHANGE

                                                      SELECT ar_shift_change_seq.nextval,
                                                             T.person_id,
                                                             get_cpnyid_t(t.person_id),
                                                             TO_CHAR(T.apply_ot_date, 'YYYY/MM/DD'),
                                                             0,
                                                             sysdate,
                                                             TO_CHAR(T.apply_ot_date, 'YYYY/MM/DD'),
                                                             'CANCEL OT'
                                                        from ess_apply_ot_batch t
                                                       where BATCH_APPLY_NO = ESS_OT.BATCH_APPLY_NO;

                                                   ELSE
                                                      insert into AR_SHIFT_CHANGE

                                                        SELECT ar_shift_change_seq.nextval,
                                                               T.person_id,
                                                               get_cpnyid_t(t.person_id),
                                                               TO_CHAR(T.apply_ot_date, 'YYYY/MM/DD'),
                                                               0,
                                                               sysdate,
                                                               TO_CHAR(T.apply_ot_date, 'YYYY/MM/DD'),
                                                               'CANCEL OT'
                                                          from ess_apply_ot t
                                                         where t.AFFIRM_FLAG = 1
                                                           and t.apply_no =ESS_OT.APPLY_NO
                                                           and t.batch_apply_no is null;


                                                   END IF;




                                              V_OUTPUT_STR := 'Y';
                                           END IF;



                                        END IF;

                                  END IF;

                          END IF;
                   END LOOP;





END;
/

