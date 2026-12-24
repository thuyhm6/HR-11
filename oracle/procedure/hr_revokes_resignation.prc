CREATE OR REPLACE PROCEDURE "HR_REVOKES_RESIGNATION" (
       IN_REVOKE_STATE IN VARCHAR2,
       IN_REVOKE_TYPE IN VARCHAR2,
       IN_REQ_ID IN VARCHAR2,
       IN_CPNY_ID IN VARCHAR2,
       IN_UPDATED_BY IN VARCHAR2,
       V_RET IN OUT VARCHAR2)
AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME    :    -- HR_REVOKES_RESIGNATION
     PURPOSE :    -- 对发令进行撤销功能
     OUTPUT  :    -- 失败原因
     Author       UpdateDate    Desc
     -----------------------------------------------------------------------
     PengHaixia   2014-12-24    initial
  ******************************************************************************/
V_AFFIRM_FLAG VARCHAR2(5);
V_CNT VARCHAR2(5);
BEGIN
  V_RET :='';

  SELECT COUNT(1)
    INTO V_CNT
    FROM SY_PARAM_INFO_PARAM T
   WHERE T.PARAM_NO = '4568'
     AND T.CPNY_ID=IN_CPNY_ID;
  IF V_CNT > 0 THEN
    SELECT NVL(PARAM_VALUE,0)
      INTO V_AFFIRM_FLAG
      FROM SY_PARAM_INFO_PARAM T
     WHERE T.PARAM_NO = '4568'
       AND T.CPNY_ID=IN_CPNY_ID
       ;
  ELSE
    V_AFFIRM_FLAG:=0;
  END IF;

  IF IN_REVOKE_TYPE = 'REQ' THEN  --按申请撤销
     IF INSTR('5080',IN_REVOKE_STATE)=0 THEN
     --未审批的发令
         UPDATE HR_RESIGNATION T
            SET T.STATE=90,
                T.REQ_DATE=SYSDATE,
                T.REQ_BY=IN_UPDATED_BY,
                T.REF_STATE=IN_REVOKE_STATE,
                T.REVOKE_TYPE=IN_REVOKE_TYPE,
                T.UPDATE_DATE=SYSDATE,
                T.UPDATED_BY=IN_UPDATED_BY
          WHERE T.EXP_INSIDE_NO IN
                                ( SELECT UNIQUE HR.EXP_INSIDE_NO
                                       FROM HR_RESIGNATION HR
                                      WHERE HR.RESIGN_NO IN (select regexp_substr(IN_REQ_ID,'[^,]+',1,level) from dual connect by level<=length(IN_REQ_ID)-length(replace(IN_REQ_ID,','))+1)
                                        AND HR.TRANS_CODE='RESIGN'
                                        AND NVL(HR.DEL_FLAG,'N')='N'
                                )
            AND T.TRANS_CODE='RESIGN'
            AND T.DEL_FLAG='N'
            AND T.STATE=IN_REVOKE_STATE
          ;
          V_RET := 'OK';
     ELSE--审批后的发令
         IF V_AFFIRM_FLAG = 1 THEN--有审批线
             IF IN_REVOKE_STATE = 80 THEN --审批通过且已生效的发令
                --回退人员信息
                UPDATE HR_EMPLOYEE HE
                   SET HE.DATE_LEFT = NULL,
                       HE.DATE_RETIRE = NULL,
                       (HE.EMP_OFFICE,HE.STATUS_CODE)=(SELECT HR.EMP_OFFICE, HR.STATUS_CODE
                                                         FROM HR_RESIGNATION HR
                                                        WHERE HR.EXP_INSIDE_NO = IN_REQ_ID
                                                          AND HR.TRANS_CODE='RESIGNREVOKE'
                                                          AND HR.STATE=50
                                                          AND HR.PERSON_ID=HE.PERSON_ID
                                                      ),
                       HE.UPDATE_DATE = SYSDATE,
                       HE.UPDATED_BY = IN_UPDATED_BY
                 WHERE HE.PERSON_ID IN (SELECT HR1.PERSON_ID
                                          FROM HR_RESIGNATION HR1
                                         WHERE HR1.EXP_INSIDE_NO = IN_REQ_ID
                                           AND HR1.TRANS_CODE='RESIGNREVOKE'
                                           AND HR1.STATE=50
																					 AND HR1.DEL_FLAG = 'N'
                                       )
                 ;
               --撤销调令结果
               UPDATE HR_ASSIGNMENT
                  SET ACTIVITY = 0,
                      UPDATE_DATE = SYSDATE,
                      UPDATED_BY  = IN_UPDATED_BY
                WHERE SUBSIDIARY_CODE = IN_CPNY_ID
                  AND (EMPLOYEE_NUMBER,
                       ASSIGNMENT_START_DATE,
                       ASSIGNMENT_ID) IN (SELECT HE.EMPID,TRUNC(HR.RESIGN_DATE),HR.REF_RESIGN_NO
                                          FROM HR_RESIGNATION HR,
                                               HR_EMPLOYEE HE
                                         WHERE HR.PERSON_ID=HE.PERSON_ID
                                           AND HR.EXP_INSIDE_NO = IN_REQ_ID
                                           AND HR.TRANS_CODE='RESIGNREVOKE'
                                           AND HR.DEL_FLAG='N'
                                           AND HR.STATE=50
                       )
                  ;
             END IF;
             --撤销离职发令
             UPDATE HR_RESIGNATION T
                SET T.STATE = 90,
                    T.REVOKE_TYPE=IN_REVOKE_TYPE,
                    T.UPDATE_DATE= SYSDATE,
                    T.UPDATED_BY = IN_UPDATED_BY
              WHERE T.RESIGN_NO IN (SELECT HR.REF_RESIGN_NO
                                      FROM HR_RESIGNATION HR
                                     WHERE HR.EXP_INSIDE_NO = IN_REQ_ID
                                       AND HR.TRANS_CODE='RESIGNREVOKE'
																			 AND HR.DEL_FLAG = 'N'
                                    )
                AND T.TRANS_CODE='RESIGN'
								AND T.DEL_FLAG = 'N'
              ;
             --当前撤销离职发令生效
             UPDATE HR_RESIGNATION T
                SET T.STATE = 80,
                    T.REVOKE_TYPE=IN_REVOKE_TYPE,
                    T.UPDATE_DATE= SYSDATE,
                    T.UPDATED_BY = IN_UPDATED_BY
              WHERE T.EXP_INSIDE_NO =IN_REQ_ID
                AND T.TRANS_CODE='RESIGNREVOKE'
								AND T.DEL_FLAG = 'N'
              ;
             V_RET := 'OK';
         ELSE--无审批线
             IF IN_REVOKE_STATE = 80 THEN --审批通过且已生效的发令
                --回退人员信息
                UPDATE HR_EMPLOYEE HE
                   SET HE.DATE_LEFT = NULL,
                       HE.DATE_RETIRE = NULL,
                       (HE.EMP_OFFICE,HE.STATUS_CODE)=(SELECT HR.EMP_OFFICE, HR.STATUS_CODE
                                                         FROM HR_RESIGNATION HR
                                                        WHERE HR.EXP_INSIDE_NO IN (
                                                                 SELECT UNIQUE HR3.EXP_INSIDE_NO
                                                                   FROM HR_RESIGNATION HR3
                                                                  WHERE HR3.RESIGN_NO IN (select regexp_substr(IN_REQ_ID,'[^,]+',1,level) from dual connect by level<=length(IN_REQ_ID)-length(replace(IN_REQ_ID,','))+1)
                                                                 )
                                                          AND HR.TRANS_CODE='RESIGN'
                                                          AND HR.STATE=IN_REVOKE_STATE
                                                          AND HR.PERSON_ID=HE.PERSON_ID
                                                      ),
                       HE.UPDATE_DATE = SYSDATE,
                       HE.UPDATED_BY = IN_UPDATED_BY
                 WHERE HE.PERSON_ID IN (SELECT HR1.PERSON_ID
                                          FROM HR_RESIGNATION HR1
                                         WHERE HR1.EXP_INSIDE_NO IN (
                                                                 SELECT UNIQUE HR2.EXP_INSIDE_NO
                                                                   FROM HR_RESIGNATION HR2
                                                                  WHERE HR2.RESIGN_NO IN (select regexp_substr(IN_REQ_ID,'[^,]+',1,level) from dual connect by level<=length(IN_REQ_ID)-length(replace(IN_REQ_ID,','))+1)
                                                                 )
                                           AND HR1.TRANS_CODE='RESIGN'
                                           AND HR1.STATE=IN_REVOKE_STATE
																					 AND HR1.DEL_FLAG = 'N'
                                       )
                 ;
               --撤销调令结果
               UPDATE HR_ASSIGNMENT
                  SET ACTIVITY = 0,
                      UPDATE_DATE = SYSDATE,
                      UPDATED_BY  = IN_UPDATED_BY
                WHERE SUBSIDIARY_CODE = IN_CPNY_ID
                  AND (EMPLOYEE_NUMBER,
                       ASSIGNMENT_START_DATE,
                       ASSIGNMENT_ID) IN (SELECT HE.EMPID,TRUNC(HR.RESIGN_DATE),HR.RESIGN_NO
                                          FROM HR_RESIGNATION HR,
                                               HR_EMPLOYEE HE
                                         WHERE HR.PERSON_ID=HE.PERSON_ID
                                           AND HR.EXP_INSIDE_NO IN (
                                                                 SELECT UNIQUE HR2.EXP_INSIDE_NO
                                                                   FROM HR_RESIGNATION HR2
                                                                  WHERE HR2.RESIGN_NO IN (select regexp_substr(IN_REQ_ID,'[^,]+',1,level) from dual connect by level<=length(IN_REQ_ID)-length(replace(IN_REQ_ID,','))+1)
                                                                 )
                                           AND HR.TRANS_CODE='RESIGN'
                                           AND HR.DEL_FLAG='N'
                                           AND HR.STATE=IN_REVOKE_STATE
                       )
                  ;
             END IF;
             V_RET := 'OK';
         END IF;
     END IF;
  ELSE --按选中离职号撤销
     IF INSTR('5080',IN_REVOKE_STATE)=0 THEN
     --未审批的发令
         UPDATE HR_RESIGNATION T
            SET T.STATE=90,
                T.REQ_DATE=SYSDATE,
                T.REQ_BY=IN_UPDATED_BY,
                T.REF_STATE=IN_REVOKE_STATE,
                T.REVOKE_TYPE=IN_REVOKE_TYPE,
                T.UPDATE_DATE=SYSDATE,
                T.UPDATED_BY=IN_UPDATED_BY
          WHERE T.RESIGN_NO IN (select regexp_substr(IN_REQ_ID,'[^,]+',1,level) from dual connect by level<=length(IN_REQ_ID)-length(replace(IN_REQ_ID,','))+1)
            AND T.TRANS_CODE='RESIGN'
            AND T.DEL_FLAG='N'
            AND T.STATE=IN_REVOKE_STATE
          ;
          V_RET := 'OK';
     ELSE --审批后的发令
         IF IN_REVOKE_STATE = 80 THEN --审批通过且已生效的发令
            --回退人员信息
            UPDATE HR_EMPLOYEE HE
               SET HE.DATE_LEFT = NULL,
                   HE.DATE_RETIRE = NULL,
                   (HE.EMP_OFFICE,HE.STATUS_CODE)=(SELECT HR.EMP_OFFICE, HR.STATUS_CODE
                                                     FROM HR_RESIGNATION HR
                                                    WHERE HR.RESIGN_NO IN (select regexp_substr(IN_REQ_ID,'[^,]+',1,level) from dual connect by level<=length(IN_REQ_ID)-length(replace(IN_REQ_ID,','))+1)
                                                      AND HR.TRANS_CODE='RESIGN'
                                                      AND HR.STATE=80
                                                      AND HR.PERSON_ID=HE.PERSON_ID
                                                  ),
                   HE.UPDATE_DATE = SYSDATE,
                   HE.UPDATED_BY = IN_UPDATED_BY
             WHERE HE.PERSON_ID IN (SELECT HR1.PERSON_ID
                                      FROM HR_RESIGNATION HR1
                                     WHERE HR1.RESIGN_NO IN (select regexp_substr(IN_REQ_ID,'[^,]+',1,level) from dual connect by level<=length(IN_REQ_ID)-length(replace(IN_REQ_ID,','))+1)
                                       AND HR1.TRANS_CODE='RESIGN'
                                       AND HR1.DEL_FLAG='N'
                                       AND HR1.STATE=80
                                   )
             ;
             --撤销调令结果
             UPDATE HR_ASSIGNMENT
                SET ACTIVITY = 0,
                    UPDATE_DATE = SYSDATE,
                    UPDATED_BY  = IN_UPDATED_BY
              WHERE SUBSIDIARY_CODE = IN_CPNY_ID
                AND (EMPLOYEE_NUMBER,
                     ASSIGNMENT_START_DATE,
                     ASSIGNMENT_ID) IN (SELECT HE.EMPID,TRUNC(HR.RESIGN_DATE),HR.RESIGN_NO
                                        FROM HR_RESIGNATION HR,
                                             HR_EMPLOYEE HE
                                       WHERE HR.PERSON_ID=HE.PERSON_ID
                                         AND HR.RESIGN_NO IN (select regexp_substr(IN_REQ_ID,'[^,]+',1,level) from dual connect by level<=length(IN_REQ_ID)-length(replace(IN_REQ_ID,','))+1)
                                         AND HR.TRANS_CODE='RESIGN'
                                         AND HR.DEL_FLAG='N'
                                         AND HR.STATE=80
                     )
              ;
         --申请状态在java里处理
         END IF;
         V_RET := 'OK';
     END IF;
  END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ROLLBACK;
      V_RET := 'NG';
END;
/

