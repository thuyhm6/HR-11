CREATE OR REPLACE FUNCTION "HR_GET_KOREA_LANGUAGE_LEVAL" (IN_PERSON_ID IN VARCHAR2)
   RETURN VARCHAR2
IS
   v_name   VARCHAR2 (100);

/******************************************************************************
   NAME    :    -- HR_GET_KOREA_LANGUAGE_LEVAL
   PURPOSE :    -- 南京的翻译津贴区分是  语言   等级，韩语 初级  中级 高级 有津贴
   IMPUT   :    -- IN_code_NO code_no,  in_language 语言
   OUTPUT  :    -- none
   Author  :    -- chenchao
   CreateDate : -- 2016-8-22
******************************************************************************/

BEGIN
   BEGIN
      SELECT n.content
        INTO v_name
        FROM hr_language_level a,sy_global_name n
       WHERE a.person_id = IN_person_id
       and  a.language_type='14015516'  --韩文
       and  a.language_level=n.no
       and n.language='zh'
          ;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_name :=null;
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN v_name;
END HR_GET_KOREA_LANGUAGE_LEVAL;
/

