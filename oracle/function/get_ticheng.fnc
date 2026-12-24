CREATE OR REPLACE FUNCTION "GET_TICHENG" (IN_ITEM_NO   VARCHAR2,
                                         IN_CONDITION VARCHAR2)
  RETURN VARCHAR IS
  VAR_FORMUAL VARCHAR2(500);

  /******************************************************************************
     NAME:       GET_TICHENG
     PURPOSE:    根据提成的计算项目中的条件来获取预提提成公式
                 预提不按照公式中配置的获取提成

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     2.0        2014/11/21   Wangqiang       1. Created this function.





  ******************************************************************************/
BEGIN
  IF IN_ITEM_NO = '215910' AND INSTR(IN_CONDITION, '促销员') > 0
    AND INSTR(IN_CONDITION, '情报通讯促销员') = 0 THEN

    VAR_FORMUAL := 'NVL(PKG_PA_INC.GET_INC(CPNY_ID,PA_MONTH,''Y'',''ALL'',EMPID),0)';

  ELSIF IN_ITEM_NO = '215910' AND INSTR(IN_CONDITION, '营业') > 0 THEN

    VAR_FORMUAL := 'NVL(PKG_PA_INC.GET_INC(CPNY_ID,PA_MONTH,''Y'',''AI05'',EMPID),0)';
  ELSIF IN_ITEM_NO = '215907' AND
        IN_CONDITION = 'EMPTYPE_GROUP = ''一般家电促销员''  and EMP_TYPE_NAME <> ''HeadPR''' THEN

    VAR_FORMUAL := 'PKG_PA_INC.GET_BASEPAY( CPNY_ID , PA_MONTH , ''AA01'' , EMPID , ''Y'' ) ';
  ELSIF IN_ITEM_NO = '298966' AND
        IN_CONDITION = 'EMPTYPE_GROUP = ''一般家电促销员'' AND CUXIAO_GONGSI_YINGCHUQIN >0 and PROMTR_SALS > 0' THEN

    VAR_FORMUAL := 'NVL( PKG_PA_INC.GET_BASEPAY( CPNY_ID , PA_MONTH , ''AA12'' , EMPID , ''Y'' ) , 0 ) ';
  ELSIF IN_ITEM_NO = '298967' AND
        IN_CONDITION = 'EMPTYPE_GROUP = ''一般家电促销员'' ' THEN

    VAR_FORMUAL := 'GET_INC_PROMTR_SALS( CPNY_ID , PA_MONTH , EMPID , ''Y'' ) ';
  END IF;
  RETURN VAR_FORMUAL;
END GET_TICHENG;
/

