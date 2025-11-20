-- File: lab05_vga/src/COORD_BW_BIT_counter.vhdl

-- Standard library
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

-- Packages
LIBRARY work;
USE work.dsd_prj_pkg.ALL;

-- Counter that increments an unsigned(COORD_BW-1 DOWNTO 0) from 0 up to
-- HS_TOTAL-1 and then wraps to 0.
ENTITY counter_COORD_BW_bit IS
    PORT (
        CLKxCI  : IN  STD_LOGIC;
        RSTxRI  : IN  STD_LOGIC;
        OUT_XxSO: OUT unsigned(COORD_BW - 1 DOWNTO 0)
    );
END counter_COORD_BW_bit;

ARCHITECTURE rtl OF counter_COORD_BW_bit IS

    CONSTANT HS_TOTAL : NATURAL :=
        HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE + HS_BACK_PORCH;

    SIGNAL CNTxDN, CNTxDP : unsigned(COORD_BW - 1 DOWNTO 0);

BEGIN

    -- Register (flip-flop) for the horizontal counter
    PROCESS (CLKxCI, RSTxRI)
    BEGIN
        IF (RSTxRI = '1') THEN
            CNTxDP <= (OTHERS => '0');
        ELSIF rising_edge(CLKxCI) THEN
            CNTxDP <= CNTxDN;
        END IF;
    END PROCESS;

    -- Next-state logic: count 0 .. HS_TOTAL-1 then wrap
    PROCESS (ALL)
    BEGIN
        CNTxDN <= CNTxDP;  -- default

        IF CNTxDP = to_unsigned(HS_TOTAL - 1, COORD_BW) THEN
            CNTxDN <= (OTHERS => '0');
        ELSE
            CNTxDN <= CNTxDP + 1;
        END IF;
    END PROCESS;

    -- Output current X coordinate (raw horizontal counter)
    OUT_XxSO <= CNTxDP;

END ARCHITECTURE rtl;