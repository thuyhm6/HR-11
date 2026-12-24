CREATE OR REPLACE PACKAGE "PKG_AR_TX" IS
  /******************************************************************************
     NAME:       PKG_AR_TX
     PURPOSE:    调休相关处理，查询，清算
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-10-28    weizhengchen       1. Created this package body.
  /******************************************************************************/
  FUNCTION AR_GET_TX(IN_MONTH    VARCHAR2,
                     IN_CPNYID   VARCHAR2,
                     IN_PERSONID VARCHAR2,
                     IN_FLAG     VARCHAR2 --TOTAL:总天数 USE:已使用
                     ) RETURN NUMBER;

  FUNCTION AR_GET_TX_TOTAL(IN_MONTH    VARCHAR2,
                           IN_CPNYID   VARCHAR2,
                           IN_PERSONID VARCHAR2) RETURN NUMBER;

  FUNCTION AR_GET_TX_USE(IN_MONTH    VARCHAR2,
                         IN_CPNYID   VARCHAR2,
                         IN_PERSONID VARCHAR2) RETURN NUMBER;

  FUNCTION AR_GET_TX_USE_LAST_MONTH(IN_MONTH    VARCHAR2,
                                    IN_CPNYID   VARCHAR2,
                                    IN_PERSONID VARCHAR2) RETURN NUMBER;
  FUNCTION GET_AR_END_DATE(IN_AR_MONTH_STR VARCHAR2, IN_CPNY_ID VARCHAR2)
    RETURN DATE;
  /*******************************
         获取调休情况已使用
  ********************************/
  FUNCTION AR_GET_TX_LEAVE(IN_MONTH    NUMBER, --0:本月 1上月  2上上月
                           IN_CPNYID   VARCHAR2,
                           IN_PERSONID VARCHAR2) RETURN NUMBER;

  /*******************************
     获取调休总剩余
  ********************************/
  FUNCTION AR_GET_TX_TOTAL_LEAVE(IN_CPNYID VARCHAR2, IN_PERSONID VARCHAR2)
    RETURN NUMBER;

  PROCEDURE PR_CLEAN_AR_TX_TSTO;
  
  PROCEDURE PR_CLEAN_AR_TX_TSTO_BAK;

  PROCEDURE PR_GENERATION_AR_TX;

END;
/

