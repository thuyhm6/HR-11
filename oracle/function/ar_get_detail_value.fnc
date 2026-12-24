create or replace function AR_GET_DETAIL_VALUE(IN_PERSON_ID   VARCHAR2,
                               IN_AR_DATE_STR VARCHAR2,
                               IN_CPNY_ID     VARCHAR2)

   RETURN VARCHAR2 IS
    VAR_DATE_STR    VARCHAR2(20);
    VAR_DATE_TYPE   VARCHAR2(20);
    VAR_SHIFT_TYPE  VARCHAR2(20);
    VAR_QUANTITY    NUMBER(6,2) := 0;
    VAR_UNIT        VARCHAR2(20);
    VAR_TEMP_QUANTITY NUMBER(5,2) := 0;
    VAR_TEMP_UNIT   VARCHAR2(20);
    VAR_AR_DATE_STR VARCHAR2(20) := SUBSTR(IN_AR_DATE_STR, 1, 4) || '/' ||
                                    SUBSTR(IN_AR_DATE_STR, 5, 2) || '/' ||
                                    SUBSTR(IN_AR_DATE_STR, 7, 2);

   /***********************************************
     title      :     HTSV ?????
     create_date:     2018/1/22 14:37
     create_by  :     lipeng
  **************************************************/

  BEGIN
    BEGIN
      EXECUTE IMMEDIATE 'SELECT MAX(DATE_TYPE_REAL), MAX(SHIFT_NO)
                           FROM AR_DETAIL_' ||
                        IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                        IN_PERSON_ID || '''
                            AND AR_DATE_STR = ''' ||
                        VAR_AR_DATE_STR || ''' '
        INTO VAR_DATE_TYPE, VAR_SHIFT_TYPE;
      IF VAR_DATE_TYPE IS NULL THEN
        VAR_DATE_STR := ' ';
      ELSIF VAR_DATE_TYPE = '1440' THEN      --????
      
      EXECUTE IMMEDIATE 'SELECT ''P'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''141456'''
              INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;           --???
            IF VAR_QUANTITY > 0 THEN

              IF VAR_UNIT = 'DAY' THEN
                 VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
              ELSIF VAR_UNIT = 'MINUTE' THEN
                 VAR_QUANTITY := VAR_QUANTITY / 60;
              END IF;

              VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;

            ELSE
            
        EXECUTE IMMEDIATE 'SELECT ''M'',SUM(QUANTITY),MAX(UNIT)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || ' AR
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || '''
                            AND AR_DATE_STR = ''' ||
                          VAR_AR_DATE_STR || '''
                           AND ITEM_NO = ''141441'''      --??
          INTO VAR_DATE_STR, VAR_TEMP_QUANTITY, VAR_TEMP_UNIT;
        IF VAR_TEMP_QUANTITY > 0 THEN
          EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                            IN_CPNY_ID || ' AR
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                            VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''141439'''
          INTO VAR_QUANTITY, VAR_UNIT;
          IF VAR_UNIT = 'DAY' THEN
             VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
          ELSIF VAR_UNIT = 'MINUTE' THEN
             VAR_QUANTITY := VAR_QUANTITY / 60;
          END IF;
          VAR_DATE_STR := VAR_DATE_STR || ROUND(VAR_QUANTITY - (CASE WHEN VAR_TEMP_UNIT='DAY' THEN VAR_TEMP_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR) 
                                                               WHEN VAR_TEMP_UNIT='MINUTE' THEN VAR_TEMP_QUANTITY/60 
                                                               ELSE VAR_TEMP_QUANTITY 
                                                          END),2);
        ELSE
          EXECUTE IMMEDIATE 'SELECT ''S'',SUM(QUANTITY),MAX(UNIT)
                           FROM AR_DETAIL_' ||
                            IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || '''
                            AND AR_DATE_STR = ''' ||
                            VAR_AR_DATE_STR || '''
                           AND ITEM_NO = ''141442'''      --??
            INTO VAR_DATE_STR, VAR_TEMP_QUANTITY, VAR_TEMP_UNIT;
          IF VAR_TEMP_QUANTITY > 0 THEN
            EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                            IN_CPNY_ID || ' AR
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                            VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''141439'''
          INTO VAR_QUANTITY, VAR_UNIT;

          IF VAR_UNIT = 'DAY' THEN
             VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
          ELSIF VAR_UNIT = 'MINUTE' THEN
             VAR_QUANTITY := VAR_QUANTITY / 60;
          END IF;

            VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(ROUND(VAR_QUANTITY - (CASE WHEN VAR_TEMP_UNIT='DAY' THEN VAR_TEMP_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR) 
                                                               WHEN VAR_TEMP_UNIT='MINUTE' THEN VAR_TEMP_QUANTITY/60 
                                                               ELSE VAR_TEMP_QUANTITY 
                                                            END),2), 'fm9999990d00'),0),'.');

          ELSE
            
            
            EXECUTE IMMEDIATE 'SELECT ''CT'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''90000294'''
              INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;           --???
            IF VAR_QUANTITY > 0 THEN

              IF VAR_UNIT = 'DAY' THEN
                 VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
              ELSIF VAR_UNIT = 'MINUTE' THEN
                 VAR_QUANTITY := VAR_QUANTITY / 60;
              END IF;

              VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;

            ELSE

              EXECUTE IMMEDIATE 'SELECT ''H'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO IN ( ''90000289'',''90000290'',''90000291'')'
              INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;           --???
            IF VAR_QUANTITY > 0 THEN

              IF VAR_UNIT = 'DAY' THEN
                 VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
              ELSIF VAR_UNIT = 'MINUTE' THEN
                 VAR_QUANTITY := VAR_QUANTITY / 60;
              END IF;

              VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;

            ELSE

              EXECUTE IMMEDIATE 'SELECT ''C'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO IN ( ''141454'',''18135'',''141468'')'   --???
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''TN'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''90000288'''   --Covid-19
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''NV7'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''14013790'''   --???
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''NV5'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''90000504'''   --???
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
              
              EXECUTE IMMEDIATE 'SELECT ''OD'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO IN ( ''141464'',''90000287'')'   --Ốm đau
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''CO'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''90000286'''   --Con ốm
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
              
              EXECUTE IMMEDIATE 'SELECT ''TS'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO IN (''141461'',''141460'',''90000292'')'   --??
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''DS'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''14013784'''   --Nghỉ dưỡng sức
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;
              ELSE
                
               EXECUTE IMMEDIATE 'SELECT ''CB'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''90000293'''   --??
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;
              ELSE
                
                 EXECUTE IMMEDIATE 'SELECT ''K'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''141443'''                 --??
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
                IF VAR_QUANTITY > 0 THEN

                   IF VAR_UNIT = 'DAY' THEN
                      VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                   ELSIF VAR_UNIT = 'MINUTE' THEN
                      VAR_QUANTITY := VAR_QUANTITY / 60;
                   END IF;

                   VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;
                ELSE
                  
                EXECUTE IMMEDIATE 'SELECT ''KDB'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''9703'''                 --??
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
                IF VAR_QUANTITY > 0 THEN

                   IF VAR_UNIT = 'DAY' THEN
                      VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                   ELSIF VAR_UNIT = 'MINUTE' THEN
                      VAR_QUANTITY := VAR_QUANTITY / 60;
                   END IF;

                   VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;
                ELSE
                  
                
                 EXECUTE IMMEDIATE 'SELECT ''QT'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''14015448'''                 --??
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
                IF VAR_QUANTITY > 0 THEN

                   IF VAR_UNIT = 'DAY' THEN
                      VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                   ELSIF VAR_UNIT = 'MINUTE' THEN
                      VAR_QUANTITY := VAR_QUANTITY / 60;
                   END IF;

                   VAR_DATE_STR := VAR_DATE_STR;
                ELSE
                  
                   EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''141439'''                 --????
                   INTO VAR_QUANTITY, VAR_UNIT;

                   IF VAR_QUANTITY > 0 THEN
                     IF VAR_UNIT = 'DAY' THEN
                        VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                     ELSIF VAR_UNIT = 'MINUTE' THEN
                        VAR_QUANTITY := VAR_QUANTITY / 60;
                     END IF;

                     VAR_DATE_STR := TO_CHAR(VAR_QUANTITY);
                   ELSE
                     VAR_DATE_STR := '';
                   END IF;
                   END IF;
                   END IF;
                   END IF;
                   END IF;
                   END IF;
                  END IF;
                  END IF;
                  END IF;
                  END IF;
                  END IF;
                END IF;
                END IF;
              END IF;
            END IF;
          END IF;
        END IF;
        END IF;
      ELSIF VAR_DATE_TYPE = '90000425' OR VAR_DATE_TYPE = '1442' THEN    --?????????????????
       EXECUTE IMMEDIATE 'SELECT ''TS'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''141461'''   --??
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;
                 ELSE
          EXECUTE IMMEDIATE 'SELECT ''NV5'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''90000504'''   --Covid-19
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''NV7'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''14013790'''   --???
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''OD'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO IN ( ''141464'',''90000287'')'   --Ốm đau
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''DS'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO IN ( ''14013784'')'   --Dưỡng sức
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''CO'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''90000286'''   --Con ốm
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
              EXECUTE IMMEDIATE 'SELECT ''TN'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''90000288'''   --Covid-19
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
          --VAR_DATE_STR := 8; --AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR); Không c?n dùng d?n cái này (2020/05/19 hms)
          VAR_DATE_STR := AR_GET_FULL_DAY_HOURS(IN_PERSON_ID, VAR_AR_DATE_STR, VAR_SHIFT_TYPE, VAR_DATE_TYPE);
          END IF;
          END IF;
          END IF;
          END IF;
          END IF;
          END IF;
          END IF;
          
      ELSIF VAR_DATE_TYPE = '1441' THEN    --?????????????????
       EXECUTE IMMEDIATE 'SELECT ''TS'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO = ''141461'''   --??
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || VAR_QUANTITY;
                 ELSE
                   
           EXECUTE IMMEDIATE 'SELECT ''DS'',SUM(QUANTITY),MAX(UNIT)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || '''
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || '''
                             AND ITEM_NO IN ( ''14013784'')'   --Dưỡng sức
                INTO VAR_DATE_STR, VAR_QUANTITY, VAR_UNIT;
              IF VAR_QUANTITY > 0 THEN

                 IF VAR_UNIT = 'DAY' THEN
                    VAR_QUANTITY := VAR_QUANTITY * AR_GET_DAY_HOURS(IN_PERSON_ID,VAR_AR_DATE_STR);
                 ELSIF VAR_UNIT = 'MINUTE' THEN
                    VAR_QUANTITY := VAR_QUANTITY / 60;
                 END IF;

                 VAR_DATE_STR := VAR_DATE_STR || rtrim(rtrim(to_char(VAR_QUANTITY, 'fm9999990d00'),0),'.');
              ELSE
                
          VAR_DATE_STR := ''; 
          END IF;
           END IF;
      ELSE 
          --?????
          VAR_DATE_STR := '';

      END IF;
      --???????? ??????? D
      IF VAR_SHIFT_TYPE IN  ('90000447','14015595','80000003','90000524','90000535')  THEN VAR_SHIFT_TYPE := 'Đ';
      ELSE VAR_SHIFT_TYPE := ''; 
      END IF;
      
    EXCEPTION
      WHEN OTHERS THEN
        VAR_DATE_STR := '';
        dbms_output.put_line(SQLCODE || '::'||SUBSTR(SQLERRM, 1, 200)); 
    END;
    RETURN VAR_SHIFT_TYPE || VAR_DATE_STR;
  END AR_GET_DETAIL_VALUE;
/

