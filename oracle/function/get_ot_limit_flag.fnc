CREATE OR REPLACE FUNCTION "GET_OT_LIMIT_FLAG"
(
  IN_PERSON_ID IN VARCHAR2
) RETURN NUMBER IS
  OUT_OT_LIMIT_FLAG NUMBER :=0;
  VAR_EMP_TYPE_CODE  VARCHAR2(12);
  /******************************************************************************
   NAME    :    -- GET_OT_LIMIT_FLAG
   PURPOSE :    -- 根据 IN_PERSON_ID 查询该员工所在员工类型组是否在加班限制（只允许申请节假日加班）的范围内
   IMPUT   :    -- IN_PERSON_ID 员工person_id
   OUTPUT  :    -- OUT_OT_LIMIT_FLAG ：0为不限制；1为限制；默认为0
   Author  :    -- lufeng
   CreateDate : -- 2014-07-30 16:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
    --获取该员工的员工类型
    SELECT NVL(EMP_TYPE_CODE, 0)
      INTO VAR_EMP_TYPE_CODE
      FROM HR_EMPLOYEE
     WHERE PERSON_ID = IN_PERSON_ID;
    --根据员工类型查询是否在限制范围内
       --需要限制的员工类型组需要列出来，目前没有页面管理，需要手动增加
       --目前已知的：营业职 和 促销员，两种
       --211812 营业职；211810 营业职；
       --211814 一般家电促销员；211316 情报通讯促销员；210865 家电经销商促销员；
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_OT_LIMIT_FLAG := 0;
  END;

  IF OUT_OT_LIMIT_FLAG > 0 THEN
     OUT_OT_LIMIT_FLAG := 1;
  ELSE
     OUT_OT_LIMIT_FLAG := 0;
  END IF;

  RETURN OUT_OT_LIMIT_FLAG;
END GET_OT_LIMIT_FLAG;
/

