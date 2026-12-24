CREATE OR REPLACE PROCEDURE "AR_UPDATE_ADJUST_TO_OT"(
                                               IN_AR_DATE_STR  VARCHAR2,
                                               IN_PERSON_ID VARCHAR2,
                                               IN_PK_NO  VARCHAR2,
                                               IN_UPDATED_BY VARCHAR2,
                                               IN_CPNY_ID VARCHAR2)
 AUTHID CURRENT_USER IS

  V_IS_OT_NUM    NUMBER := 0;
  V_PK_NO    NUMBER := 0;
  V_IN_PK_NO  NUMBER := TO_NUMBER(IN_PK_NO);
  V_FROM_TIME_OT DATE; --已存在加班的开始
  V_TO_TIME_OT   DATE;--结束
  V_FROM_TIME_AJ DATE; --调休开始
  V_TO_TIME_AJ   DATE;--调休结束
  V_FROM_TIME_MIN DATE; --最大
  V_TO_TIME_MAX   DATE;--最小
  V_AJ_LENGTH   NUMBER(6,2) := 0;
  V_OT_LENGTH   NUMBER(6,2) := 0;
  V_QUANTITY     NUMBER(6,2) :=0 ;
  NO_PERMIT EXCEPTION;

  /******************************************************************************
  倒休管理中用户将倒休改成加班操作
  ******************************************************************************/
BEGIN
  --判断是否有加班数据
   SELECT COUNT(1)
   INTO V_IS_OT_NUM
   FROM AR_DETAIL_TSTO_APPLY ESS
   WHERE ESS.PERSON_ID=IN_PERSON_ID
   AND   ESS.AR_DATE_STR=IN_AR_DATE_STR
   AND   ESS.ITEM_NO IN ('141444','141445','141446')
   AND   ESS.NULL_FLAG=1
   AND   ESS.DELETE_FLAG=1;
   --获取修改倒休的信息
   SELECT ESS.FROM_TIME,ESS.TO_TIME,ESS.QUANTITY
   INTO   V_FROM_TIME_AJ,V_TO_TIME_AJ,V_AJ_LENGTH
   FROM AR_DETAIL_TSTO_APPLY ESS
   WHERE  ESS.PK_NO=V_IN_PK_NO;

   --存在加班数据
   IF V_IS_OT_NUM >0  THEN
      --将倒休和加班数据合并
      --获取加班对应的数据信息
        SELECT ESS.PK_NO
          INTO V_PK_NO
          FROM AR_DETAIL_TSTO_APPLY ESS
         WHERE ESS.PERSON_ID=IN_PERSON_ID
         AND   ESS.AR_DATE_STR=IN_AR_DATE_STR
         AND   ESS.ITEM_NO IN ('141444','141445','141446')
         AND   ESS.NULL_FLAG=1
         AND   ESS.DELETE_FLAG=1
         AND   ROWNUM=1;
          --获取加班的信息
         SELECT ESS.FROM_TIME,ESS.TO_TIME,ESS.QUANTITY
           INTO  V_FROM_TIME_OT,V_TO_TIME_OT,V_OT_LENGTH
           FROM AR_DETAIL_TSTO_APPLY ESS
           WHERE  ESS.PK_NO=V_PK_NO;
         IF V_FROM_TIME_AJ < V_FROM_TIME_OT  THEN
            V_FROM_TIME_MIN := V_FROM_TIME_AJ;
            V_TO_TIME_MAX  := V_TO_TIME_OT;
         END IF;
         IF V_FROM_TIME_AJ > V_FROM_TIME_OT  THEN
            V_FROM_TIME_MIN := V_FROM_TIME_OT;
            V_TO_TIME_MAX  := V_TO_TIME_AJ;
         END IF;
        V_QUANTITY  := V_AJ_LENGTH+V_OT_LENGTH ;
         UPDATE AR_DETAIL_TSTO_APPLY ESS
          SET   ESS.FROM_TIME=V_FROM_TIME_MIN,
                ESS.TO_TIME = V_TO_TIME_MAX,
                ESS.QUANTITY = V_QUANTITY,
                ESS.CREATE_DATE = SYSDATE,
                ESS.CREATED_BY = 'SYS_COM',--加班倒休合并
                ESS.UPDATED_BY = IN_UPDATED_BY,
                ESS.UPDATE_DATE = SYSDATE
         WHERE ESS.PK_NO=V_PK_NO;
         --删除倒休数据

         DELETE AR_DETAIL_TSTO_APPLY  ESS WHERE ESS.PK_NO=V_IN_PK_NO;
   ELSE
       UPDATE AR_DETAIL_TSTO_APPLY ESS
          SET  ESS.ITEM_NO='141445',
               ESS.UPDATED_BY = IN_UPDATED_BY,
               ESS.UPDATE_DATE =SYSDATE
         WHERE ESS.PK_NO=V_IN_PK_NO;
   END IF;
END;
/

