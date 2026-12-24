CREATE OR REPLACE PACKAGE "PKG_MACRECORD_EXCEL_IMP" is

  -- Author  : chenff
  -- Created : 2014-10-13 9:57:16
  -- Purpose :

  procedure PR_VALID_TEMP_MACRECORD_DATA(V_PERSON_ID IN VARCHAR2,
                                         V_CPNY_ID   IN VARCHAR2,
                                         V_RET       IN OUT VARCHAR2);
  procedure PR_IMPORT_MACRECORD_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);

end PKG_MACRECORD_EXCEL_IMP;
/

