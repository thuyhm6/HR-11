CREATE OR REPLACE FUNCTION zh_concat(P1 VARCHAR2)
RETURN VARCHAR2 AGGREGATE USING zh_concat_im ;
--扩展wm_concat,拼接字符串  a,b,c,d,e,f,.....
/

