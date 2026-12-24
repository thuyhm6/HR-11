CREATE OR REPLACE FUNCTION AR_GET_DETAIL_OT(IN_PERSON_ID   VARCHAR2,
                                            IN_AR_DATE_STR VARCHAR2,
                                            IN_CPNY_ID     VARCHAR2,
                                            IN_TYPE        VARCHAR2)

   RETURN VARCHAR2 IS
    VAR_QUANTITY    NUMBER(4,2) := 0;
    VAR_AR_DATE_STR VARCHAR2(20) := SUBSTR(IN_AR_DATE_STR, 1, 4) || '/' ||
                                    SUBSTR(IN_AR_DATE_STR, 5, 2) || '/' ||
                                    SUBSTR(IN_AR_DATE_STR, 7, 2);
    VAR_RETURN      VARCHAR2(20) := '';
   /***********************************************
     title      :     HTSV 日考勤加班明细
     create_date:     2018/2/2 12:51
     create_by  :     lipeng
  **************************************************/

  BEGIN
    BEGIN

      IF IN_TYPE = 'DAY' THEN

         EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                        IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                        IN_PERSON_ID || '''
                            AND AR_DATE_STR = ''' ||
                        VAR_AR_DATE_STR || '''
                            AND ITEM_NO IN (90000295,90000298,90000300)'
          INTO VAR_QUANTITY;

      ELSIF IN_TYPE = 'NIGHT' THEN

         EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                        IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                        IN_PERSON_ID || '''
                            AND AR_DATE_STR = ''' ||
                        VAR_AR_DATE_STR || '''
                            AND ITEM_NO IN (90000297,90000296,90000299,90000301)'
          INTO VAR_QUANTITY;

      ELSE

          EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                        IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                        IN_PERSON_ID || '''
                            AND AR_DATE_STR = ''' ||
                        VAR_AR_DATE_STR || '''
                            AND ITEM_NO IN (90000295,90000296,90000297,90000298,90000299,90000300,90000301)'
          INTO VAR_QUANTITY;

      END IF;

      IF VAR_QUANTITY = 0 THEN
        VAR_RETURN := '';
      ELSE
        VAR_RETURN := TO_CHAR(VAR_QUANTITY);
      END IF;
      
      --为了避免 类似.5的情况发生
      SELECT DECODE(SUBSTR(VAR_RETURN,1,1),'.','0'||VAR_RETURN,VAR_RETURN) INTO VAR_RETURN FROM DUAL;
      
    EXCEPTION
      WHEN OTHERS THEN
        VAR_RETURN := '';
    END;
    RETURN VAR_RETURN;
  END AR_GET_DETAIL_OT;
/

