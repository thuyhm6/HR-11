CREATE OR REPLACE PROCEDURE "PA_CHECK_PARAM_DATA_EXCEL_P" (IN_CREATE_BY VARCHAR2,
                                                           IN_CPNY_ID VARCHAR2,
                                                           IN_LANGUAGE VARCHAR2)
  /*PA_CHECK_PARAM_DATA_EXCEL_P*****************************************************************************
     NAME:       PA_CHECK_PARAM_DATE_EXCEL_P
     PURPOSE:    检查PA_PARAM_DATA_TEMP里面的错误信息

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/28   Esprince       1. Created this procedure.

  ******************************************************************************/
AUTHID CURRENT_USER IS
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  --验证错误工号
  UPDATE PA_PARAM_DATA_TEMP PPDT
  SET PPDT.UPLOAD_ERROR_MSG = PPDT.UPLOAD_ERROR_MSG||PPDT.EMPID || ' The Employee No is not an employee of the company. ' --该工号不是本公司员工
  WHERE PPDT.EMPID NOT IN(
  SELECT HRE.EMPID FROM HR_EMPLOYEE HRE
  WHERE HRE.CPNY_ID = IN_CPNY_ID
  )
  AND PPDT.CREATED_BY = IN_CREATE_BY ;
  
  --相同项目,工号重复验证
  UPDATE PA_PARAM_DATA_TEMP PPDT
  SET PPDT.UPLOAD_ERROR_MSG = PPDT.UPLOAD_ERROR_MSG||PPDT.EMPID || ' Data duplication. ' --数据重复.
  WHERE (PPDT.EMPID,PPDT.PARAM_ITEM_NO) IN(
      SELECT EMPID, PARAM_ITEM_NO
        FROM PA_PARAM_DATA_TEMP
       WHERE CREATED_BY = IN_CREATE_BY
       GROUP BY EMPID, PARAM_ITEM_NO
      HAVING COUNT(1) >= 2
  )
  AND PPDT.CREATED_BY = IN_CREATE_BY ;
  
  --验证错误项目
  UPDATE PA_PARAM_DATA_TEMP PPDT
  SET PPDT.UPLOAD_ERROR_MSG = PPDT.UPLOAD_ERROR_MSG || ' '|| PPDT.PARAM_ITEM_NAME||' '||PPDT.PARAM_ITEM_NO || ' It is not an effective wage item.'--不是有效的工资项目
  WHERE PPDT.PARAM_ITEM_NAME NOT IN(
  SELECT get_global_name(T.PARAM_ITEM_NO,IN_LANGUAGE)
  FROM PA_PARAM_ITEM_PARAM T
  WHERE T.CPNY_ID = IN_CPNY_ID
  )

 OR PPDT.PARAM_ITEM_NO IS NULL
  AND PPDT.CREATED_BY = IN_CREATE_BY ;

  --去除金额逗号
  
 
 UPDATE PA_PARAM_DATA_TEMP PPDT
  SET PPDT.RETURN_VALUE = REPLACE(PPDT.RETURN_VALUE,',','')
  WHERE     PPDT.CREATED_BY = IN_CREATE_BY ;
 
  --验证数值


 UPDATE PA_PARAM_DATA_TEMP PPDT
  SET PPDT.UPLOAD_ERROR_MSG = PPDT.UPLOAD_ERROR_MSG || ' '|| PPDT.RETURN_VALUE || ' It is not a valid number.'--不是有效的数值
  WHERE   ISNUMERIC(PPDT.RETURN_VALUE)=0
 
  AND PPDT.CREATED_BY = IN_CREATE_BY ;

  --验证日期格式  --开始月
  UPDATE PA_PARAM_DATA_TEMP PPDT
  SET PPDT.UPLOAD_ERROR_MSG = PPDT.UPLOAD_ERROR_MSG || ' '|| PPDT.START_MONTH || ' It is not a valid start month.' --不是有效的开始月
  WHERE (IS_DATE(PPDT.START_MONTH,'MMYYYY')=0
   or PPDT.START_MONTH is null)
  AND PPDT.CREATED_BY = IN_CREATE_BY ;
 --结束月 
   UPDATE PA_PARAM_DATA_TEMP PPDT
  SET PPDT.UPLOAD_ERROR_MSG = PPDT.UPLOAD_ERROR_MSG || ' '|| PPDT.END_MONTH || ' It is not a valid end month.' --不是有效的结束月
  WHERE (IS_DATE(PPDT.START_MONTH,'MMYYYY')=0
   or PPDT.START_MONTH is null)
 
  AND PPDT.CREATED_BY = IN_CREATE_BY ;
  
  --如果项目没有错误 并且没有item_no的话 则赋予item_no
  UPDATE PA_PARAM_DATA_TEMP T
  SET T.PARAM_ITEM_NO = (
  SELECT PPIP.PARAM_NO FROM PA_PARAM_ITEM_PARAM PPIP
  WHERE  PPIP.CPNY_ID = IN_CPNY_ID
  AND get_global_name(PPIP.PARAM_ITEM_NO,IN_LANGUAGE) = T.PARAM_ITEM_NAME
  )
  WHERE T.PARAM_ITEM_NO IS NULL AND T.UPLOAD_ERROR_MSG IS NULL
  AND T.CREATED_BY = IN_CREATE_BY ;
  

  COMMIT;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';

END;
/

