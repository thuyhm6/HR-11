CREATE OR REPLACE FUNCTION "GET_OT_CONVERT_BY_FAMILY"(IN_CPNY_ID  VARCHAR2,
                                                      IN_POST_FAMILY VARCHAR2,
                                                      IN_QUANTITY NUMBER)
  RETURN NUMBER IS
  VAR_QUANTITY NUMBER;

  /*
  加班折算
  HTSV  以15分钟为计算单位,最小单位15分钟

  HAE  生产职加班以30分钟为单位,不足的不算入结果 14015815
       管理职加班以1小时为单位,不足的不算入结果 14015814
  */
BEGIN

  IF IN_CPNY_ID = 'HAE' THEN

      IF IN_POST_FAMILY = '14015815' THEN                      --生产职
        VAR_QUANTITY := TRUNC(IN_QUANTITY / 30) * 30;
      ELSIF IN_POST_FAMILY = '14015814' THEN                   --管理职
        VAR_QUANTITY := TRUNC(IN_QUANTITY / 60) * 60;
      ELSE
        VAR_QUANTITY := TRUNC(IN_QUANTITY / 60) * 60;
      END IF;

  ELSE
      VAR_QUANTITY := TRUNC(IN_QUANTITY / 15) * 15;
  END IF;

  RETURN VAR_QUANTITY;
END;
/

