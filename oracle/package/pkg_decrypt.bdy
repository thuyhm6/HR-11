CREATE OR REPLACE PACKAGE BODY "PKG_DECRYPT" IS
  /******************************************************************************
     NAME:       PKG_AFFIRM_EMAIL
     PURPOSE:    审批相关处理
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-11-21    weizhengchen       1. Created this package body.
  /******************************************************************************/

  FUNCTION ENCRYPT_DES(V_STR VARCHAR2) RETURN VARCHAR2 AS
    V_KEY_RAW    RAW(24);
    V_STR_RAW    RAW(2000);
    V_RETURN_STR VARCHAR2(2000);
    V_TYPE       PLS_INTEGER;
    V_KEY        VARCHAR2(100) := 'fds15154g#&*$&%h4h54y';
  BEGIN
  
    /*************************************************
      加密函数　FUN_ENCRYPTION　
          入参：
            V_STR 输入明文字符串
            V_KEY 输入密钥字符串，长度为24字节
          返回值：
            V_RETURN_STR　返回密文字符串，约定返回为 16进制密文字符串
         　异常处理：
            此函数不对任何异常做捕捉处理，请相应的程序模块对异常做捕捉处理。
          加密方式：
            密钥位数:AES192   DBMS_CRYPTO.ENCRYPT_AES192
            连接方式:CBC      DBMS_CRYPTO.CHAIN_CBC
            填充方式:PKCS5    DBMS_CRYPTO.PAD_PKCS5
    **************************************************/
    IF V_STR IS NULL THEN
      RETURN NULL;
    END IF;
  
    V_KEY_RAW := UTL_I18N.STRING_TO_RAW(V_KEY, 'ZHS16GBK');
    V_STR_RAW := UTL_I18N.STRING_TO_RAW(V_STR, 'ZHS16GBK');
    -- 指定‘密钥算法’、‘工作模式’、‘填充方式’
    V_TYPE       := DBMS_CRYPTO.ENCRYPT_DES + DBMS_CRYPTO.CHAIN_ECB + DBMS_CRYPTO.PAD_PKCS5;
    V_STR_RAW    := DBMS_CRYPTO.ENCRYPT(SRC => V_STR_RAW,
                                        TYP => V_TYPE,
                                        KEY => V_KEY_RAW);
    V_RETURN_STR := RAWTOHEX(V_STR_RAW);
    RETURN V_RETURN_STR;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN NULL;
  END;

  FUNCTION DECRYPT_DES(V_STR VARCHAR2) RETURN VARCHAR2 AS
    V_KEY_RAW    RAW(24);
    V_STR_RAW    RAW(2000);
    V_RETURN_STR VARCHAR2(2000);
    V_TYPE       PLS_INTEGER;
    V_KEY        VARCHAR2(100) := 'fds15154g#&*$&%h4h54y';
  BEGIN
    /************************************************
       解密函数　FUN_DECRYPTION　
          入参：
            V_STR 输入密文字符串,约定密文为16进制字符串
            V_KEY 输入密钥字符串，长度为24字节
          返回值：
            V_RETURN_STR　返回明文字符串
          异常处理：
            此函数不对任何异常做捕捉处理，请相应的程序模块对异常做捕捉处理。
          加密方式：
            密钥位数:AES192   DBMS_CRYPTO.ENCRYPT_AES192
            连接方式:CBC      DBMS_CRYPTO.CHAIN_CBC
            填充方式:PKCS5    DBMS_CRYPTO.PAD_PKCS5
    ***************************************************/
    IF V_STR IS NULL THEN
      RETURN NULL;
    END IF;
  
    V_KEY_RAW := UTL_I18N.STRING_TO_RAW(V_KEY, 'ZHS16GBK');
    V_STR_RAW := HEXTORAW(V_STR);
    -- 指定‘密钥算法’、‘工作模式’、‘填充方式’
    V_TYPE       := DBMS_CRYPTO.ENCRYPT_DES + DBMS_CRYPTO.CHAIN_ECB +
                    DBMS_CRYPTO.PAD_PKCS5;
    V_STR_RAW    := DBMS_CRYPTO.DECRYPT(SRC => V_STR_RAW,
                                        TYP => V_TYPE,
                                        KEY => V_KEY_RAW);
    V_RETURN_STR := UTL_I18N.RAW_TO_CHAR(V_STR_RAW, 'ZHS16GBK');
    RETURN V_RETURN_STR;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN NULL;
  END;

  FUNCTION ENCRYPT_DES_BAK(P_TEXT VARCHAR2) RETURN VARCHAR2 IS
    V_TEXT        VARCHAR2(4000);
    V_ENC         VARCHAR2(4000);
    RAW_INPUT     RAW(128);
    KEY_INPUT     RAW(128);
    DECRYPTED_RAW RAW(2048);
    P_KEY         VARCHAR2(100) := 'fds15154g#&*$&%h4h54y';
  BEGIN
    V_TEXT    := RPAD(P_TEXT, (TRUNC(LENGTH(P_TEXT) / 8) + 1) * 8, CHR(0));
    RAW_INPUT := UTL_RAW.CAST_TO_RAW(V_TEXT);
    KEY_INPUT := UTL_RAW.CAST_TO_RAW(P_KEY);
    DBMS_OBFUSCATION_TOOLKIT.DESENCRYPT(INPUT          => RAW_INPUT,
                                        KEY            => KEY_INPUT,
                                        ENCRYPTED_DATA => DECRYPTED_RAW);
    V_ENC := RAWTOHEX(DECRYPTED_RAW);
    RETURN V_ENC;
  END;

  FUNCTION DECRYPT_DES_BAK(P_TEXT VARCHAR2) RETURN VARCHAR2 IS
    V_TEXT VARCHAR2(2000);
    P_KEY  VARCHAR2(100) := 'fds15154g#&*$&%h4h54y';
  BEGIN
    DBMS_OBFUSCATION_TOOLKIT.DESDECRYPT(INPUT_STRING     => UTL_RAW.CAST_TO_VARCHAR2(P_TEXT),
                                        KEY_STRING       => P_KEY,
                                        DECRYPTED_STRING => V_TEXT);
    V_TEXT := RTRIM(V_TEXT, CHR(0));
    RETURN V_TEXT;
  END;

  FUNCTION MD5(PASSWD IN VARCHAR2) RETURN VARCHAR2 IS
    RETVAL VARCHAR2(32);
  BEGIN
    RETVAL := UTL_RAW.CAST_TO_RAW(DBMS_OBFUSCATION_TOOLKIT.MD5(INPUT_STRING => PASSWD));
    RETURN RETVAL;
  END;

END PKG_DECRYPT;
/

