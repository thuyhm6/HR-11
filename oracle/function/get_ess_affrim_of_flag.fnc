CREATE OR REPLACE FUNCTION "GET_ESS_AFFRIM_OF_FLAG" ( in_pk_no VARCHAR2,in_person_id VARCHAR2)
   RETURN VARCHAR2
IS
   var_apply_no   VARCHAR2 (20);
   var_affrim_flag   VARCHAR2 (20);

/******************************************************************************
 获取ESS_AFFRIM中的决裁状态
******************************************************************************/

BEGIN
     SELECT   a.apply_no
        INTO var_apply_no
        FROM ar_detail_tsto_apply a
       WHERE a.pk_no = in_pk_no  AND rownum = 1;
   BEGIN
      SELECT DISTINCT ess.affirm_flag
        INTO var_affrim_flag
        FROM ess_affirm ess
       WHERE ess.apply_no = var_apply_no  and ess.affirmor_id =in_person_id ;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         var_affrim_flag := '14014308';
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN var_affrim_flag;
END GET_ESS_AFFRIM_OF_FLAG;
/

