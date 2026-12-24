CREATE OR REPLACE PROCEDURE "PA_PARAM_LIST_P" (v_param_no IN VARCHAR2)
AUTHID CURRENT_USER
IS
   v_cpny_id          VARCHAR2 (50) ;
   v_str              VARCHAR2 (5000);
   v_field1_table     VARCHAR2 (50);
   v_field1           VARCHAR2 (50);
   v_field2           VARCHAR2 (50);
   v_code_no          VARCHAR2 (50);
   v_table_name       VARCHAR2 (50);
   v_table_field      VARCHAR2 (50);
   v_field2_table     VARCHAR2 (50);
   v_code_no2         VARCHAR2 (50);
   v_table_name2      VARCHAR2 (50);
   v_table_field2     VARCHAR2 (50);
   r_count            NUMBER;
BEGIN
   DBMS_OUTPUT.ENABLE (5000000);
   BEGIN
      -- 取得输入项目的区分项目字段
      SELECT distinct_field, distinct_field_2nd, CPNY_ID
        INTO v_field1, v_field2, v_cpny_id
        FROM PA_PARAM_ITEM_PARAM
       WHERE param_no = v_param_no
       AND DISTINCT_FIELD <> 'PERSON_ID';

   -- 取得第一个区分项目对应的表名和字段
      SELECT table_name,parent_code_no,parent_table_name,parent_table_field
        INTO v_field1_table,v_code_no,v_table_name,v_table_field
        FROM PA_DISTINCT_LIST
       WHERE CPNY_ID = v_cpny_id
         AND distinct_field = v_field1;
       EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_field1 := NULL;
   END;

   BEGIN
   -- 取得第二个区分项目对应的表名和字段
      SELECT table_name,parent_code_no,parent_table_name,parent_table_field
        INTO v_field2_table,v_code_no2,v_table_name2,v_table_field2
        FROM PA_DISTINCT_LIST
       WHERE CPNY_ID = v_cpny_id
         AND distinct_field = v_field2;
       EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_field2 := NULL;
   END;

   --删除旧数据
   SELECT COUNT (*)
     INTO r_count
     FROM user_tab_columns
    WHERE table_name = 'PA_PARAM_DATA_LIST';
   IF r_count > 0
   THEN
      EXECUTE IMMEDIATE 'DELETE  PA_PARAM_DATA_LIST WHERE CPNY_ID = ''' || v_cpny_id || ''''  ;
   END IF;
   /******************************* v_field1 处理**************************/
   IF v_code_no is not NULL
   THEN
   /*dbms_output.put_line('----------------'||v_code_no);
   dbms_output.put_line('----------------'||v_cpny_id);
   dbms_output.put_line('----------------'||v_field1);*/
      /*IF v_field1 = 'POST_GRADE_NO' THEN
        IF v_cpny_id = 'TSTO'THEN
          INSERT INTO PA_PARAM_DATA_LIST(FIELD_ID, FIELD_VALUE, CPNY_ID)
           SELECT v_field1, CODE_NO, v_cpny_id
             FROM SY_CODE
            WHERE SY_CODE.PARENT_CODE_NO IN (14014289,14014290,14014291,14014292,14014293)
              AND CODE_NO IN
                  (SELECT CODE_NO FROM SY_CODE_PARAM WHERE CPNY_ID = v_cpny_id);
           ELSIF v_cpny_id = 'SST'THEN
              INSERT INTO PA_PARAM_DATA_LIST(FIELD_ID, FIELD_VALUE, CPNY_ID)
               SELECT v_field1, CODE_NO, v_cpny_id
                 FROM SY_CODE
                WHERE SY_CODE.PARENT_CODE_NO IN (14015088,14015089,14015090,14015091)
                  AND CODE_NO IN
                      (SELECT CODE_NO FROM SY_CODE_PARAM WHERE CPNY_ID = v_cpny_id);
           END IF;*/
      IF v_field1 = 'WORK_AREA_NO'THEN
        INSERT INTO PA_PARAM_DATA_LIST(FIELD_ID, FIELD_VALUE, CPNY_ID)
        SELECT OWA.CODE_NO,OWA.CODE_NAME,OWA.CPNY_ID
          FROM ORG_WORK_AREA OWA
         WHERE OWA.CPNY_ID = v_cpny_id AND OWA.ACTIVITY = 14013912 ;
      ELSE
        INSERT INTO PA_PARAM_DATA_LIST(FIELD_ID, FIELD_VALUE, CPNY_ID)
         SELECT v_field1, CODE_NO, v_cpny_id
           FROM SY_CODE
          WHERE SY_CODE.PARENT_CODE_NO = v_code_no
            AND CODE_NO IN
                (SELECT CODE_NO FROM SY_CODE_PARAM WHERE CPNY_ID = v_cpny_id);
      END IF;
   ELSIF v_table_name is not null AND v_table_field IS NOT NULL
   THEN
     v_str := ' INSERT INTO PA_PARAM_DATA_LIST(FIELD_ID, FIELD_VALUE, CPNY_ID) '
           || ' SELECT '''||v_field1||''','||v_table_field||','''||v_cpny_id||''''
           || ' FROM '||v_table_name
           || ' WHERE cpny_id = '''||v_cpny_id||'''';

     EXECUTE IMMEDIATE v_str;

   -- 如果没有参数信息
   ELSE
     v_str := ' INSERT INTO PA_PARAM_DATA_LIST(FIELD_ID, FIELD_VALUE, CPNY_ID) '
           || ' SELECT '''||v_field1||''','||v_field1||','''||v_cpny_id||''''
           || ' FROM '||v_field1_table
           || ' WHERE cpny_id = '''||v_cpny_id||''''
           || ' AND ' || v_field1 || ' IS NOT NULL'
           || ' GROUP BY '||v_field1||','''||v_cpny_id||'''';

     EXECUTE IMMEDIATE v_str;

   END IF;

   /******************************* v_field2 处理**************************/
  --sy_code的情况
  IF v_field2 IS NOT NULL
  THEN
   IF v_code_no2 is not NULL
   THEN

   INSERT INTO PA_PARAM_DATA_LIST(FIELD_ID, FIELD_VALUE, CPNY_ID)
     SELECT v_field2, CODE_NO, v_cpny_id
       FROM SY_CODE
      WHERE SY_CODE.PARENT_CODE_NO = v_code_no2
        AND CODE_NO IN
            (SELECT CODE_NO FROM SY_CODE_PARAM WHERE CPNY_ID = v_cpny_id);
   --表和字段的情况
   ELSIF v_table_name2 is not null AND v_table_field2 IS NOT NULL
   THEN
     v_str := ' INSERT INTO PA_PARAM_DATA_LIST(FIELD_ID, FIELD_VALUE, CPNY_ID) '
           || ' SELECT '''||v_field2||''','||v_table_field2||','''||v_cpny_id||''''
           || ' FROM '||v_table_name2
           || ' WHERE cpny_id = '''||v_cpny_id||'''';

     EXECUTE IMMEDIATE v_str;

   -- 如果没有参数信息
   ELSE
     v_str := ' INSERT INTO PA_PARAM_DATA_LIST(FIELD_ID, FIELD_VALUE, CPNY_ID) '
           || ' SELECT '''||v_field2||''','||v_field2||','''||v_cpny_id||''''
           || ' FROM '||v_field2_table
           || ' WHERE cpny_id = '''||v_cpny_id||''''
           || ' AND ' || v_field2 || ' IS NOT NULL'
           || ' GROUP BY '||v_field2||','''||v_cpny_id||'''';

     EXECUTE IMMEDIATE v_str;

   END IF;
  END IF;

END ;
/

