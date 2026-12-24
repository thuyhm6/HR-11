CREATE OR REPLACE FUNCTION "GET_PA_PARAM_REMARK" (IN_CPNY_ID  IN VARCHAR2,
                                               IN_PAMONTH  IN VARCHAR2,
                                               IN_PERSONID IN VARCHAR2)
  RETURN VARCHAR2 IS
  V_RETURN VARCHAR2(1000);
BEGIN
  DECLARE
    CURSOR CUR_PARAM_INFO IS
      select get_global_name(P.PARAM_ITEM_NO, 'zh') PARAM_NAME, --输入项目名称
             P.PARAM_ITEM_NO, --输入项目编号
             T.RETURN_VALUE, --金额
             T.REMARK --备注
        from pa_param_data t, pa_param_item_param p
       where p.param_no = t.param_no
         and p.activity = 1
         AND T.ACTIVITY = 1
         and p.cpny_id = T.CPNY_ID
         and p.cpny_id = IN_CPNY_ID
         and t.person_id = IN_PERSONID
         AND IN_PAMONTH BETWEEN T.START_MONTH AND
             NVL(T.END_MONTH, '999912')
         and t.remark is not null;

    CUR_ROW CUR_PARAM_INFO%ROWTYPE;
  BEGIN
    OPEN CUR_PARAM_INFO;
    LOOP
      FETCH CUR_PARAM_INFO
        INTO CUR_ROW;
      EXIT WHEN CUR_PARAM_INFO%NOTFOUND;
      --I := CUR_PARAM_INFO%ROWCOUNT;
      V_RETURN := V_RETURN || CUR_ROW.PARAM_NAME || CUR_ROW.RETURN_VALUE ||
                  CUR_ROW.REMARK || '，';
    END LOOP;
    CLOSE CUR_PARAM_INFO;
    --去掉最后逗号
    V_RETURN := SUBSTR(V_RETURN, 0, LENGTH(V_RETURN) - 1);
  EXCEPTION
    WHEN OTHERS THEN
      V_RETURN := '';
  END;

  RETURN V_RETURN;
EXCEPTION
  WHEN OTHERS THEN
    RETURN '';
END GET_PA_PARAM_REMARK;
/

