CREATE OR REPLACE TRIGGER "AR_EMP_GROUP_DELETE"
    Before   delete on ar_emp_group
     for each row

Begin
        Insert into ar_emp_group_OLD(PERSON_ID,
GROUP_NO,
CREATE_DATE,
CREATED_BY,
UPDATE_DATE,
UPDATED_BY,
ACTIVITY,
ORDERNO,
delete_date,Ip_Adr)
       values(:old.PERSON_ID,
:old.GROUP_NO,
:old.CREATE_DATE,
:old.CREATED_BY,
:old.UPDATE_DATE,
:old.UPDATED_BY,
:old.ACTIVITY,
:old.ORDERNO,
sysdate,SYS_CONTEXT('USERENV','TERMINAL')||' '||SYS_CONTEXT('USERENV','HOST')||' '||
　　SYS_CONTEXT('USERENV','OS_USER')||''||SYS_CONTEXT('USERENV','IP_ADDRESS') );
     End;
/

