-------Rising_Edge_Detector.vhdl-------
--=============================================================================
-- Standard library
LIBRARY ieee;
-- Standard packages
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
ENTITY Rising_Edge_Detector IS
    PORT (
        CLKxCI : IN STD_LOGIC;
        RSTxRI : IN STD_LOGIC;
        PushxSI : IN STD_LOGIC;
        EdgexSO : OUT STD_LOGIC
    );
END Rising_Edge_Detector;

ARCHITECTURE rtl OF Rising_Edge_Detector IS
    SIGNAL ResxDN, ResxDP : STD_LOGIC;

BEGIN
    PROCESS (CLKxCI, RSTxRI)
    BEGIN
        -- should've added default assigments
        IF (RSTxRI = '1') THEN
            ResxDP <= '0'; --(others => '0'); this is for vectors
        ELSIF (CLKxCI'event AND CLKxCI = '1') THEN
            ResxDP <= ResxDN;
        END IF;

    END PROCESS;

    PROCESS (ALL)-- because i used a process will that make that part sequencial?
    BEGIN
        ResxDN <= PushxSI;
        EdgexSO <= ResxDN AND (NOT ResxDP);
    END PROCESS;

END rtl;-- end architechture_name    