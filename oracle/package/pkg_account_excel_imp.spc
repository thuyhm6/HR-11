CREATE OR REPLACE PACKAGE "PKG_ACCOUNT_EXCEL_IMP" is

  -- Author  : chenff
  -- Created : 2014-09-25 11:27:29
  -- Purpose :

  procedure PR_VALID_TEMP_ACCOUNT_DATA(V_PERSON_ID IN VARCHAR2,
                                         V_CPNY_ID   IN VARCHAR2,
                                         V_RET       IN OUT VARCHAR2);
  procedure PR_IMPORT_ACCOUNT_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);

end PKG_ACCOUNT_EXCEL_IMP;
/

