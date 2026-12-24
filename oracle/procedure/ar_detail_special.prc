CREATE OR REPLACE PROCEDURE "AR_DETAIL_SPECIAL"(IN_CPNY_ID          VARCHAR2,
                                                IN_PERSON_ID        VARCHAR2,
                                                IN_AR_DATE_STR      VARCHAR2,
                                                IN_STAT_NO          VARCHAR2,
                                                IN_PURUJIA_QUANTITY INT)

AUTHID CURRENT_USER IS
  VAR_COUNT                INT; --记数
  VAR_COUNT_TEMP           INT; --记数
  VAR_TEMP_QUANTITY        NUMBER; --临时数据时长
  VAR_TO_TIME              DATE;
  VAR_SHIFTNO              VARCHAR2(30);
  VAR_SHIFTFROMTIME        DATE; --当天应工作开始时间
  VAR_SHIFTTOTIME          DATE; --当天应工作结束时间
  VAR_XIUJIA_FROMTIME      DATE; --当天休假开始时间
  VAR_XIUJIA_TOTIME        DATE; --当天休假结束时间
  VAR_TEMP_DEDUCT_QUANTITY NUMBER; --扣除临时时长
begin

  /*
  
    VAR_FINAL_ITEM_NORMAL        INT := 141439; -- 常量，"正常出勤"的考勤项目号 16381
    VAR_FINAL_ITEM_ABSENT        INT := 141443; -- 常量，"旷工"的考勤项目号 16385
    VAR_FINAL_ITEM_HOLIDAY       INT := 141440; -- 常量，"休息"的考勤项目号 16382
    VAR_FINAL_ITEM_TARDINESS     INT := 141441; -- 常量，"迟到"的考勤项目号 16383
    VAR_FINAL_ITEM_TRUANCY       INT := 141442; -- 常量，"早退"的考勤项目号 16384
  
  
  */

  SELECT COUNT(1)
    INTO VAR_COUNT
    FROM AR_DETAIL_TEMP A
   WHERE A.PERSON_ID = IN_PERSON_ID
     AND A.AR_DATE_STR = IN_AR_DATE_STR
     AND A.ITEM_NO = '90000293';     
     --AND A.ITEM_NO = '141462';

  IF IN_PURUJIA_QUANTITY > 0 THEN
  
    -----------------哺乳假 每天1小时 不参照打卡 当天有迟早 早退 就算旷工---------
  
    --  DBMS_OUTPUT.PUT_LINE('当天是否有哺乳假   '||VAR_COUNT );
    IF VAR_COUNT > 0 THEN
      VAR_TEMP_QUANTITY := 0;
      --先判断当天（除去哺乳假 ）有没有休假
    
      SELECT COUNT(*),
             nvl(SUM(QUANTITY), 0),
             MIN(a.from_time),
             MAX(a.to_time)
        INTO VAR_COUNT_TEMP,
             VAR_TEMP_QUANTITY,
             VAR_XIUJIA_FROMTIME,
             VAR_XIUJIA_TOTIME
        FROM AR_DETAIL_TEMP A, AR_ITEM B
       WHERE A.PERSON_ID = IN_PERSON_ID
         AND A.AR_DATE_STR = IN_AR_DATE_STR
         AND A.ITEM_NO = B.ITEM_NO
         AND B.ITEM_GROUP_CODE IN ('1431')
         AND A.ITEM_NO NOT IN ('90000293');
      --     DBMS_OUTPUT.PUT_LINE('当天（除去哺乳假 ）有没有休假   '||VAR_COUNT_TEMP );
    
      IF VAR_COUNT_TEMP > 0 THEN
        --  DBMS_OUTPUT.PUT_LINE('当天（除去哺乳假）有休假  时长   '||VAR_TEMP_QUANTITY );
        --  DBMS_OUTPUT.PUT_LINE('当天休假开始时间  '||TO_CHAR(VAR_XIUJIA_FROMTIME, 'YYYY-MM-DD HH24:MI:SS') );
        --  DBMS_OUTPUT.PUT_LINE('当天休假结束时间   '||TO_CHAR(VAR_XIUJIA_TOTIME, 'YYYY-MM-DD HH24:MI:SS') );
      
        /* 如果有       判断 = 8  删 哺乳
                   判断 = 4
                       如果=4：迟到+早退<= 60  删 迟到+早退
                                        >  60   判断 休假时上午下午
                                                 如果在12:00前
                                                   删 迟到+早退哺乳+旷工+正常出勤 插入  下午旷工
                                                  如果在12:00后
                                                   删 迟到+早退哺乳+旷工+正常出勤 插入  上午旷工
        */
        IF VAR_TEMP_QUANTITY = 8 THEN
          DELETE FROM AR_DETAIL_TEMP
           WHERE PERSON_ID = IN_PERSON_ID
             AND AR_DATE_STR = IN_AR_DATE_STR
             AND ITEM_NO = '90000293';
        
          ---         DBMS_OUTPUT.PUT_LINE('哺乳假 当前有8小时休假记录 ' );
        END IF;
        IF VAR_TEMP_QUANTITY > 0 and VAR_TEMP_QUANTITY <> 8 THEN
          ---       DBMS_OUTPUT.PUT_LINE('哺乳假 当前有4小时休假记录 ' );
          SELECT NVL(SUM(A.Quantity), 0) ----当天（非休假的时间段)是  迟到+早退  =总时数
            INTO VAR_COUNT_TEMP
            FROM AR_DETAIL_TEMP A
           WHERE A.PERSON_ID = IN_PERSON_ID
             AND A.AR_DATE_STR = IN_AR_DATE_STR
             AND A.ITEM_NO IN ('141441', '141442')
             AND (A.FROM_TIME NOT BETWEEN VAR_XIUJIA_FROMTIME AND
                 VAR_XIUJIA_TOTIME OR
                 A.TO_TIME NOT BETWEEN VAR_XIUJIA_FROMTIME AND
                 VAR_XIUJIA_TOTIME);
        
          ---           DBMS_OUTPUT.PUT_LINE('迟到+早退 总时数'||VAR_COUNT_TEMP);
          IF VAR_COUNT_TEMP <= 60 * IN_PURUJIA_QUANTITY THEN
            --              DBMS_OUTPUT.PUT_LINE('迟到+早退  =总时数《=60 ' );
          
            DELETE FROM AR_DETAIL_TEMP
             WHERE PERSON_ID = IN_PERSON_ID
               AND AR_DATE_STR = IN_AR_DATE_STR
               AND ITEM_NO IN ('141441', '141442');
          
          ELSE
            --             DBMS_OUTPUT.PUT_LINE('迟到+早退  =总时数 > 60 ' );
            SELECT TO_TIME, SHIFT_NO
              INTO VAR_TO_TIME, VAR_SHIFTNO
              FROM AR_DETAIL_TEMP A, AR_ITEM B
             WHERE A.PERSON_ID = IN_PERSON_ID
               AND A.AR_DATE_STR = IN_AR_DATE_STR
               AND A.ITEM_NO = B.ITEM_NO
               AND B.ITEM_GROUP_CODE IN ('1431')
               AND A.ITEM_NO NOT IN ('90000293')
               AND ROWNUM = 1; --取得休假结束时间
          
            ---判断休假时间在上午下午
            SELECT BEGIN_DAY_OFFSET +
                   TO_DATE(IN_AR_DATE_STR || ' ' ||
                           TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                           'YYYY/MM/DD HH24:mi:ss') SHIFT_START,
                   END_DAY_OFFSET +
                   TO_DATE(IN_AR_DATE_STR || ' ' ||
                           TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                           'YYYY/MM/DD HH24:mi:ss') SHIFT_END
              INTO VAR_SHIFTFROMTIME, VAR_SHIFTTOTIME
            
              FROM AR_SHIFT020
             WHERE SHIFT_NO = VAR_SHIFTNO
               AND ITEM_NO IN
                   (SELECT T.ITEM_NO
                      FROM AR_ITEM T
                     WHERE T.ITEM_GROUP_CODE = '1432')
               AND (VAR_TO_TIME NOT BETWEEN
                   BEGIN_DAY_OFFSET +
                   TO_DATE(IN_AR_DATE_STR || ' ' ||
                            TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                            'YYYY/MM/DD HH24:mi:ss') AND
                   END_DAY_OFFSET +
                   TO_DATE(IN_AR_DATE_STR || ' ' ||
                            TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                            'YYYY/MM/DD HH24:mi:ss'));
          
            DELETE FROM AR_DETAIL_TEMP
             WHERE PERSON_ID = IN_PERSON_ID
               AND AR_DATE_STR = IN_AR_DATE_STR
               AND ITEM_NO IN
                   ('141441', '141442', '90000293', '141443', '141439');
            INSERT INTO AR_DETAIL_TEMP
              (NO,
               PERSON_ID,
               ITEM_NO,
               FROM_TIME,
               TO_TIME,
               SHIFT_NO,
               AR_DATE_STR,
               AR_MONTH_STR,
               QUANTITY,
               LOCK_YN,
               DATE_TYPE,
               CREATE_DATE,
               UNIT,
               ITEM_TYPE)
            VALUES
              (AR_DETAIL_TEMP_SEQ.NEXTVAL,
               IN_PERSON_ID,
               141443,
               VAR_SHIFTFROMTIME,
               VAR_SHIFTTOTIME,
               GET_AR_SHIFTNO(IN_PERSON_ID, IN_AR_DATE_STR, IN_CPNY_ID),
               IN_AR_DATE_STR,
               GET_AR_MONTH_LGE(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'),
                                IN_CPNY_ID,
                                IN_STAT_NO),
               4,
               'N',
               '1440',
               SYSDATE,
               'HOUR',
               3);
          
          END IF;
        
        END IF;
      
      ELSE
        /* 如果没有休假
        迟到+早退<= 60  删 迟到+早退
                 >  60  删 迟到+早退+ 哺乳+ 旷工+ 正常出勤 插入  全天旷工  */
        SELECT NVL(SUM(A.Quantity), 0) ----当天是  迟到+早退  =总时数
          INTO VAR_COUNT_TEMP
          FROM AR_DETAIL_TEMP A
         WHERE A.PERSON_ID = IN_PERSON_ID
           AND A.AR_DATE_STR = IN_AR_DATE_STR
           AND A.ITEM_NO IN ('141441', '141442');
        --   DBMS_OUTPUT.PUT_LINE('没有休假时 迟到+早退  =总时数 = :'|| VAR_COUNT_TEMP);
      
        IF VAR_COUNT_TEMP <= 60 * IN_PURUJIA_QUANTITY THEN
          DELETE FROM AR_DETAIL_TEMP
           WHERE PERSON_ID = IN_PERSON_ID
             AND AR_DATE_STR = IN_AR_DATE_STR
             AND ITEM_NO IN ('141441', '141442');
        
          SELECT NVL(SUM(A.Quantity), 0) --判断旷工是8  删除哺乳假
            INTO VAR_TEMP_QUANTITY
            FROM AR_DETAIL_TEMP A
           WHERE A.PERSON_ID = IN_PERSON_ID
             AND A.AR_DATE_STR = IN_AR_DATE_STR
             AND A.ITEM_NO IN ('141443');
        
          IF VAR_TEMP_QUANTITY = 8 THEN
            DELETE FROM AR_DETAIL_TEMP
             WHERE PERSON_ID = IN_PERSON_ID
               AND AR_DATE_STR = IN_AR_DATE_STR
               AND ITEM_NO = '90000293';
          END IF;
        
        ELSE
        
          SELECT NVL(SUM(A.Quantity), 0) ----当天是  迟到+早退  =总时数
            INTO VAR_COUNT_TEMP
            FROM AR_DETAIL_TEMP A
           WHERE A.PERSON_ID = IN_PERSON_ID
             AND A.AR_DATE_STR = IN_AR_DATE_STR
             AND A.ITEM_NO = '141441';
          IF VAR_COUNT_TEMP > 60 * IN_PURUJIA_QUANTITY THEN
            UPDATE AR_DETAIL_TEMP A
               SET Quantity = Quantity - 60 * IN_PURUJIA_QUANTITY
             WHERE A.PERSON_ID = IN_PERSON_ID
               AND A.AR_DATE_STR = IN_AR_DATE_STR
               AND A.ITEM_NO = '141441';
          ELSE
            SELECT NVL(SUM(A.Quantity), 0) ----当天是  迟到+早退  =总时数
              INTO VAR_COUNT_TEMP
              FROM AR_DETAIL_TEMP A
             WHERE A.PERSON_ID = IN_PERSON_ID
               AND A.AR_DATE_STR = IN_AR_DATE_STR
               AND A.ITEM_NO = '141442';
            IF VAR_COUNT_TEMP > 60 * IN_PURUJIA_QUANTITY THEN
            UPDATE AR_DETAIL_TEMP A
                 SET Quantity = Quantity - 60 * IN_PURUJIA_QUANTITY
               WHERE A.PERSON_ID = IN_PERSON_ID
                 AND A.AR_DATE_STR = IN_AR_DATE_STR
                 AND A.ITEM_NO = '141442';
            ELSE
              SELECT NVL(SUM(A.Quantity), 0) ----当天是  迟到+早退  =总时数
                INTO VAR_COUNT_TEMP
                FROM AR_DETAIL_TEMP A
               WHERE A.PERSON_ID = IN_PERSON_ID
                 AND A.AR_DATE_STR = IN_AR_DATE_STR
                 AND A.ITEM_NO = '141441';
                 
              DELETE FROM AR_DETAIL_TEMP 
               WHERE PERSON_ID = IN_PERSON_ID
                 AND AR_DATE_STR = IN_AR_DATE_STR
                 AND ITEM_NO = '141441';
                 
              UPDATE AR_DETAIL_TEMP A
                 SET Quantity = Quantity - ( 60 * IN_PURUJIA_QUANTITY - VAR_COUNT_TEMP)
               WHERE A.PERSON_ID = IN_PERSON_ID
                 AND A.AR_DATE_STR = IN_AR_DATE_STR
                 AND A.ITEM_NO = '141442';
            END IF;
          END IF;
        
        END IF;
      
      END IF;
    
    END IF;
  
    /*
                 如果有
                       判断 = 8
                       判断 = 4
                           如果=4：迟到+早退<= 60  删 迟到+早退
                                            >  60   判断 休假时上午下午
                                                     如果在12:00前
                                                       删 迟到+早退哺乳 插入  下午旷工
                                                      如果在12:00后
                                                       删 迟到+早退哺乳 插入  上午旷工
                 如果没有
                       迟到+早退<= 60  删 迟到+早退
                                >  60  删 迟到+早退+ 哺乳 插入  全天旷工
    
    
             IF VAR_COUNT_TEMP > 0 AND  VAR_TEMP_QUANTITY >= 8 THEN
                   DELETE FROM AR_DETAIL_TEMP
                   WHERE   PERSON_ID = IN_PERSON_ID
                   AND  AR_DATE_STR =  IN_AR_DATE_STR
                   AND A.ITEM_NO = '141462';
               ELSIF VAR_COUNT_TEMP > 0 AND  VAR_TEMP_QUANTITY = 4 THEN
    
    
    
               END IF;
    */
  
    -- 当天正常出勤-哺乳假时间
    VAR_TEMP_DEDUCT_QUANTITY := 0;
  
    BEGIN
      SELECT A.Quantity
        INTO VAR_TEMP_DEDUCT_QUANTITY
        FROM AR_DETAIL_TEMP A
       WHERE A.PERSON_ID = IN_PERSON_ID
         AND A.AR_DATE_STR = IN_AR_DATE_STR
         AND A.ITEM_NO = '90000293';
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        VAR_TEMP_DEDUCT_QUANTITY := 0;
    END;
  
    UPDATE AR_DETAIL_TEMP
       SET Quantity =
           (Quantity - VAR_TEMP_DEDUCT_QUANTITY)
     WHERE PERSON_ID = IN_PERSON_ID
       AND AR_DATE_STR = IN_AR_DATE_STR
       AND ITEM_NO = '141439';
  
  END IF;

end AR_DETAIL_SPECIAL;
/

