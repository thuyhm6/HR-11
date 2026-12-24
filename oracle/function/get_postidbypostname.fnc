CREATE OR REPLACE FUNCTION "GET_POSTIDBYPOSTNAME" (IN_POSTNAME IN VARCHAR2,
                                                IN_LANG     IN VARCHAR2)
  RETURN VARCHAR2 IS
  V_POSTNO VARCHAR2(50);
  /******************************************************************************
   NAME    :    -- GET_POSTIDBYPOSTNAME
   PURPOSE :    -- 依据职务名称和语言类型,
   IMPUT   :    -- IN_POSTNAME 职务名称,  IN_POSTNAME 语言类型
   OUTPUT  :    -- none
   Author  :    -- system
	 CreateDate : -- 2011-12-29 14:57:33
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/
BEGIN

  SELECT T.POST_NO
    INTO V_POSTNO
    FROM HR_POST T, SY_GLOBAL_NAME N
   WHERE T.POST_NO = N.NO(+)
     AND N.LANGUAGE(+) = IN_LANG
     AND N.CONTENT = IN_POSTNAME;
  RETURN V_POSTNO;
END GET_POSTIDBYPOSTNAME;
/

