-- ============================================================
-- REPORT  : Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : PER_PERSON_NAMES_F, PER_USERS
-- PARAMS  : :P_TRX_CL, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 284.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        to_char(sysdate,'MM/DD/YY') rundate
        , to_char(sysdate,'HH24:MI:SS') runtime
        , :xdo_user_name username
        , (
                Select
                        PPF.DISPLAY_NAME
                From
                        PER_PERSON_NAMES_F PPF
                        , PER_USERS PU
                WHERE
                        PU.PERSON_ID    = PPF.PERSON_ID
                AND     UPPER(USERNAME) = UPPER(:xdo_user_name)
                AND     ROWNUM          < 2 ) AS name
				-- , nvl((:P_TRX_CL),'ALL') P_TRX_CL
        -- , decode((:P_TRX_CL),null,'ALL',(:P_TRX_CL)) P_TRX_CL
        ,
        case
        when
                (:P_TRX_CL) is null
        then
                'ALL'
        else
                listagg (:P_TRX_CL,',') within group(order by :P_TRX_CL)
        end P_TRX_CL
from
        dual