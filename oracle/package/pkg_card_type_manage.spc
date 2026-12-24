CREATE OR REPLACE PACKAGE "PKG_CARD_TYPE_MANAGE" IS
  /******************************************************************************
     NAME:       PKG_CARD_TYPE_MANAGE
     PURPOSE:    更新打卡进出门类型
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-3-23    weizhengchen       1. Created this package body.
  /******************************************************************************/
  PROCEDURE AR_MAC_UPDATE_DOOR_TYPE;

  --手机打开数据读取
  PROCEDURE PHONE_CARD_READ;

END;
/

