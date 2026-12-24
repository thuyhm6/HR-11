CREATE OR REPLACE PACKAGE "PKG_WAGEBASE_EXCEL_TEMP" is

  -- Author  : chenff
  -- Created : 2014-09-28 15:45:44
  -- Purpose :

  procedure PR_VALID_TEMP_BASICITEM_DATA(V_PERSON_ID IN VARCHAR2,
                                         V_CPNY_ID   IN VARCHAR2,
                                         V_RET       IN OUT VARCHAR2);
  procedure PR_IMPORT_BASICITEM_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);

  procedure PR_VALID_TEMP_PAPARAM_DATA(V_PERSON_ID IN VARCHAR2,
                                         V_CPNY_ID   IN VARCHAR2,
                                         V_DISTINCT_FIELD IN VARCHAR2,
                                         V_RET       IN OUT VARCHAR2);
  procedure PR_IMPORT_PAPARAM_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_DISTINCT_FIELD IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);
   procedure PR_VALID_TEMP_ISPARAM_DATA(V_PERSON_ID IN VARCHAR2,
                                         V_CPNY_ID   IN VARCHAR2,
                                         V_RET       IN OUT VARCHAR2);
 procedure PR_IMPORT_ISPARAM_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);

end PKG_WAGEBASE_EXCEL_TEMP;
/

