CREATE OR REPLACE FUNCTION "GET_IS_SET_CARRY_WAY" (IN_CPNY_ID     IN VARCHAR2,
                                                IN_INSRAREA_ID IN VARCHAR2,
                                                IN_INSURE_ID   IN VARCHAR2)
  RETURN VARCHAR IS
  V_RETURN VARCHAR(5);
BEGIN

  BEGIN

    --QA 法人保险    获取进位方式

    /*
    B 四舍五入，保留两位小数   ROUND(X,2)
    D 向下取整，FLOOR(X)
    E 保留一位小数，第二位进1  ROUND(X,1)
    A 向上进1   CEIL(X)
    C 四舍五入后取整      ROUND(X)


    */

    SELECT T.CARRY_WAY
      INTO V_RETURN
      FROM IS_SETUP_INFO T
     WHERE T.CPNY_ID = IN_CPNY_ID
       AND T.INSRAREA_ID = IN_INSRAREA_ID
       AND T.INSURE_ID = IN_INSURE_ID
       AND T.ACTIVITY = 1;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RETURN := 'A';
  END;

  RETURN V_RETURN;
END;
/

