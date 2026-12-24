create or replace function get_apply_type_ar(IN_ITEM_NO in VARCHAR2,VAR_CPNY_ID IN VARCHAR2,interLanguage in varchar2) return varchar2
is
  var_Result varchar2(100);
begin
        SELECT
           T.APPLY_TYPE  into var_Result

      FROM AR_ITEM_PARAM    T,
           AR_DYNAMIC_GROUP AR_GROUP,
           AR_ITEM          AI,
           HR_COMPANY       CPNY,
           SY_GLOBAL_NAME   S2,
           SY_GLOBAL_NAME   S3,
           SY_GLOBAL_NAME   S4
     WHERE T.GROUP_NO = AR_GROUP.GROUP_NO(+)
       AND T.ITEM_NO = AI.ITEM_NO
       AND T.CPNY_ID = CPNY.CPNY_ID
       AND AR_GROUP.GROUP_NO = S2.NO(+)
       AND S2.LANGUAGE(+) = interLanguage
       AND AI.ITEM_NO = S3.NO(+)
       AND S3.LANGUAGE(+) = interLanguage
       AND CPNY.CPNY_NO = S4.NO(+)
       AND S4.LANGUAGE(+) =interLanguage
     AND T.ITEM_NO = IN_ITEM_NO

       AND T.CPNY_ID =VAR_CPNY_ID
       AND T.ACTIVITY=1 AND ROWNUM=1;


  return(var_Result);
end get_apply_type_ar;
/

