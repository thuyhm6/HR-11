CREATE OR REPLACE PACKAGE "PKG_DECRYPT" IS
  /******************************************************************************
     NAME:       PKG_DECRYPT
     PURPOSE:    字段加密  解密
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-11-21    weizhengchen       1. Created this package body.
  /******************************************************************************/
  FUNCTION ENCRYPT_DES(V_STR VARCHAR2) RETURN VARCHAR2;

  FUNCTION DECRYPT_DES(V_STR VARCHAR2) RETURN VARCHAR2;

  FUNCTION ENCRYPT_DES_BAK(P_TEXT VARCHAR2) RETURN VARCHAR2;

  FUNCTION DECRYPT_DES_BAK(P_TEXT VARCHAR2) RETURN VARCHAR2;

  FUNCTION MD5(PASSWD IN VARCHAR2) RETURN VARCHAR2;
END;
/

