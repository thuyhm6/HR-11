create or replace package PKG_PA_SUMMARY_CPNY is

procedure PR_PA_DECIDION_HTSV(V_DEPTNO IN VARCHAR2,
                                V_TYPE   IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2);
end PKG_PA_SUMMARY_CPNY;
/

