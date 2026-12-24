CREATE OR REPLACE FUNCTION "GET_ZHOUMO_OT_SHANGXIAN" ( IN_PERSONID  VARCHAR2  )
  RETURN NUMBER IS
  V_RETURN NUMBER;
   /******************************************************************************
     NAME    :    -- GET_ZHOUMO_OT_SHANGXIAN   (只适用于TA 法人)
     PURPOSE :    --  OD事物职周末加班 按func取出 默认为8 (汇总用)

     IMPUT   :    -- IN_PERSON_ID 员工号,
     Author  :    -- roby
     CreateDate : --2014/12/10
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN

  BEGIN
        SELECT A.HOURS_LIMIT into V_RETURN
            FROM AR_MANAGEMENT_GROUP A
           WHERE A.GROUP_NO = (SELECT T.GROUP_NO
                                 FROM AR_EMP_MANAGEMENT_GROUP T
                                WHERE T.PERSON_ID = IN_PERSONID );


  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RETURN := 8;
  END;

  RETURN V_RETURN;
END;
/

