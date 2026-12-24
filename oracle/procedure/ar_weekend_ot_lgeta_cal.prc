CREATE OR REPLACE PROCEDURE "AR_WEEKEND_OT_LGETA_CAL" (IN_PERSON_ID    VARCHAR2,
                                                        IN_AR_DATE_STR  VARCHAR2,
                                                        IN_INTIME DATE ,IN_OUTTIME DATE,IN_CPNY_ID VARCHAR2)
  AUTHID CURRENT_USER IS
  VAR_COUNT INT; --记数
  VAR_COUNT2 INT; --记数,
  VAR_OT_INTIME DATE ; --申请时 加班开始时间
  VAR_OT_OUTTIME DATE ;--申请时 加班结束时间
  VAR_APPLY_DEDUCT NUMBER;
  VAR_WORKSHIFTNO   VARCHAR2(20); --员工上班的班次
  VAR_NO   VARCHAR2(20);
  /******************************************************************************
     NAME    :    -- AR_WEEKEND_OT_LGETA_CAL
     PURPOSE :    -- TA法人周末加班计算
     IMPUT   :    -- IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
     Author  :    -- roby
     CreateDate : -- 2014-9-2 11:38:08
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN
      SELECT COUNT(*)
                  INTO VAR_COUNT
                  FROM AR_DETAIL_TEMP A
                 WHERE A.PERSON_ID = IN_PERSON_ID
                   AND A.AR_DATE_STR = IN_AR_DATE_STR
                   AND A.ITEM_NO IN ('141445','141452','141446') ;     ---社内 周末加班 付薪和调休 法定
      IF VAR_COUNT >0 THEN

       ---取得员工最近的上班的班次
       VAR_WORKSHIFTNO := GET_EMP_WORKSHIFTNO ( IN_PERSON_ID ,IN_AR_DATE_STR , IN_CPNY_ID );

          SELECT A.NO, A.FROM_TIME,A.TO_TIME INTO VAR_NO, VAR_OT_INTIME,VAR_OT_OUTTIME
                  FROM AR_DETAIL_TEMP A
                 WHERE A.PERSON_ID = IN_PERSON_ID
                   AND A.AR_DATE_STR = IN_AR_DATE_STR
                   AND A.ITEM_NO IN ('141445','141452','141446') AND ROWNUM =1 ;
                IF  IN_INTIME >  VAR_OT_INTIME THEN
                       VAR_OT_INTIME := IN_INTIME ;
                END IF ;
                IF  IN_OUTTIME <  VAR_OT_OUTTIME THEN
                      VAR_OT_OUTTIME :=IN_OUTTIME ;
                END IF ;
         VAR_APPLY_DEDUCT:= GET_SHENGCHAN_OT_DEDUCT(VAR_OT_INTIME , VAR_OT_OUTTIME , VAR_WORKSHIFTNO, IN_AR_DATE_STR );
      -- DBMS_OUTPUT.PUT_LINE('VAR_APPLY_DEDUCT' || VAR_APPLY_DEDUCT);
       UPDATE  AR_DETAIL_TEMP   SET  quantity = quantity - VAR_APPLY_DEDUCT WHERE no= VAR_NO;
      END  IF;
    SELECT COUNT(*)
                  INTO VAR_COUNT2
                  FROM AR_DETAIL_TEMP A
                 WHERE A.PERSON_ID = IN_PERSON_ID
                   AND A.AR_DATE_STR = IN_AR_DATE_STR
                   AND A.ITEM_NO IN ('141453','141449','141451') ;      ---社外 周末加班 付薪和调休 法定

  IF VAR_COUNT2 >0 THEN
          SELECT A.NO, A.FROM_TIME,A.TO_TIME INTO VAR_NO, VAR_OT_INTIME,VAR_OT_OUTTIME
                  FROM AR_DETAIL_TEMP A
                 WHERE A.PERSON_ID = IN_PERSON_ID
                   AND A.AR_DATE_STR = IN_AR_DATE_STR
                     AND A.ITEM_NO IN ('141453','141449','141451') AND ROWNUM =1 ;
         VAR_APPLY_DEDUCT:= GET_SHENGCHAN_OT_DEDUCT(VAR_OT_INTIME , VAR_OT_OUTTIME , VAR_WORKSHIFTNO, IN_AR_DATE_STR );
     --    DBMS_OUTPUT.PUT_LINE('VAR_APPLY_DEDUCT' || VAR_APPLY_DEDUCT);
         UPDATE  AR_DETAIL_TEMP   SET  quantity = quantity - VAR_APPLY_DEDUCT WHERE no= VAR_NO;


  END IF ;
END;
/

