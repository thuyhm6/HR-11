CREATE OR REPLACE FORCE VIEW PA_ITEM_MAP_V AS
SELECT "PROJECT_TYPE","ITEM_NO","ITEM_ID","MAP_CODE","ITEM_NAME","CPNY_ID","ACTIVITY","TO_FINANCE_FLAG" FROM (	SELECT PROJECT_TYPE,
             	   ITEM_NO,
                   ITEM_ID,
                   MAP_CODE,
                   ITEM_NAME,
                   CPNY_ID,
                   ACTIVITY,
                   TO_FINANCE_FLAG
        	 FROM( SELECT '基础项目'  PROJECT_TYPE,
                   PT.ITEM_NO,
                   T.ITEM_ID,
                   PT.MAP_CODE,
                   SY1.CONTENT AS ITEM_NAME,
                   PT.CPNY_ID,
                   PT.ACTIVITY,
                   PT.TO_FINANCE_FLAG
              FROM PA_BASIC_ITEM T, SY_GLOBAL_NAME SY1,PA_BASIC_ITEM_PARAM PT
             WHERE T.ITEM_NO = SY1.NO(+)
               AND SY1.LANGUAGE(+) = 'zh'
               AND T.ITEM_NO = PT.ITEM_NO
             UNION ALL
             SELECT '输入项目'  PROJECT_TYPE,
                    PN.PARAM_ITEM_NO ITEM_NO,
                    P.PARAM_ITEM_ID ITEM_ID,
                    PN.MAP_CODE,
                    SY2.CONTENT ITEM_NAME,
                    PN.CPNY_ID,
                    PN.ACTIVITY,
                    PN.TO_FINANCE_FLAG
               FROM PA_PARAM_ITEM P, SY_GLOBAL_NAME SY2,PA_PARAM_ITEM_PARAM PN
              WHERE P.PARAM_ITEM_NO = SY2.NO(+)
                AND SY2.LANGUAGE(+) = 'zh'
                AND P.PARAM_ITEM_NO = PN.PARAM_ITEM_NO
             UNION ALL
            SELECT '计算项目'  PROJECT_TYPE,
                    PK.ITEM_NO,
                    PA.ITEM_ID,
                    PK.MAP_CODE,
                    SY3.CONTENT ITEM_NAME,
                    PK.CPNY_ID,
                    PK.ACTIVITY,
                    PK.TO_FINANCE_FLAG
               FROM PA_ITEM PA, SY_GLOBAL_NAME SY3,PA_ITEM_PARAM PK
              WHERE PA.ITEM_NO = SY3.NO(+)
                AND SY3.LANGUAGE(+) = 'zh'
                AND PA.ITEM_NO = PK.ITEM_NO
             UNION ALL
             SELECT '保险输入项目'  PROJECT_TYPE,
                    IPN.PARAM_ITEM_NO ITEM_NO,
                    IP.PARAM_ID ITEM_ID,
                    IPN.MAP_CODE,
                    SY5.CONTENT ITEM_NAME,
                    IPN.CPNY_ID,
                    IPN.ACTIVITY,
                    IPN.TO_FINANCE_FLAG
               FROM IS_PARAM_ITEM IP, SY_GLOBAL_NAME SY5,IS_PARAM_ITEM_PARAM IPN
              WHERE IP.PARAM_ITEM_NO = SY5.NO(+)
                AND SY5.LANGUAGE(+) = 'zh'
                AND IP.PARAM_ITEM_NO = IPN.PARAM_ITEM_NO
                UNION ALL
            SELECT '保险计算项目'  PROJECT_TYPE,
                    IPK.ITEM_NO,
                    IPA.ITEM_ID,
                    IPK.MAP_CODE,
                    SY6.CONTENT ITEM_NAME,
                    IPK.CPNY_ID,
                    IPK.ACTIVITY,
                    IPK.TO_FINANCE_FLAG
               FROM IS_ITEM IPA, SY_GLOBAL_NAME SY6,IS_ITEM_PARAM IPK
              WHERE IPA.ITEM_NO = SY6.NO(+)
                AND SY6.LANGUAGE(+) = 'zh'
                AND IPA.ITEM_NO = IPK.ITEM_NO) SD ) B  WHERE B.MAP_CODE IS NOT NULL AND B.ACTIVITY = 1;

