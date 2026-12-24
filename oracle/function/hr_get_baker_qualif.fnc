CREATE OR REPLACE FUNCTION "HR_GET_BAKER_QUALIF" (IN_PERSON_ID IN VARCHAR2)
   RETURN VARCHAR2
IS
   v_name   VARCHAR2 (100);

/******************************************************************************
   NAME    :    -- HR_GET_BAKER_QUALIF
   PURPOSE :    -- 南京的技术津贴区分是  证书 等级，西式面点师 初级 中级 高级 有津贴
   IMPUT   :    -- IN_code_NO code_no,  in_language 语言
   OUTPUT  :    -- none
   Author  :    -- chenchao
   CreateDate : -- 2016-8-22
******************************************************************************/

BEGIN
   BEGIN
      SELECT max(a.qual_name)
        INTO v_name
        FROM hr_qualification a
       WHERE a.person_id = IN_person_id
       and  a.qual_name like '西式面点师%'  --韩文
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
END HR_GET_BAKER_QUALIF;
/

